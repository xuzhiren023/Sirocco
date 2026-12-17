#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Public copy of the script that built the released HDF5; not re-run in this form. Changes against
# the run copy: the build root, the patch directory, the cross-tool directory and the earlier
# prefixes are parameters (SIROCCO_ROOT, HDF5_PATCHES, CROSS_BIN, HDF5_PREVIOUS_PREFIX,
# ZLIB_PREFIX), the log directory is created, and the settings-text normalisation below was added.
# In the release that normalisation was applied after this script had run: H5lib_settings.c was
# regenerated from the normalised libhdf5.settings, H5lib_settings.o recompiled with the build's
# flags and replaced in libhdf5.a (the only member that changed; see build/README.md step 2).
# Neutral HDF5 1.10.10 build for the k1om cross toolchain (host only, no card contact).
# Recipe of the earlier HDF5 k1om build script (CFLAGS -O1 -mknc -fno-tree-vectorize, LDFLAGS
# -static-libgcc, same configure options), with:
#  * the official tarball (sha256 a6877ab7...) extracted under the neutral build root,
#  * locked patches 0001 (m4/aclocal_fc.m4) and 0002 (configure), before/after hashes checked,
#  * the card-measured configure answers recovered from the previous build's installed
#    H5pubconf.h (H5_PAC_C_MAX_REAL_PRECISION 21, no float128; conversion-test defines), the
#    precision value cross-checked on the host against the cross compiler's float.h (DECIMAL_DIG 21),
#  * neutral identity (whoami/hostname/uname shims) and compiler/archiver found through the neutral
#    wrapper directory toolchain/k1om-cross/bin, so libhdf5.settings names no private path,
#  * H5Tinit.o (compiled H5detect output; H5detect must execute on the target) reused byte for byte
#    from the previous card-built libhdf5.a; H5lib_settings.c written by hdf5-host-generator.sh.
set -euo pipefail
export LC_ALL=C
R=${SIROCCO_ROOT:-/cygdrive/e/sirocco-build}
W=$R/work-stage3
SRC=$R/libsrc-hdf5/hdf5-1.10.10
BLD=$R/libbuild/hdf5
PREFIX=$R/toolchain/hdf5-neutral
# Earlier HDF5 1.10.10 k1om prefix of the same recipe (source of the measured configure answers)
# and the prefix holding the prebuilt zlib 1.3.1 (libz.a, zlib.h, zconf.h).
OLD=${HDF5_PREVIOUS_PREFIX:-$R/toolchain/scientific-hdf5}
ZLIB=${ZLIB_PREFIX:-$OLD}
# Public copy: the two locked HDF5 patches are in build/hdf5/patches of this repository.
PATCHES=${HDF5_PATCHES:?set HDF5_PATCHES to build/hdf5/patches}
# Public copy: CROSS_BIN = directory with the k1om-mpss-linux cross tools (was a local path).
export PATH=$W/hdf5-shim/bin:$R/toolchain/k1om-cross/bin:${CROSS_BIN:?set CROSS_BIN}:/usr/bin:/bin
export CC=k1om-mpss-linux-gcc AR=k1om-mpss-linux-ar RANLIB=k1om-mpss-linux-ranlib
export CFLAGS='-O1 -mknc -fno-tree-vectorize' LDFLAGS='-static-libgcc'
test "$($CC -dumpmachine)" = k1om-mpss-linux
sha() { sha256sum "$1" | cut -c1-64; }
# patches
for p in "0001-measured-cross-precision-macro.patch m4/aclocal_fc.m4 a0f4d4b89d9a15fcbcded1d8dcbe7bcab60b62076ae9fd6901d8f82183de0fd6 777ba4b41775332f12aa802ce793031af692c76e8e811e05b02bd234685b37ab aa483e5e764f81a96ce99a327f8e97eeb123e9787b22a12e8774e900b9de4400" \
         "0002-measured-cross-precision-configure.patch configure 9ab4ccb320a960ee243b21bac425961eef4007d01e8f948a590cde1ff974be04 965c596dace5b7a5a9931014333ed7ce5a56450a5519fa0f18efda40a69e50b5 5379d50bb20256770cf93475c2fc251202be961b4a5ceb51844a5606c4a912a7"; do
  set -- $p
  test "$(sha $PATCHES/$1)" = "$3" || { echo "patch hash mismatch $1"; exit 2; }
  cur=$(sha $SRC/$2)
  if [ "$cur" = "$5" ]; then echo "already applied $1"; continue; fi
  test "$cur" = "$4" || { echo "unexpected before-hash $2: $cur"; exit 2; }
  (cd $SRC && patch -p1 --no-backup-if-mismatch < $PATCHES/$1)
  test "$(sha $SRC/$2)" = "$5" || { echo "after-hash mismatch $2"; exit 2; }
  echo "applied $1: $2 $4 -> $5"
