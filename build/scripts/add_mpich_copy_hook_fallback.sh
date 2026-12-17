#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Add the weak default copy hook (patches-public/mpich/copy-hook-fallback.c) to the installed
# libmpi.a as member sirocco_copy_hook_fallback.o, so that any MPI program links without
# supplying phi_threaded_copy.  Idempotent (the member is replaced).
#   env -i /bin/bash --noprofile --norc add_mpich_copy_hook_fallback.sh <root>
set -euo pipefail
export LC_ALL=C
R=$1
W=$R/toolchain/k1om-cross/bin
export PATH=$W:/usr/bin:/bin
LIB=$R/toolchain/mpich-sirocco/lib/libmpi.a
TMP=$R/libbuild/mpich-sirocco/hook
mkdir -p "$TMP"
cd "$TMP"
k1om-mpss-linux-gcc -O1 -mknc -fno-tree-vectorize -c "$R/patches-public/mpich/copy-hook-fallback.c" -o sirocco_copy_hook_fallback.o
k1om-mpss-linux-ar rs "$LIB" sirocco_copy_hook_fallback.o
echo "added sirocco_copy_hook_fallback.o to $LIB"
