#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Sirocco: finish the MPICH build/install after build_mpich_sirocco.sh configured it.
# MPICH's own libmpi-linking programs (mpichversion, mpivars, examples/cpi) are linked with the
# memcpy fallback for the patch-0002 copy hook; afterwards the weak default hook is added to
# libmpi.a (add_mpich_copy_hook_fallback.sh).
#   env -i /bin/bash --noprofile --norc finish_mpich_sirocco.sh <root>
set -euo pipefail
export LC_ALL=C
R=$1
W=$R/toolchain/k1om-cross/bin
export PATH=$W:/usr/bin:/bin
BLD=$R/libbuild/mpich-sirocco
L=$R/logs/stage2-mpich
FB=$BLD/copy-hook-fallback.o
"$W/k1om-mpss-linux-gcc" -O1 -mknc -fno-tree-vectorize -c "$R/patches-public/mpich/copy-hook-fallback.c" -o "$FB"
cd "$BLD"
OV=("src_env_mpichversion_LDADD=lib/libmpi.la $FB" "src_env_mpivars_LDADD=lib/libmpi.la $FB" "cpi_LDADD=../lib/libmpi.la -lm $FB")
make -j8 "${OV[@]}" > "$L/build-2.log" 2>&1
echo BUILD_DONE
make "${OV[@]}" install > "$L/install.log" 2>&1
echo MPICH_SIROCCO_DONE
# Weak default copy hook inside libmpi.a (any MPI program links without supplying the hook).
bash "$R/scripts/add_mpich_copy_hook_fallback.sh" "$R"
