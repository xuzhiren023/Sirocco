<!-- SPDX-License-Identifier: Apache-2.0 -->
# Sirocco patch series

The patches are unified diffs for `patch -p1`. Apply them in the order of each `series` file.

## Applying to WRF v4.8.0

Start from a WRF v4.8.0 checkout at release commit `06d4240ae989cc3e50af412bb472df3d9048783c`, with
the physics submodules at their gitlink commits. Patch 0005 touches `phys/TEMPO`; its paths are
relative to the WRF root, so the whole series applies from the root.

```sh
git clone https://github.com/wrf-model/WRF.git WRF
cd WRF
git checkout 06d4240ae989cc3e50af412bb472df3d9048783c
git submodule update --init --recursive
while read -r p; do patch -p1 --no-backup-if-mismatch < /path/to/patches/wrf/"$p" || break; done < /path/to/patches/wrf/series
```

On Windows/Cygwin, clone with `core.autocrlf=false`. The patches expect the upstream line endings.

`build/scripts/apply_test_public.sh` reproduces the check made before release:
- the files the series touches are exported from the release commit (TEMPO at its gitlink);
- the series is applied;
- every touched file is compared with the tree the executables were built from.

Result: all 20 patches applied with exit 0, and 42 of 42 files were identical.

| Range | Content |
|---|---|
| 0001-0007 | Build patches: k1om (Xeon Phi KNC) arch entries, cross-compiler configure/Makefile fixes and GCC 5 workarounds. |
| 0008 | The Sirocco compile recipe in the k1om hybrid entry: `-O2 -fno-tree-vectorize` (FCNOOPT `-O0`, no fast-math), the k1om OpenMP runtime location (`KNC_OPENMP_LIBDIR`, `KNC_OPENMP_FINCLUDE`, overridable from the environment) and the upstream MIC WSM5 path (`-DXEON_OPTIMIZED_WSM5 -DCHUNK=16`) for `module_mp_wsm5.o` / `module_microphysics_driver.o`. `./configure` writes these settings into `configure.wrf`, so no hand edit is needed. |
| 0101-0112 | Sirocco performance patches: IMCI kernels K2/K4/K5/K6/K9, OpenMP K11/K12, nest fill, RSL_LITE halo and the native kernels in `knc/`. |

The numbers are new and do not follow any earlier, unpublished numbering.

`knc/Makefile` (added by 0112; a copy is in `kernels/knc/`) has two targets:
- `make -C knc` builds the kernel objects.
- Target `rsl-o1` builds the three RSL_LITE halo objects (`c_code.o`, `rsl_bcast.o`, `f_pack.o`) at
  `-O1 -fno-tree-vectorize`, the recipe they were qualified with.

The final link places these three objects before `librsl_lite.a`. In the release, the other
external libraries (RSL_LITE, io_grib1, io_grib_share, io_int, io_netcdf) were also built at `-O1`
(see `build/README.md`).

## Applying to MPICH 3.4.3

Start from the official `mpich-3.4.3.tar.gz`
(https://github.com/pmodels/mpich/releases/download/v3.4.3/mpich-3.4.3.tar.gz):

```sh
tar xzf mpich-3.4.3.tar.gz
cd mpich-3.4.3
while read -r p; do patch -p1 --no-backup-if-mismatch < /path/to/patches/mpich/"$p" || break; done < /path/to/patches/mpich/series
```

The release build applied the patches in two steps:
- 0001 was applied to the source tree before configure.
- `build/scripts/build_mpich_sirocco.sh` applies 0101 and 0102 to a copy of that tree.

The apply test (stock files recovered by reversing 0001) gave exit 0 for all three patches, and 3
of 3 files matched the build tree.

| Patch | Content |
|---|---|
| 0001 | Build: `MPI_SUM` for parameterized Fortran numeric types. |
| 0101 | KNC `DELAY` hint in the nemesis busy-wait. |
| 0102 | Threaded copy hook (`phi_threaded_copy`) in the contiguous dataloop pack/unpack. |
| copy-hook-fallback.c | Weak default of the hook (plain `memcpy`). Compile it for k1om and add it to the installed `libmpi.a` (`build/scripts/add_mpich_copy_hook_fallback.sh`). Programs that do not provide the threaded copy, for example `mpif90 hello.f90`, then still link. A program that links its own `phi_threaded_copy` (WRF links `knc/phi_thr_copy.o`) overrides it. |

## Licensing

The SPDX line in each patch preamble applies only to the patch text written for Sirocco. A patch
that modifies an upstream WRF or MPICH file does not relicense that file: the modified file stays
under the upstream licence terms (WRF: its `LICENSE.txt`; MPICH: its `COPYRIGHT`).

New files added by the series (`knc/*`, `copy-hook-fallback.c`) carry their own
`SPDX-License-Identifier: Apache-2.0` line. The pre-generated nest includes
`external/RSL_LITE/sirocco_nest_*.inc` are derived from WRF Registry output and remain under the
WRF licence terms.
