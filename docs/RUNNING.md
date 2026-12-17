<!-- SPDX-License-Identifier: Apache-2.0 -->
# Running Sirocco on a KNC card

**Status:** the executables in `bin/` have been built and static-checked, but **these exact images
have not yet been run on a card**.

The settings below are the frozen runtime contract of the predecessor images, which were run and
timed. A first run of this release should be treated as a validation run: compare its output
against a trusted build before relying on it.

## Requirements

- **Card.** One Intel Xeon Phi x100 coprocessor (KNC) in native mode, with its Linux card OS
  (MPSS 3.x). The measured runs used a 7120P: 61 cores, 244 hardware threads.
- **Libraries.** The executables are statically linked except for the card's C library
  (`/lib64/ld-linux-k1om.so.2`, libc, libm, libdl, libpthread, librt). Nothing else is needed on
  the card.
- **mpiexec.** `mpiexec` from the MPICH 3.4.3 build (`build/`, step 4): the gforker process
  manager, a k1om binary. It is not shipped in `bin/`; copy it from
  `<root>/toolchain/mpich-sirocco/bin/` to the card. MPI traffic stays on the card in nemesis mmap
  shared memory. No host CPU takes part, and there is no offload or host fallback.
- **Input data.** WRF input prepared the usual way:
  - WPS on a host (not part of this repository) produces `met_em*` files;
  - `sirocco-real.mic` turns them into `wrfinput_d0*` and `wrfbdy_d01`;
  - the WRF `run/` tables (`*.TBL`, `*_DATA`, ...) of WRF 4.8.0 must be in the run directory.

