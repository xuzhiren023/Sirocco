#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Apply test of the public WRF series: export the touched files of WRF v4.8.0 (git blobs at the
# release commit, TEMPO at its gitlink), apply patches-public/wrf/series with patch -p1, and compare
# every touched file with the Sirocco tree.
#   apply_test_public.sh <upstream-git-clone> <series-dir> <sirocco-tree> <workdir>
set -u
UP=$1; S=$2; NEW=$3; WD=$4
rm -rf "$WD"; mkdir -p "$WD/t"
files=$(grep -h '^+++ b/' "$S"/*.patch | sed 's#^+++ b/##; s#\s.*##' | sort -u)
for f in $files; do
  mkdir -p "$WD/t/$(dirname "$f")"
  case $f in
    phys/TEMPO/*) git -C "$UP/phys/TEMPO" show "HEAD:${f#phys/TEMPO/}" > "$WD/t/$f" 2>/dev/null || rm -f "$WD/t/$f" ;;
    *) git -C "$UP" show "06d4240ae989cc3e50af412bb472df3d9048783c:$f" > "$WD/t/$f" 2>/dev/null || rm -f "$WD/t/$f" ;;
  esac
done
cd "$WD/t"
rc_all=0
while read -r p; do
  patch -p1 --no-backup-if-mismatch -s < "$S/$p"; rc=$?
  echo "apply $p exit=$rc"; [ $rc = 0 ] || rc_all=1
done < "$S/series"
nd=0; n=0
for f in $files; do
  n=$((n+1))
  if ! cmp -s "$f" "$NEW/$f"; then echo "DIFFERS $f"; nd=$((nd+1)); fi
done
echo "files=$n differ=$nd applyAllZero=$([ $rc_all = 0 ] && echo yes || echo no)"
