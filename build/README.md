<!-- SPDX-License-Identifier: Apache-2.0 -->
# Building Sirocco

This directory describes how the executables in `bin/` were built. The scripts in `scripts/` are
the scripts the release build ran. The exceptions are marked in the script table below.

Requirements are listed in `TOOLCHAIN.md`, and configure lines and measured cross answers in
`CONFIGURE_NOTES.md`.

Every step is a host build. Nothing runs on the card, except the HDF5 type-detection program in
step 2.

## Build-root layout

The scripts take a build root `<root>` (the release used `/cygdrive/e/sirocco-build`) with this
layout:

```
<root>/patches-public/{wrf,mpich}     = this repository's patches/
<root>/scripts/                       = this repository's build/scripts/
<root>/libsrc/mpich-3.4.3             MPICH 3.4.3 source with patches/mpich/0001 applied
<root>/libsrc-hdf5/hdf5-1.10.10       HDF5 1.10.10 source
<root>/src/WRF-sirocco                WRF v4.8.0 + patches/wrf
<root>/toolchain/k1om-cross/bin       thin wrappers to the cross tools (made by build_mpich_sirocco.sh)
<root>/toolchain/gcc-lra              f951 with the LRA correction, libgomp.spec, bin/ wrapper
<root>/toolchain/openmp               libgomp.a (lib64) and omp_lib modules (finclude)
<root>/toolchain/{mpich-sirocco,netcdf,hdf5-neutral}            installed libraries
<root>/toolchain/{scientific-hdf5,scientific-netcdf4}           earlier HDF5 1.10.10 / netCDF 4.9.2
                                      k1om prefixes of the same recipes (steps 2 and 7)
<root>/toolchain/{openmp-neutral,gcc-runtime-neutral}/lib64     path-rewritten runtime copies (step 8)
<root>/out/stage2-knc-objects, out/stage2-rsl-o1-objects, out/stage3-ext-o1   link inputs
<root>/out/release                    executables
```

The `stage2-*`, `stage3-*`, `work-stage3` and `scientific-*` names are the directory names the
release build used; the scripts are kept as run, so they keep these names. They carry no meaning
beyond the order in which the directories were made.

## Steps

Run every step in a clean Cygwin shell (`env -i /bin/bash --noprofile --norc`). A shell that has
inherited `MSYSTEM` from Git Bash makes the netCDF configure detect MinGW and fail.

1. **Toolchain.** Install the cross toolchain, `toolchain/gcc-lra` and `toolchain/openmp` as
   described in `TOOLCHAIN.md`.

2. **HDF5 1.10.10.**
   - Get the official `hdf5-1.10.10.tar.gz` (sha256 `a6877ab7bd5d769d2d68618fdb54beb50263dcc2a8c157fe7e2186925cdb02db`).
   - Set up the host-side helpers: copy `hdf5/shim/*` to `<root>/work-stage3/hdf5-shim/bin` and make
     them executable. The shims are neutral `whoami`/`hostname`/`uname`. Copy
     `scripts/hdf5-host-generator.sh` to `<root>/work-stage3/`.
   - Run `SIROCCO_ROOT=<root> HDF5_PATCHES=<repo>/build/hdf5/patches CROSS_BIN=<cross bin> bash scripts/build_hdf5_neutral.sh`
     from this repository's `build/` directory.
   - The script applies the two configure patches and checks their before/after hashes.
   - After configure it runs `scripts/normalise_hdf5_settings.py` on `src/libhdf5.settings`: the
     "Configured on", "Configured by" and "Uname information" values become neutral text of the
     same length, so the settings text embedded in `libhdf5.a` names no build user, host, kernel
     version or time zone. In the release this normalisation was applied after the build instead:
     `H5lib_settings.c` was regenerated with `hdf5-host-generator.sh`, `H5lib_settings.o`
     recompiled with the build's flags and replaced in `libhdf5.a`. Only that member changed, and
     the result is the same as running the step before `make`.
   - It also needs the measured cross answers (`CONFIGURE_NOTES.md`) and `H5Tinit.o`. HDF5 generates
     `H5Tinit.c` by running `H5detect` on the target, so `H5detect` must run once on a KNC card.
     The release reused the `H5Tinit.o` of an earlier card-generated build of the same version and
     options, byte for byte. Put it in `<root>/work-stage3/hdf5-prebuilt/H5Tinit.o`.
   - The script reads the answers from an earlier installed `H5pubconf.h` in `HDF5_PREVIOUS_PREFIX`
     (default `<root>/toolchain/scientific-hdf5`, an earlier HDF5 1.10.10 k1om build with the same
     options; its headers are identical to those of `hdf5-neutral`). Without one, export the values
     from `CONFIGURE_NOTES.md` and remove those checks.
   - The output prefix is `toolchain/hdf5-neutral`. The script also copies zlib 1.3.1 (`libz.a`,
     `zlib.h`, `zconf.h`) into it from `ZLIB_PREFIX` (default: `HDF5_PREVIOUS_PREFIX`).
   - **zlib.** The release used a prebuilt k1om `libz.a` of zlib 1.3.1 (sha256
     `9a555a23a88a5dd7bf8617dfa97ebe40c1fa65d0d40f419b6455e89b53df45ff`). How it was compiled is not
     recorded. A rebuild from the official `zlib-1.3.1.tar.gz` (sha256
     `9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23`) would be, for example,
     `CC=k1om-mpss-linux-gcc AR=k1om-mpss-linux-ar RANLIB=k1om-mpss-linux-ranlib CFLAGS='-O1 -mknc -fno-tree-vectorize' ./configure --static --prefix=<zlib prefix> && make && make install`,
     then `ZLIB_PREFIX=<zlib prefix>`. This recipe was not used for the release and has not been
     tested; its `libz.a` will not be byte-identical to the release one.

