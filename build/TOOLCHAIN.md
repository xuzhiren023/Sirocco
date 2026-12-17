<!-- SPDX-License-Identifier: Apache-2.0 -->
# Toolchain requirements

None of the tools below are shipped in this repository. Obtain each one separately.

## Build host

The release was built on Windows under Cygwin (x86_64), with a Cygwin-hosted k1om cross toolchain
and a clean environment for each step (`env -i /bin/bash --noprofile --norc`). Any POSIX host with an
equivalent k1om cross toolchain should work, but only the Cygwin route was used.

Host tools: bash, csh/tcsh (WRF `compile`), GNU make, perl, m4, `/lib/cpp`, patch, sed/awk, git,
Python 3 (for `rewrite_runtime_paths.py`).

## k1om cross toolchain (GCC 5.1.1)

- **Compilers.** `k1om-mpss-linux-gcc` and `k1om-mpss-linux-gfortran`, GCC 5.1.1 with `-mknc`
  support, target triple `k1om-mpss-linux`.
  - The release used a cross compiler built from the GCC 5.1.1 KNC source
    (https://github.com/apc-llc/gcc-5.1.1-knc, commit `af7cc04cef723da3166f0d6f1539f02525fe5a93`)
    with `--target=k1om-mpss-linux --enable-languages=c,c++,fortran --disable-libquadmath
    --disable-libgomp`.
  - Intel MPSS 3.x also distributes a k1om GCC cross compiler. That binary was not used for this
    build and has not been tested with it.
- **Binutils.** `k1om-mpss-linux-as`, `-ld`, `-ar`, `-ranlib`, `-objdump`: binutils with k1om
  (IMCI) support. The release used binutils 2.22+mpss3.8.6 (the MPSS GPL binutils source).
- **Sysroot.** The k1om C library headers and libraries of the card operating system (MPSS 3.x
  card glibc). The release used a sysroot taken from the card OS.
- **f951 with the LRA correction.** WRF and its link step use an f951 that carries
  `build/gcc/patches/0002-preserve-secondary-move-address-reloads.patch`. That patch keeps the
  address reloads when a KNC secondary store replaces the original move. The release f951 was
  built from the source above with only `lra-constraints.c` changed by this patch.
  - Install it as `<root>/toolchain/gcc-lra/f951.exe` (or `f951`), next to
    `build/gcc/libgomp.spec`.
  - Put the wrapper `build/gcc/k1om-mpss-linux-gfortran.wrapper` at
    `<root>/toolchain/gcc-lra/bin/k1om-mpss-linux-gfortran`. It passes `-B<root>/toolchain/gcc-lra/`.
- **Host-compiler portability fix.** `build/gcc/patches/0001-wide-int-partial-specializations.patch`
  is needed to build GCC 5.1.1 with a modern host C++ compiler. It changes no code generation.

## OpenMP runtime (libgomp)

- **Build.** GCC 5.1.1 libgomp from the same source, configured for k1om with
  `--enable-linux-futex --enable-static --disable-shared --disable-multilib` and patched with
  `build/gcc/patches/0003-libgomp-knc-spin-hint.patch`.
  - KNC has no `PAUSE` instruction, so the patch replaces the spin hint with a `nop` plus a compiler
    barrier.
- **Install.** Put `libgomp.a` in `<root>/toolchain/openmp/lib64` and the `omp_lib` modules and
  headers in `<root>/toolchain/openmp/finclude`.
- **Release archive.** The release linked a copy of this archive (sha256 of the unmodified archive
  `eb815f2f3242951baa5f54de811f0bf1ab0bdb4e160b896753ae45019106b1dd`). In that copy two `__FILE__`
  path strings had been rewritten (`<root>/toolchain/openmp-neutral/lib64`, see `build/README.md`
  step 8).

## Toolchain identities used for the release (sha256)

| File | sha256 |
|---|---|
| `k1om-mpss-linux-gfortran` (driver) | `95480e944f10f8a4d3370c3ebe9b51905d00735e1064e0e64423c3a32afca35e` |
| `k1om-mpss-linux-gcc` (driver) | `b68b4f0b32cc670b2a0b12e75a7f9cecbb9ba39652350cf7e5ecbcc3ad6eeeaa` |
| `cc1` | `bc3ffa90d0c19eac6055bb84c45473f54a775d8987f5387bdaf6750032c113bf` |
| f951 with the LRA correction | `1f5fc959c77e1bd553cf6022d2c8712deb7d4b75c006cb6d9bd534624468959e` |
| `ld.bfd` | `92ca3a47c14689f9d0f2238721f7154805a8134e5c58905f870c625a512c9469` |
| `as` | `e3fe4e1b49dee9ecad247b59f2592b46ffecad5ec1f8208081e075c1a5962003` |
| `libgfortran.a` (toolchain original) | `609f2bcd2949cddb2cf644bc3151f1b27072e76d4a761abc42f059071b83503b` |
| `libgfortran.a` (path-rewritten copy, linked) | `0dde61d7fe6b693bcfc7917be6d92e31f33b2777afe062d7624855d7bf0d1850` |
| `libgcc.a` | `3a5d34b4b187d59542d03f60908d4c5fb6b381db373fa64269e163c3ae4e77e3` |
| `libgomp.a` (original) | `eb815f2f3242951baa5f54de811f0bf1ab0bdb4e160b896753ae45019106b1dd` |
| `libgomp.a` (path-rewritten copy, linked) | `8ffa1978d123e2907ad2f346789a95f1a93cb747735c0f9a149b807218564b24` |

These are Windows/Cygwin executables (`.exe`). A toolchain built on another host has different
hashes.

## Not needed

No Intel compiler, Intel MKL or Intel MPI is used.