Copy the binaries and the run directory to card-local storage (for example with `scp` to the
card's host name) and run from there.

## Layout: 8 ranks x 15 threads

| Setting | Value |
|---|---|
| MPI ranks | 8 (`mpiexec -n 8`) |
| OpenMP threads per rank | 15, two hardware threads per core |
| Decomposition (`&domains`) | `nproc_x = 2`, `nproc_y = 4` |
| Tiles (`&domains`) | `numtiles_x = 5`, `numtiles_y = 3` (15 tiles per rank) |
| I/O | rank 0 writes classic netCDF (`io_form_history = 2`); no I/O quilting (`nio_tasks_per_group = 0`) |

Constraints that come from the kernels and from earlier measurements:
- **K9 fused acoustic stage.** Validated only with `phi_adv_z = 1` (the WRF 4.8.0 default) on
  non-periodic, non-polar domains. Do not use it outside that domain without your own validation.
- **Tile shapes.** Keep `numtiles_y < 6`; layouts with `numtiles_y >= 6` showed a tile-edge
  problem that has not been located. j-only tiling (1 x 15) was slower and not deterministic.
- **Other layouts.** 8 x 22 (three threads per core) was tested on a predecessor image; it was
  not bitwise identical and was 22 % slower.

## Environment

Set these for every rank:

```sh
export OMP_NUM_THREADS=15 OMP_THREAD_LIMIT=15
export OMP_PLACES=threads OMP_PROC_BIND=close
export OMP_WAIT_POLICY=ACTIVE OMP_DYNAMIC=FALSE OMP_STACKSIZE=16M
export MALLOC_ARENA_MAX=64
export MALLOC_MMAP_THRESHOLD_=33554432 MALLOC_TRIM_THRESHOLD_=4294967295
export MPIR_CVAR_POLLS_BEFORE_YIELD=0 MPIR_CVAR_ERROR_CHECKING=0
export GFORTRAN_UNBUFFERED_ALL=1
export OMP_DISPLAY_ENV=verbose        # diagnostic only: prints the OpenMP settings at start-up
```

Keep these unset: `GOMP_SPINCOUNT`, `MALLOC_TOP_PAD_`, `MALLOC_PER_THREAD`,
`MPICH_NO_LOCAL`, `MPIR_CVAR_CH3_NOLOCAL`, `LD_PRELOAD`, `LD_LIBRARY_PATH`.

Why these matter:
- **`MALLOC_ARENA_MAX=64`.** With a two-arena cap, glibc malloc lock contention measured about
  50 % system time and hundreds of thousands of context switches per second. With 64 arenas,
  system time fell to about 12 % and worker voluntary switching to zero (one run per setting).
- **`OMP_WAIT_POLICY=ACTIVE` with the default spin count.** This was the measured reference.
  Forcing an infinite spin count gave no further benefit.
- **The two `MPIR_CVAR_*` settings.** They belong to the runtime of the latest measured predecessor
  image. Images before it ran without them.
- **The MPICH threaded copy (`PHI_COPY_THREAD_MIN`).** It defaults to 131072 bytes. In the one
  measured case where this was checked, it never triggered; leave the default.

The measured card had transparent huge pages set to `always`. The launcher also limited each rank
to 8192 MiB of virtual memory.

## Placement

Each rank is pinned to 15 logical CPUs:
- seven cores, using two hardware threads per core;
- one hardware thread on a core it shares with its neighbouring rank.

OS CPUs 0, 241, 242 and 243 stay free for the card OS. The lists use the card's logical CPU
numbers:

```
rank=0 cpus=1,2,5,6,9,10,13,14,17,18,21,22,25,26,29
rank=1 cpus=33,34,37,38,41,42,45,46,49,50,53,54,57,58,30
rank=2 cpus=61,62,65,66,69,70,73,74,77,78,81,82,85,86,89
rank=3 cpus=93,94,97,98,101,102,105,106,109,110,113,114,117,118,90
rank=4 cpus=121,122,125,126,129,130,133,134,137,138,141,142,145,146,149
rank=5 cpus=153,154,157,158,161,162,165,166,169,170,173,174,177,178,150
rank=6 cpus=181,182,185,186,189,190,193,194,197,198,201,202,205,206,209
rank=7 cpus=213,214,217,218,221,222,225,226,229,230,233,234,237,238,210
```

The measured runs used a private launcher, not included here, that applied these lists per rank.
With `OMP_PLACES=threads` and `OMP_PROC_BIND=close`, libgomp binds the 15 threads to the CPUs in
the process's affinity mask, so each rank must start with its mask restricted to its list. The
example below does this with `taskset` (not every card image provides it; any small
`sched_setaffinity` helper works). It also assumes the MPI process manager exports `PMI_RANK`;
check this for your `mpiexec`. **This wrapper has not been run.**

```sh
#!/bin/sh
# rank.sh - start one Sirocco rank pinned to its CPU list (example, untested)
case "$PMI_RANK" in
  0) C=1,2,5,6,9,10,13,14,17,18,21,22,25,26,29 ;;
  1) C=33,34,37,38,41,42,45,46,49,50,53,54,57,58,30 ;;
  2) C=61,62,65,66,69,70,73,74,77,78,81,82,85,86,89 ;;
  3) C=93,94,97,98,101,102,105,106,109,110,113,114,117,118,90 ;;
  4) C=121,122,125,126,129,130,133,134,137,138,141,142,145,146,149 ;;
  5) C=153,154,157,158,161,162,165,166,169,170,173,174,177,178,150 ;;
  6) C=181,182,185,186,189,190,193,194,197,198,201,202,205,206,209 ;;
  7) C=213,214,217,218,221,222,225,226,229,230,233,234,237,238,210 ;;
  *) echo "unexpected PMI_RANK=$PMI_RANK" >&2; exit 2 ;;
esac
exec taskset -c "$C" ./sirocco.mic
```

Then launch the model with `mpiexec -n 8 ./rank.sh` from the run directory, after setting the
environment above. The same layout applies to `sirocco-real.mic` and `sirocco-ndown.mic`. These
are WRF's standard real/ndown programs; they were not timed.

## Checking a run

- **Logs.** `rsl.out.0000` and `rsl.error.*` hold the usual WRF log. Each step logs
  `Timing for main`.
- **Startup.** With `OMP_DISPLAY_ENV=verbose`, check that every rank reports 15 threads,
  `OMP_PROC_BIND = 'CLOSE'` and `OMP_WAIT_POLICY = 'ACTIVE'`.
- **Machine type.** The executables are `EM_K1OM` and cannot run on an x86 host. A run that
  starts on the host has picked up some other executable.
