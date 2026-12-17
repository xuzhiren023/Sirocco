#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Link the Sirocco WRF 4.8.0 KNC release executables (wrf, real, ndown, tc) from the patched
# WRF tree, the IMCI kernel objects, the rebuilt MPICH prefix, the -O1 external libraries,
# the rebuilt HDF5 and the path-neutral GCC runtime archives.
#
# Usage (clean Cygwin environment, e.g. env -i /bin/bash --noprofile --norc):
#   CROSS_BIN=<dir with k1om-mpss-linux-gfortran> link_sirocco_release.sh <root> <wrf|real|ndown|tc>
# <root> holds src/WRF-sirocco, toolchain/{gcc-lra,openmp,openmp-neutral,gcc-runtime-neutral,
# mpich-sirocco,netcdf,hdf5-neutral} and out/stage2-knc-objects, out/stage2-rsl-o1-objects,
# out/stage3-ext-o1. Output: <root>/out/release/sirocco[-<prog>].mic, each with .map and link argv.
#
# Link line = WRF's own em_real link line plus the kernel objects and the three --wrap
# options. RSL_LITE c_code.o (halo B1), rsl_bcast.o and f_pack.o are the -O1 objects from
# `knc/Makefile rsl-o1` (out/stage2-rsl-o1-objects, the recipe they were qualified with);
# they sit in front of librsl_lite.a and replace its -O2 members, as on the release link line.
# External libraries RSL_LITE, io_grib1, io_grib_share, io_int and io_netcdf: the -O1
# -fno-tree-vectorize archives in out/stage3-ext-o1 (the release recipe; members identical to the
# predecessor build's archives apart from the three patched RSL members, which equal the rsl-o1 objects).
# Runtimes: stock futex libgomp (toolchain/openmp-neutral) and the cross GCC 5.1.1 libgfortran
# (toolchain/gcc-runtime-neutral) are private copies whose build-path __FILE__ strings were
# overwritten in place with same-length neutral paths (scripts/rewrite_runtime_paths.py); their -L
# directories come first, so the linker takes these copies. HDF5: neutral rebuild (hdf5-neutral).
# No fast-math; the link driver flags only repeat the compile recipe.
set -euo pipefail
export LC_ALL=C
R=$1; P=$2
: "${CROSS_BIN:?set CROSS_BIN to the k1om cross-compiler bin directory}"
T=$R/toolchain
W=$R/src/WRF-sirocco
K=$R/out/stage2-knc-objects
RO1=$R/out/stage2-rsl-o1-objects
MP=$T/mpich-sirocco
NC=$T/netcdf
H5=$T/hdf5-neutral
X=$R/out/stage3-ext-o1
OUT=$R/out/release
case $P in
  wrf)   NAME=sirocco;       MAIN=(wrf.o module_wrf_top.o) ;;
  real)  NAME=sirocco-real;  MAIN=(real_em.o ../dyn_em/module_initialize_real.o) ;;
  ndown) NAME=sirocco-ndown; MAIN=(ndown_em.o ../dyn_em/module_initialize_real.o) ;;
  tc)    NAME=sirocco-tc;    MAIN=(tc_em.o ../dyn_em/module_initialize_real.o) ;;
  *) echo "bad program $P"; exit 2 ;;
esac
mkdir -p "$OUT"
export PATH=$T/gcc-lra/bin:$MP/bin:$CROSS_BIN:/usr/bin:/bin
export MPICH_FC=$T/gcc-lra/bin/k1om-mpss-linux-gfortran
cd "$W/main"
KOBJ=(
  $K/pd-xflux.o $K/pd-yflux.o $K/hdiff-pf.o $K/sint-pf.o $K/advect-pf.o $K/sw.o $K/acoustic2.o
  $RO1/c_code.o $RO1/rsl_bcast.o $RO1/f_pack.o
  $K/pack.o $K/memcpy_wrap.o $K/phi_thr_copy.o $K/copy.o )
argv=( $MP/bin/mpif90 -Wl,-Map,$OUT/$NAME.map -o $OUT/$NAME.mic
  -fopenmp -O2 -fno-tree-vectorize -w -ffree-form -ffree-line-length-none -fconvert=big-endian -frecord-marker=4
  -I$T/openmp/finclude -L$T/openmp-neutral/lib64 -L$T/gcc-runtime-neutral/lib64 -static-libgfortran -static-libgcc -Wl,--strip-debug
  "${MAIN[@]}" "${KOBJ[@]}" libwrflib.a
  $W/external/fftpack/fftpack5/libfftpack.a $X/libio_grib1.a $X/libio_grib_share.a
  $X/libwrfio_int.a -L$W/external/esmf_time_f90 -lesmf_time $X/librsl_lite.a
  $W/frame/module_internal_header_util.o $W/frame/pack_utils.o
  -L$X -lwrfio_nf -L$NC/lib -lnetcdff -lnetcdf
  -L$NC/lib -L$H5/lib -static-libgcc -lnetcdf -lm -lhdf5_hl -lhdf5 -lz -ldl -lm
  -L$NC/lib -lnetcdff -L$NC/lib -L$H5/lib -static-libgcc -static-libgfortran -lnetcdf -lm -lnetcdf -lhdf5_hl -lhdf5 -lz -ldl -lm
  $K/len_trim_wrap.o
  -Wl,--wrap=_gfortran_string_len_trim -Wl,--wrap=memcpy -Wl,--wrap=memmove )
printf '%s\n' "${argv[@]}" > "$OUT/$NAME.link-argv.txt"
"${argv[0]}" -show "${argv[@]:1}" > "$OUT/$NAME.link-expanded.txt"
set +e
"${argv[@]}"
rc=$?
echo "link $P exit=$rc"
exit $rc