3. **netCDF-C 4.9.2 and netCDF-Fortran 4.6.1.**
   - Apply `netcdf/0001-classic-dump-forward-declaration.patch` to netCDF-C.
   - Configure both packages for k1om as given in `CONFIGURE_NOTES.md`, with prefix
     `toolchain/netcdf`, then run `make` and `make install`.

4. **MPICH 3.4.3.**
   - Extract the tarball to `<root>/libsrc/mpich-3.4.3` and apply `patches/mpich/0001`.
   - Copy `mpich/measured-cross.env` to `<root>/toolchain/mpich-measured-cross.env`.
   - Run `scripts/build_mpich_sirocco.sh <root> <cross bin>`. It copies the tree, applies 0101 and
     0102, then configures, builds and installs.
   - Its first `make` exited 2 in the release build: MPICH's own utility programs need the copy
     hook.
   - Then run `scripts/finish_mpich_sirocco.sh <root>`. It relinks those programs with
     `copy-hook-fallback.c`, installs into `toolchain/mpich-sirocco` and adds the weak default
     hook to `libmpi.a` (`add_mpich_copy_hook_fallback.sh`). It exited 0.

5. **WRF.**
   - Check out v4.8.0 and apply `patches/wrf` (see `patches/README.md`) into
     `<root>/src/WRF-sirocco`.
   - Source an environment made from `env.sh.example`.
   - Run `printf '1\n1\n' | bash ./configure`. This selects the k1om dm+sm entry with basic
     nesting; patch 0008 puts the full compile recipe into `configure.wrf`.
   - Run `csh ./compile -j 6 em_real`.
   - The WRF utilities `test_io_idx` and `diffwrf` fail to link (`cannot find -lgomp`; the cross
     driver ignores `LIBRARY_PATH`). `make -i` continues past them, and the executables in
     `main/` are not the release link (step 9).

6. **Kernels and -O1 RSL objects.**
   - `make -f <WRF>/knc/Makefile -C <root>/out/stage2-knc-objects SRC=<WRF>/knc` builds the
     kernels.
   - `make -f <WRF>/knc/Makefile -C <root>/out/stage2-rsl-o1-objects SRC=<WRF>/knc rsl-o1` builds
     the three -O1 RSL objects; it needs a finished step 5.

