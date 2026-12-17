<!-- SPDX-License-Identifier: Apache-2.0 -->
# Configure notes

These are the configure lines and settings recorded for the release build. `<root>` is the build
root, `<cross>` the k1om cross-tool directory, and `--build` the Cygwin triple (`x86_64-pc-cygwin`).
`--host=x86_64-linux-gnu` is what the release passed for all three libraries. The compilers named
by `CC`/`FC` decide the target (`k1om-mpss-linux`).

## WRF 4.8.0

- Environment: `env.sh.example` (`WRF_OS=Linux WRF_MACH=k1om WRF_CROSS_COMPILE=1`,
  `KNC_OPENMP_LIBDIR`, `KNC_OPENMP_FINCLUDE`, `NETCDF`, `MPICH_FC`).
- `printf '1\n1\n' | bash ./configure` selects the k1om entry "GNU KNC hybrid baseline" (dm+sm)
  and basic nesting.
- Resulting `configure.wrf` (patch 0008), main entries:

```
SFC = k1om-mpss-linux-gfortran -mknc      SCC = CCOMP = k1om-mpss-linux-gcc -mknc
DM_FC = mpif90                             DM_CC = mpicc
OMP = OMPCC = -fopenmp                     OMPCPP = -D_OPENMP
FCOPTIM = -O2 -fno-tree-vectorize          FCNOOPT = -O0
CFLAGS_LOCAL = -w -O2 -fno-tree-vectorize -c -DRPC_TYPES=1
LDFLAGS_LOCAL = -L$(KNC_OPENMP_LIBDIR) -static-libgfortran -static-libgcc -Wl,--strip-debug
FCBASEOPTS = -w $(FORMAT_FREE) $(BYTESWAPIO) $(FCCOMPAT) $(FCDEBUG) -I$(KNC_OPENMP_FINCLUDE)
ARCH_LOCAL = -DNONSTANDARD_SYSTEM_SUBR -DWRF_USE_CLM $(NETCDF4_IO_OPTS)
module_mp_wsm5.o module_microphysics_driver.o: private ARCH_LOCAL += -DXEON_OPTIMIZED_WSM5 -DCHUNK=16
```

- Default REAL is 4 bytes (no promotion), and there is no fast-math. Sources on WRF's NOOPT list,
  plus the three routines of patch 0004, compile at `-O0`.
- Compile: `csh ./compile -j 6 em_real`.
- Optimisation census. A full compile of the same patched tree, made before the release
  adjustments below, has 885 compiled sources: 602 at `-O2`, 47 at `-O0`, 38 with a bare `-O`
  (= `-O1`) and 198 without an `-O` flag (mainly the ESMF time manager and FFTPACK, which upstream
  also compiles without one, plus a few io_* and utility sources). That census does not describe
  the release link exactly:
  - the RSL_LITE and io_* external libraries were afterwards rebuilt at `-O1 -fno-tree-vectorize`
    (`scripts/build_ext_o1.sh`: 103 compile commands, 96 at `-O1` or bare `-O`, 7 without an `-O`
    flag), and the release links those archives;
  - the three RSL_LITE halo objects linked first are the `-O1` objects of `knc/Makefile rsl-o1`.

  No census of exactly the set of objects linked into the release was produced.
- `KNC_OPENMP_LIBDIR` and `KNC_OPENMP_FINCLUDE` default to `../parallel-runtime/...` relative to
  the WRF tree (patches 0006/0008). That default is only a placeholder location; the release set
  both variables from its environment file.

## HDF5 1.10.10

```
CC=k1om-mpss-linux-gcc AR=k1om-mpss-linux-ar RANLIB=k1om-mpss-linux-ranlib
CFLAGS='-O1 -mknc -fno-tree-vectorize' LDFLAGS='-static-libgcc'
configure --build=x86_64-pc-cygwin --host=x86_64-linux-gnu --prefix=<root>/toolchain/hdf5-neutral \
  --with-zlib=<root>/toolchain/hdf5-neutral --disable-shared --enable-static --enable-hl \
  --disable-fortran --disable-cxx --disable-tools --disable-tests
```

The cross answers were measured on the card and are given to configure. Patches
`hdf5/patches/0001` (`m4/aclocal_fc.m4`) and `0002` (`configure`) let configure accept the
precision values instead of running a test program:

```
HDF5_KNC_LDBL_DIG=21  HDF5_KNC_FLT128_DIG=0
hdf5_cv_ldouble_to_long_special=no
hdf5_cv_long_to_ldouble_special=no
hdf5_cv_ldouble_to_llong_accurate=yes
hdf5_cv_llong_to_ldouble_correct=yes
hdf5_cv_disable_some_ldouble_conv=no
```

