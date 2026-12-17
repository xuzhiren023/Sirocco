# Third-party notices

The executables in `bin/` link every library below statically. At run time they load only the card
operating system's dynamic C library: `ld-linux-k1om.so.2`, libc, libm, libdl, libpthread and librt.
That library is not part of this repository. As in every dynamically linked glibc program, the
executables do contain glibc's small start-up objects from the card sysroot (see the last table
row).

| Component | Version / source | How it is used here | Licence text |
|---|---|---|---|
| WRF-ARW | 4.8.0, https://github.com/wrf-model/WRF, commit `06d4240ae989cc3e50af412bb472df3d9048783c`, physics submodules at their gitlink commits | Modified by `patches/wrf`; compiled into all four executables | `licenses/WRF-LICENSE.txt` (UCAR public-domain notice) |
| WRF external: FFTPACK 5 | bundled in WRF (`external/fftpack/fftpack5`) | Compiled into the executables | `licenses/WRF-external-fftpack5-LICENSE.txt` |
| WRF external: ESMF time manager | bundled in WRF (`external/esmf_time_f90`) | Compiled into the executables | `licenses/WRF-external-esmf_time_f90-LICENSE.txt` |
| WRF physics submodule TEMPO | gitlink of WRF 4.8.0, https://github.com/NCAR/TEMPO | Modified by `patches/wrf/0005`; compiled into the executables | `licenses/WRF-phys-TEMPO-LICENSE.txt` (Apache-2.0) |
| WRF physics submodule Noah-MP | gitlink of WRF 4.8.0, https://github.com/NCAR/noahmp | Compiled into the executables | `licenses/WRF-phys-noahmp-LICENSE.txt` |
| WRF physics submodule MMM-physics | gitlink of WRF 4.8.0, https://github.com/NCAR/MMM-physics | Compiled into the executables | `licenses/WRF-phys-physics_mmm-LICENSE.txt` (BSD-3-Clause) |
| WRF physics submodule fire_behavior | gitlink of WRF 4.8.0, https://github.com/NCAR/fire_behavior | Compiled into the executables | `licenses/WRF-phys-fire_behavior-LICENSE.txt` (Apache-2.0) |
| MPICH | 3.4.3, https://github.com/pmodels/mpich/releases/download/v3.4.3/mpich-3.4.3.tar.gz (tag v3.4.3) | Modified by `patches/mpich`; `libmpi.a`/`libmpifort.a` statically linked | `licenses/MPICH-COPYRIGHT.txt` |
| hwloc (bundled in MPICH 3.4.3) | `modules/hwloc` of the MPICH tarball | Statically linked as part of `libmpi.a` | `licenses/MPICH-hwloc-COPYING.txt` |
| json-c (bundled in MPICH 3.4.3) | `modules/json-c` of the MPICH tarball | Statically linked as part of `libmpi.a` | `licenses/MPICH-json-c-COPYING.txt` |
| GCC runtime: libgfortran, libgcc | GCC 5.1.1 for KNC, https://github.com/apc-llc/gcc-5.1.1-knc, commit `af7cc04cef723da3166f0d6f1539f02525fe5a93` | Statically linked (`-static-libgfortran -static-libgcc`) | `licenses/GCC-COPYING3.txt` (GPL-3.0) and `licenses/GCC-COPYING.RUNTIME.txt` (GCC Runtime Library Exception 3.1) |
| GCC runtime: libgomp | Same GCC 5.1.1 KNC source; futex configuration (`--enable-linux-futex`) with `build/gcc/patches/0003-libgomp-knc-spin-hint.patch` | Statically linked | As above |
| HDF5 | 1.10.10, https://support.hdfgroup.org/ftp/HDF5/releases/hdf5-1.10/hdf5-1.10.10/src/hdf5-1.10.10.tar.gz (sha256 `a6877ab7bd5d769d2d68618fdb54beb50263dcc2a8c157fe7e2186925cdb02db`) | Configure patches `build/hdf5/patches/0001`, `0002`; `libhdf5.a`, `libhdf5_hl.a` statically linked | `licenses/HDF5-COPYING.txt`, `licenses/HDF5-COPYING_LBNL_HDF5.txt` |
| netCDF-C | 4.9.2, https://downloads.unidata.ucar.edu/netcdf-c/4.9.2/netcdf-c-4.9.2.tar.gz (tag v4.9.2) | Build patch `build/netcdf/0001-classic-dump-forward-declaration.patch`; statically linked | `licenses/netCDF-C-COPYRIGHT.txt` |
| netCDF-Fortran | 4.6.1, https://downloads.unidata.ucar.edu/netcdf-fortran/4.6.1/netcdf-fortran-4.6.1.tar.gz (tag v4.6.1) | Statically linked | `licenses/netCDF-Fortran-COPYRIGHT.txt`, `licenses/netCDF-Fortran-F03Interfaces_LICENSE.txt` |
| zlib | 1.3.1, https://zlib.net/fossils/zlib-1.3.1.tar.gz | Statically linked (`libz.a`) | `licenses/zlib-LICENSE.txt` |
| WRF RRTMG radiation (AER) | part of WRF 4.8.0 (`phys/module_ra_rrtmg_*.F`) | Compiled into the executables; `module_ra_rrtmg_sw.F` modified by `patches/wrf/0104` | `licenses/WRF-phys-RRTMG-AER-NOTICE.txt` (AER notice, reproduced as it requires) |
| MT19937 random number generator | part of WRF 4.8.0 (`phys/module_ra_rrtmg_lw.F`) | Compiled into the executables | `licenses/WRF-phys-RRTMG-MT19937-NOTICE.txt` (BSD-3-Clause-style notice) |
| RSL_LITE (Argonne National Laboratory) | part of WRF 4.8.0 (`external/RSL_LITE`) | Statically linked (`librsl_lite.a`); RSL_LITE files modified by `patches/wrf/0108`, `0111` | `licenses/WRF-external-RSL_LITE-ANL-NOTICE.txt` |
| glibc start-up objects | card sysroot, whose C library is glibc 2.21 (`libc-2.21.so`): `crt1.o`, `crti.o`, `crtn.o` and the members `atexit.oS`, `elf-init.oS` of `libc_nonshared.a` | Linked into every executable by the compiler driver, as in any dynamically linked glibc program | LGPL-2.1-or-later with glibc's exception for these files, which gives unlimited permission to link them into other programs and to distribute those programs |

