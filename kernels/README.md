<!-- SPDX-License-Identifier: Apache-2.0 -->
# Sirocco native KNC kernels

`knc/` is a copy of the `knc/` directory that `patches/wrf/0112-knc-kernels.patch` adds to the WRF
tree. These are the sources of the objects linked into the release executables. Each `.S` file
is the maintained source of its kernel. Several were first produced by internal code generators,
which are not part of this repository. The header of each file states the entry signatures, the
register ABI and the decline contract.

| File | Entry points | Used by |
|---|---|---|
| `hdiff-pf.S` (K2) | `phi_hd_h1_`, `phi_hd_h2_`, `phi_hd_tend_` | `horizontal_diffusion_s` (dyn_em/module_diffusion_em.F, patch 0101) |
| `advect-pf.S` (K6) | `phi_as_f5_`, `phi_adv_vf3_`, `phi_adv_hf5_`, `phi_adv_hf5w_`, `phi_pd_vz_`, `phi_pd_lim_`, `phi_adv_divtest_` (no caller) | dyn_em/module_advect_em.F (patch 0102) |
| `pd-xflux.S`, `pd-yflux.S` (K6) | `phi_pd_xphase_`, `phi_pd_yphase_` | positive-definite fifth-order x/y flux phase in module_advect_em (patch 0102) |
| `sint-pf.S` (K4) | `phi_sint_pass_` | share/sint.F nest interpolation (patch 0103) |
| `sw.S` (K5) | `phi_sw_gblock_` | RRTMG shortwave g-point bundle (patch 0104) |
| `acoustic2.S` (K9) | `phi_acoustic_wsp_` | fused advance_w + sumflux + calc_p_rho (patch 0105) |
| `pack.S` (K7) | `phi_pk_pack_`, `phi_pk_unpack_`, `phi_pk_pack_nc_`, `phi_pk_unpack_nc_` | RSL_LITE halo pack/unpack (patch 0111) |
| `copy.S` (K17) | `phi_copy_dwords`, `phi_move_dwords_fwd` | `memcpy_wrap.c`, `phi_thr_copy.c` |
| `memcpy_wrap.c` | `__wrap_memcpy`, `__wrap_memmove` | link option `-Wl,--wrap=memcpy -Wl,--wrap=memmove` |
| `len_trim_wrap.c` | `__wrap__gfortran_string_len_trim` | link option `-Wl,--wrap=_gfortran_string_len_trim` |
| `phi_thr_copy.c` | `phi_threaded_copy` | MPICH typerep copy hook (patches/mpich/0102) |

Build (k1om cross tools on `PATH`):

```sh
make -f /path/to/WRF/knc/Makefile -C <objdir> SRC=/path/to/WRF/knc          # kernels and wrappers
make -f /path/to/WRF/knc/Makefile -C <objdir> SRC=/path/to/WRF/knc rsl-o1   # -O1 RSL_LITE halo objects, after ./compile
```

Recipes:
- The `.S` files are assembled by `k1om-mpss-linux-gcc -c`.
- The wrappers are compiled with `-O1 -mknc`.
- `phi_thr_copy.c` is compiled with `-O1 -mknc -fno-pic -fopenmp`.

The objects linked into the release are byte-identical to objects rebuilt from these sources with
these recipes.

Every IMCI kernel returns 0 ("declined") for shapes it does not handle, and the caller then runs
the upstream Fortran loop. `phi_pd_lim_` is the exception: it updates the face fluxes in place
and has no decline exit.

`phi_as_f5_` evaluates its flux rows in double precision. A declined tile runs the upstream loop
in default (single) precision, so results can round differently between tiles. This effect has
not been measured.
