#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Sirocco: build MPICH 3.4.3 (ch3:nemesis:tcp, gforker, mmap shared memory, static)
# for k1om with the Sirocco MPICH patches applied. Run under Cygwin bash with a clean environment:
#   env -i /bin/bash --noprofile --norc build_mpich_sirocco.sh <root> <cross-bin-dir>
#   <root>          build root holding libsrc/mpich-3.4.3, patches-public/mpich, toolchain/
#                   (libsrc/mpich-3.4.3 = MPICH 3.4.3 with patches-public/mpich/0001 applied;
#                   this script applies the Sirocco patches 01xx)
#   <cross-bin-dir> directory with k1om-mpss-linux-{gcc,gfortran,ar,ranlib}
set -euo pipefail
export LC_ALL=C
R=$1
XREAL=$2
export PATH=/usr/bin:/bin
# Neutral compiler names: thin wrappers so configure/initinfo record only paths below the build root.
W=$R/toolchain/k1om-cross/bin
mkdir -p "$W"
for t in gcc gfortran ar ranlib; do
  printf '#!/bin/bash\nexec %s/k1om-mpss-linux-%s "$@"\n' "$XREAL" "$t" > "$W/k1om-mpss-linux-$t"
  chmod +x "$W/k1om-mpss-linux-$t"
done
export PATH=$W:/usr/bin:/bin
export CC=$W/k1om-mpss-linux-gcc FC=$W/k1om-mpss-linux-gfortran F77=$W/k1om-mpss-linux-gfortran
export CFLAGS='-O1 -mknc -fno-tree-vectorize' FCFLAGS='-O1 -mknc -fno-tree-vectorize' FFLAGS='-O1 -mknc -fno-tree-vectorize'
export LDFLAGS='-static-libgcc -static-libgfortran -Wl,--strip-debug'
export AR=$W/k1om-mpss-linux-ar RANLIB=$W/k1om-mpss-linux-ranlib
SRC=$R/libsrc/sirocco/mpich-3.4.3
BLD=$R/libbuild/mpich-sirocco
prefix=$R/toolchain/mpich-sirocco
L=$R/logs/stage2-mpich
mkdir -p "$L"
if [ ! -d "$SRC" ]; then
  mkdir -p "$R/libsrc/sirocco"
  cp -a "$R/libsrc/mpich-3.4.3" "$R/libsrc/sirocco/"
  (cd "$SRC" && for p in "$R"/patches-public/mpich/01*.patch; do echo "== $p"; patch -p1 --no-backup-if-mismatch < "$p"; done) > "$L/patch.log" 2>&1
fi
mkdir -p "$BLD" "$prefix"
cd "$BLD"
"$SRC/configure" --build=x86_64-pc-cygwin --host=x86_64-linux-gnu --prefix="$prefix" \
  --disable-shared --enable-static --disable-cxx --enable-fortran=all --with-device=ch3:nemesis:tcp \
  --with-pm=gforker --with-shared-memory=mmap --with-cross="$R/toolchain/mpich-measured-cross.env" > "$L/configure.log" 2>&1
echo CONFIGURE_DONE
make -j8 > "$L/build.log" 2>&1
echo BUILD_DONE
make install > "$L/install.log" 2>&1
echo MPICH_SIROCCO_DONE