Notes:
- **GCC runtime archives.** The GCC runtime archives linked into the executables are copies of the
  toolchain archives with one edit: seven build-directory `__FILE__` strings were overwritten in
  place with neutral paths of the same byte length, starting `/build/gcc-5.1.1-knc/`. Five strings
  are in libgfortran and two in libgomp. Nothing else in the archives was changed.
  `build/scripts/rewrite_runtime_paths.py` is the tool that made the edit.
- **Compiler patches.** `build/gcc/patches` holds patches to GCC 5.1.1 source files. They stay
  under the GCC licence, GPL-3.0-or-later.
- **HDF5 and netCDF patches.** The patches under `build/hdf5` and `build/netcdf` modify HDF5 and
  netCDF-C files, which stay under those projects' licences.
- **netCDF source archives.** The archives the netCDF libraries were built from are not
  byte-identical to the official release downloads named in the table:

  | Archive | sha256 of the archive actually used | sha256 of the official download |
  |---|---|---|
  | `netcdf-c-4.9.2.tar.gz` | `bc104d101278c68b303359b3dc4192f81592ae8640f1aee486921138f7f88cb7` | `cf11babbbdb9963f09f55079e0b019f6d0371f52f8e1264a5ba8e9fdab1a6c48` |
  | `netcdf-fortran-4.6.1.tar.gz` | `40b534e0c81b853081c67ccde095367bd8a5eead2ee883431331674e7aa9509f` | `b50b0c72b8b16b140201a020936aa8aeda5c79cf265c55160986cd637807a37a` |

  The origin of the archives actually used is not recorded. Every library member (91 + 29) was
  compared byte for byte, relocations and symbol tables included, with earlier libraries of the
  same recipe whose recorded sources are the official downloads. All members were identical.
- **zlib library.** The zlib library is a prebuilt k1om `libz.a` (sha256
  `9a555a23a88a5dd7bf8617dfa97ebe40c1fa65d0d40f419b6455e89b53df45ff`), linked unchanged. Its
  version strings read `deflate 1.3.1` and `inflate 1.3.1`. How it was compiled is not recorded;
  `build/README.md` step 2 describes a rebuild from the official tarball (sha256
  `9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23`).
- **HDF5 settings text.** `libhdf5.a` embeds the text of `libhdf5.settings`. Its "Configured on",
  "Configured by" and "Uname information" values were replaced with neutral text of the same length
  (`build/scripts/normalise_hdf5_settings.py`); only the `H5lib_settings.o` member changed.
- **Intel and MPSS software.** No Intel compiler, Intel library or MPSS program or library is part
  of this repository. The only code from the card operating system's sysroot in the executables is
  the glibc start-up code listed in the table. The k1om cross toolchain and the card operating
  system must be obtained separately (see `build/TOOLCHAIN.md`).
- **GCC start-up objects.** `crtbegin.o` and `crtend.o` of the GCC 5.1.1 cross compiler are linked
  as well; they are covered by the GCC Runtime Library Exception like the GCC runtime rows.
- **WRF messages.** Five upstream WRF error messages name a contact by e-mail address. They are
  kept unchanged, so the executables contain those upstream contact addresses.