Expected `H5pubconf.h` results:
- `H5_PAC_C_MAX_REAL_PRECISION 21`;
- `H5_HAVE_FLOAT128` undefined;
- `H5_LDOUBLE_TO_LLONG_ACCURATE 1`;
- `H5_LLONG_TO_LDOUBLE_CORRECT 1`.

The cross compiler has no `quadmath.h`, and `__DECIMAL_DIG__` under `-mknc` is 21.

Patch identities (before → after sha256 of the patched file):

| Patch | sha256 of patch | Target | Before | After |
|---|---|---|---|---|
| 0001-measured-cross-precision-macro.patch | `a0f4d4b89d9a15fcbcded1d8dcbe7bcab60b62076ae9fd6901d8f82183de0fd6` | m4/aclocal_fc.m4 | `777ba4b41775332f12aa802ce793031af692c76e8e811e05b02bd234685b37ab` | `aa483e5e764f81a96ce99a327f8e97eeb123e9787b22a12e8774e900b9de4400` |
| 0002-measured-cross-precision-configure.patch | `9ab4ccb320a960ee243b21bac425961eef4007d01e8f948a590cde1ff974be04` | configure | `965c596dace5b7a5a9931014333ed7ce5a56450a5519fa0f18efda40a69e50b5` | `5379d50bb20256770cf93475c2fc251202be961b4a5ceb51844a5606c4a912a7` |

Two parts of the build cannot run on the host:
- **`H5Tinit.c`** is produced by running `H5detect` on the target. See `README.md`, step 2.
- **`H5lib_settings.c`** is written on the host by `scripts/hdf5-host-generator.sh`, in the same
  format as the upstream generator.

## netCDF-C 4.9.2 / netCDF-Fortran 4.6.1

```
CC=k1om-mpss-linux-gcc FC=F77=k1om-mpss-linux-gfortran AR=k1om-mpss-linux-ar RANLIB=k1om-mpss-linux-ranlib
CFLAGS='-O1 -mknc -fno-tree-vectorize' FCFLAGS=FFLAGS='-O1 -mknc -fno-tree-vectorize'

# netCDF-C (after netcdf/0001-classic-dump-forward-declaration.patch;
#           libdispatch/dinstance.c 1258ebca... -> 06257a2a...)
CPPFLAGS=-I<hdf5>/include LDFLAGS='-L<hdf5>/lib -static-libgcc' LIBS='-lhdf5_hl -lhdf5 -lz -ldl -lm' \
configure --build=x86_64-pc-cygwin --host=x86_64-linux-gnu --prefix=<root>/toolchain/netcdf \
  --disable-shared --enable-static --enable-hdf5 --disable-dap --disable-byterange --disable-nczarr \
  --disable-plugins --disable-utilities --disable-testsets --disable-libxml2

# netCDF-Fortran
CPPFLAGS='-I<root>/toolchain/netcdf/include -I<hdf5>/include' \
LDFLAGS='-L<root>/toolchain/netcdf/lib -L<hdf5>/lib -static-libgcc -static-libgfortran' \
LIBS='-lnetcdf -lhdf5_hl -lhdf5 -lz -ldl -lm' \
configure --build=x86_64-pc-cygwin --host=x86_64-linux-gnu --prefix=<root>/toolchain/netcdf \
  --disable-shared --enable-static --disable-fortran-type-check --disable-doxygen
```

netCDF-C's configure adds `-fno-strict-aliasing` (recorded CFLAGS `-O1 -mknc -fno-tree-vectorize
-fno-strict-aliasing`).

The release netCDF was configured against an earlier HDF5 1.10.10 build of the same options. Its
headers are identical to the `hdf5-neutral` headers, so netCDF did not need a rebuild against
`hdf5-neutral`.

## MPICH 3.4.3

```
CC=k1om-mpss-linux-gcc FC=F77=k1om-mpss-linux-gfortran AR=k1om-mpss-linux-ar RANLIB=k1om-mpss-linux-ranlib
CFLAGS=FCFLAGS=FFLAGS='-O1 -mknc -fno-tree-vectorize'
LDFLAGS='-static-libgcc -static-libgfortran -Wl,--strip-debug'
configure --build=x86_64-pc-cygwin --host=x86_64-linux-gnu --prefix=<root>/toolchain/mpich-sirocco \
  --disable-shared --enable-static --disable-cxx --enable-fortran=all \
  --with-device=ch3:nemesis:tcp --with-pm=gforker --with-shared-memory=mmap \
  --with-cross=<root>/toolchain/mpich-measured-cross.env
```

MPICH's configure appends its default optimisation flag, so the recorded compile CFLAGS were
`-O1 -mknc -fno-tree-vectorize -O2`.

`mpich/measured-cross.env` holds the Fortran type sizes and kinds measured for the k1om gfortran.
MPICH's configure cannot run target programs when cross-compiling, so it reads them from this file.