done
# quadmath must be absent (upstream no-quadmath branch, as in the original build)
if printf '#include <quadmath.h>\n' | $CC -E -x c - >/dev/null 2>&1; then echo 'unexpected quadmath.h'; exit 2; fi
dd=$(echo | $CC -mknc -E -dM -include float.h -x c - | awk '$2=="__DECIMAL_DIG__"{print $3}')
test "$dd" = 21
# measured answers recovered from the previous card-built configuration (installed H5pubconf.h)
grep -q '^#define H5_PAC_C_MAX_REAL_PRECISION 21$' $OLD/include/H5pubconf.h
! grep -q '^#define H5_HAVE_FLOAT128' $OLD/include/H5pubconf.h
export HDF5_KNC_LDBL_DIG=21 HDF5_KNC_FLT128_DIG=0
cv() { if grep -q "^#define H5_$1 1$" $OLD/include/H5pubconf.h; then echo yes; else grep -q "^/\* #undef H5_$1 \*/$" $OLD/include/H5pubconf.h && echo no; fi; }
for n in ldouble_to_long_special long_to_ldouble_special ldouble_to_llong_accurate llong_to_ldouble_correct disable_some_ldouble_conv; do
  N=$(echo $n | tr a-z A-Z); v=$(cv $N); test -n "$v"; export hdf5_cv_$n=$v; echo "hdf5_cv_$n=$v"
done
# prefix: zlib exactly as in the previous prefix (unchanged prebuilt zlib 1.3.1, no private strings)
mkdir -p $PREFIX/include $PREFIX/lib $BLD $W/logs
cp -p $ZLIB/include/zlib.h $ZLIB/include/zconf.h $PREFIX/include/
cp -p $ZLIB/lib/libz.a $PREFIX/lib/
cd $BLD
if [ ! -f Makefile ]; then
  bash $SRC/configure --build="$(gcc -dumpmachine)" --host=x86_64-linux-gnu \
    --prefix="$PREFIX" --with-zlib="$PREFIX" --disable-shared --enable-static --enable-hl \
    --disable-fortran --disable-cxx --disable-tools --disable-tests > $W/logs/hdf5-configure.log 2>&1
fi
echo configure-done
# Replace the build-host lines of the settings text ("Configured on", "Configured by", "Uname
# information") with neutral text of the same length before make embeds it in H5lib_settings.c.
python3 -I "$(dirname "$0")/normalise_hdf5_settings.py" $BLD/src/libhdf5.settings
# Build. RUNSERIAL is the host generator: it writes H5lib_settings.c (target-independent text)
# and, for H5detect (which must execute on the KNC target), a placeholder H5Tinit.c only.
cd $BLD
rm -f src/H5Tinit.lo src/H5Tinit.o src/H5Tinit.c
make -j6 RUNSERIAL="bash $W/hdf5-host-generator.sh" > $W/logs/hdf5-build.log 2>&1
echo build-1-done
# Replace the placeholder object by the card-generated H5Tinit.o of the previous build (byte copy),
# then let make relink libhdf5 from it; H5Tinit.c stays newer than H5detect, so it is not regenerated.
cp -p $W/hdf5-prebuilt/H5Tinit.o src/H5Tinit.o
touch src/H5Tinit.o src/H5Tinit.lo
make -j6 RUNSERIAL="bash $W/hdf5-host-generator.sh" > $W/logs/hdf5-build-2.log 2>&1
echo build-2-done
make RUNSERIAL="bash $W/hdf5-host-generator.sh" install > $W/logs/hdf5-install.log 2>&1
echo install-done