7. **-O1 external libraries.**
   - `scripts/build_ext_o1.sh` reruns WRF's make invocations for RSL_LITE, io_netcdf,
     io_grib_share, io_grib1 and io_int with `-O1 -fno-tree-vectorize`. It runs in a copy of
     `external/` (`<root>/work-stage3/ext-o1`) and sources `<root>/env.sh` (made from
     `env.sh.example`).
   - Parameters: `SIROCCO_ROOT` (build root), `NETCDF_PREFIX` (netCDF prefix for io_netcdf; the
     release used `<root>/toolchain/scientific-netcdf4`, an earlier netCDF 4.9.2 k1om build of the
     same recipe whose C headers and Fortran module contents equal those of `toolchain/netcdf`) and
     `HDF5_PREFIX` (named only on the utility link lines; release: `<root>/toolchain/scientific-hdf5`).
     Their defaults are the release values.
   - Before running it, remove existing objects and archives from that copy so that every member
     is rebuilt.
   - Copy the five archives (`librsl_lite.a`, `libwrfio_nf.a`, `libio_grib_share.a`,
     `libio_grib1.a`, `libwrfio_int.a`) to `<root>/out/stage3-ext-o1`.
   - io_int's `make` exits 2 at the same utility links as in step 5; its archive is complete.

8. **Path-neutral runtime copies (optional).**
   - `scripts/rewrite_runtime_paths.py <orig.a> <copy.a> <strings.json> /build/gcc-5.1.1-knc <out.json>`
     writes a copy of a static archive. Each build-directory `__FILE__` string listed in
     `strings.json` is overwritten in place with a neutral path of the same length, and the script
     proves that no other byte changed.
   - The release applied it to `libgfortran.a` (5 strings) and `libgomp.a` (2 strings). The copies
     went to `toolchain/gcc-runtime-neutral/lib64` and `toolchain/openmp-neutral/lib64`.
   - Without this step, point those two directories at the original archives. Only the embedded
     path strings differ.

9. **Link.** For each program, run
   `CROSS_BIN=<cross bin> scripts/link_sirocco_release.sh <root> wrf|real|ndown|tc`.
   - Inputs: WRF's own em_real link line, the kernel objects, the three -O1 RSL objects ahead of
     `librsl_lite.a`, and the -O1 external archives.
   - Wrap options: `-Wl,--wrap=_gfortran_string_len_trim -Wl,--wrap=memcpy -Wl,--wrap=memmove`.
   - Runtime options: `-static-libgfortran -static-libgcc -Wl,--strip-debug`.
   - Output: `out/release/sirocco[-real|-ndown|-tc].mic`, with a link map and the argv. All four
     links exited 0 in the release build.

The link maps and expanded link commands record the build host's sysroot path. They are build
records; do not publish them.

## Scripts

| Script | Status |
|---|---|
| `scripts/link_sirocco_release.sh` | As run for the release (one comment reworded since) |
| `scripts/build_mpich_sirocco.sh`, `finish_mpich_sirocco.sh`, `add_mpich_copy_hook_fallback.sh` | As run (header comments reworded since) |
| `scripts/build_ext_o1.sh` | Public copy: build root and the two library prefixes are parameters whose defaults are the release values; commands otherwise as run |
| `scripts/rewrite_runtime_paths.py` | As run |
| `scripts/apply_test_public.sh` | As run (patch apply test) |
| `scripts/hdf5-host-generator.sh` | As run (`RUNSERIAL` for the HDF5 build); only the header comment it writes into `H5lib_settings.c` was reworded since, which leaves `H5lib_settings.o` byte-identical |
| `scripts/normalise_hdf5_settings.py` | As run (settings-text normalisation, see step 2) |
| `scripts/build_hdf5_neutral.sh` | Public copy: root, patch, cross-tool and earlier-prefix paths are parameters, the log directory is created, and the normalisation step was added; not re-run in this form |
| `env.sh.example` | Template of the release environment file; not run in this form |
| `gcc/k1om-mpss-linux-gfortran.wrapper` | Template of the release wrapper; placeholders to replace |

The scripts, the `hdf5/shim` files and the gfortran wrapper template are stored with the executable
bit set. If a checkout loses it (for example with `core.filemode=false`), run `chmod +x` on them:
a shim on `PATH` without it is skipped (the settings normalisation of step 2 still replaces the user
and host lines).

The static-check and comparison tools used for the release (ELF/NEEDED/string/mnemonic gates,
archive and function comparisons) contain build-host specifics and are not included.
