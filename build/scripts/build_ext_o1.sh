#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Rebuild the RSL_LITE and io_* external archives at the release -O1 recipe (configure.wrf
# FCOPTIM/CFLAGS_LOCAL "-O1 -fno-tree-vectorize", the recipe of the card-run predecessor build).
# The make invocations are those of the WRF compile log with -O2 -> -O1, run in a copy of the
# external directories (<root>/work-stage3/ext-o1), so the WRF tree stays untouched.
# Public copy: the build root and the two library prefixes are parameters whose defaults are the
# values of the release run (otherwise the commands are as run):
#   SIROCCO_ROOT  build root (release: /cygdrive/e/sirocco-build)
#   NETCDF_PREFIX netCDF prefix for io_netcdf (release: <root>/toolchain/scientific-netcdf4, an
#                 earlier netCDF 4.9.2 k1om build of the same recipe whose headers equal toolchain/netcdf)
#   HDF5_PREFIX   HDF5 prefix named on the utility link lines (release: <root>/toolchain/scientific-hdf5)
set -u
R=${SIROCCO_ROOT:-/cygdrive/e/sirocco-build}
NCP=${NETCDF_PREFIX:-$R/toolchain/scientific-netcdf4}
H5P=${HDF5_PREFIX:-$R/toolchain/scientific-hdf5}
. $R/env.sh
cd $R/work-stage3/ext-o1
[ -e inc ] || ln -s $R/src/WRF-sirocco/inc inc
[ -e frame ] || ln -s $R/src/WRF-sirocco/frame frame
( cd $R/work-stage3/ext-o1/external/io_netcdf ; \
          make -j 6 NETCDFPATH="$NCP" RANLIB="k1om-mpss-linux-ranlib" CPP="/lib/cpp -P -nostdinc" \
          CC="k1om-mpss-linux-gcc -mknc" CFLAGS="-w -O1 -fno-tree-vectorize -c  -DRPC_TYPES=1  -DDM_PARALLEL -DLANDREAD_STUB=1 -DMAX_HISTORY=25 -DNMM_CORE=0" NETCDF4_DEP_LIB="-L$NCP/lib -L$H5P/lib -static-libgcc -lnetcdf -lm -lhdf5_hl -lhdf5 -lz -ldl -lm -L$NCP/lib -lnetcdff -L$NCP/lib -L$H5P/lib -static-libgcc -static-libgfortran -lnetcdf -lm -lnetcdf -lhdf5_hl -lhdf5 -lz -ldl -lm" \
          FC="k1om-mpss-linux-gfortran -mknc  -fopenmp -O1 -fno-tree-vectorize -w -ffree-form -ffree-line-length-none -fconvert=big-endian -frecord-marker=4   -I$R/toolchain/openmp/finclude" TRADFLAG="-traditional-cpp -DUSE_NETCDF4_FEATURES -DWRFIO_NCD_LARGE_FILE_SUPPORT" AR="k1om-mpss-linux-ar" ARFLAGS="ru" )
echo "rc=$?"
( cd $R/work-stage3/ext-o1/external/io_grib_share ; \
          make -j 6 CC="k1om-mpss-linux-gcc -mknc" CFLAGS="-w -O1 -fno-tree-vectorize -c  -DRPC_TYPES=1  -DDM_PARALLEL -DLANDREAD_STUB=1 -DMAX_HISTORY=25 -DNMM_CORE=0" RM="rm -f" RANLIB="k1om-mpss-linux-ranlib" CPP="/lib/cpp -P -nostdinc" \
          FC="k1om-mpss-linux-gfortran -mknc  -I.  -w -ffree-form -ffree-line-length-none -fconvert=big-endian -frecord-marker=4   -I$R/toolchain/openmp/finclude " TRADFLAG="-traditional-cpp -DUSE_NETCDF4_FEATURES -DWRFIO_NCD_LARGE_FILE_SUPPORT" AR="k1om-mpss-linux-ar" ARFLAGS="ru" archive)
echo "rc=$?"
( cd $R/work-stage3/ext-o1/external/io_grib1 ; \
          make -j 6 CC="k1om-mpss-linux-gcc -mknc" CFLAGS="-w -O1 -fno-tree-vectorize -c  -DRPC_TYPES=1  -DDM_PARALLEL -DLANDREAD_STUB=1 -DMAX_HISTORY=25 -DNMM_CORE=0" RM="rm -f" RANLIB="k1om-mpss-linux-ranlib" CPP="/lib/cpp -P -nostdinc" \
          FC="k1om-mpss-linux-gfortran -mknc  -I.  -w -ffree-form -ffree-line-length-none -fconvert=big-endian -frecord-marker=4   -I$R/toolchain/openmp/finclude " TRADFLAG="-traditional-cpp -DUSE_NETCDF4_FEATURES -DWRFIO_NCD_LARGE_FILE_SUPPORT" AR="k1om-mpss-linux-ar" ARFLAGS="ru" archive)
echo "rc=$?"
( cd $R/work-stage3/ext-o1/external/io_int ; \
          make -j 6 CC="mpicc" CFLAGS_LOCAL="-w -O1 -fno-tree-vectorize -c  -DRPC_TYPES=1 " RM="rm -f" RANLIB="k1om-mpss-linux-ranlib" CPP="/lib/cpp -P -nostdinc" \
          FC="time mpif90   -w -ffree-form -ffree-line-length-none -fconvert=big-endian -frecord-marker=4   -I$R/toolchain/openmp/finclude -fopenmp" FGREP="fgrep -iq" \
          TRADFLAG="-traditional-cpp -DUSE_NETCDF4_FEATURES -DWRFIO_NCD_LARGE_FILE_SUPPORT" AR="k1om-mpss-linux-ar" ARFLAGS="ru" ARCHFLAGS="-DEM_CORE=1 -DNMM_CORE=0 -DNMM_MAX_DIM=2600 -DDA_CORE=0 -DWRFPLUS=0 -DIWORDSIZE=4 -DDWORDSIZE=8 -DRWORDSIZE=4 -DLWORDSIZE=4 -DNONSTANDARD_SYSTEM_SUBR  -DWRF_USE_CLM -DUSE_NETCDF4_FEATURES -DWRFIO_NCD_LARGE_FILE_SUPPORT  -DDM_PARALLEL -DNETCDF -DLANDREAD_STUB=1 -DUSE_ALLOCATABLES -Dwrfmodel -DGRIB1 -DINTIO -DKEEP_INT_AROUND -DLIMIT_ARGS -DBUILD_RRTMG_FAST=0 -DBUILD_RRTMK=0 -DBUILD_SBM_FAST=1 -DSHOW_ALL_VARS_USED=0 -DCONFIG_BUF_LEN=65536 -DMAX_DOMAINS_F=21 -DMAX_HISTORY=25 -DNMM_NEST=0" all )
echo "rc=$?"
( cd $R/work-stage3/ext-o1/external/RSL_LITE ; make -j 6 CC="mpicc -w -O1 -fno-tree-vectorize -c  -DRPC_TYPES=1  -DDM_PARALLEL -DLANDREAD_STUB=1 -DMAX_HISTORY=25 -DNMM_CORE=0" \
          FC="time mpif90 -O1 -fno-tree-vectorize -w -ffree-form -ffree-line-length-none -fconvert=big-endian -frecord-marker=4   -I$R/toolchain/openmp/finclude -fopenmp  -fconvert=big-endian -frecord-marker=4" \
          CPP="/lib/cpp -P -nostdinc -I. -DEM_CORE=1 -DNMM_CORE=0 -DNMM_MAX_DIM=2600 -DDA_CORE=0 -DWRFPLUS=0 -DIWORDSIZE=4 -DDWORDSIZE=8 -DRWORDSIZE=4 -DLWORDSIZE=4 -DNONSTANDARD_SYSTEM_SUBR  -DWRF_USE_CLM -DUSE_NETCDF4_FEATURES -DWRFIO_NCD_LARGE_FILE_SUPPORT  -DDM_PARALLEL -DNETCDF -DLANDREAD_STUB=1 -DUSE_ALLOCATABLES -Dwrfmodel -DGRIB1 -DINTIO -DKEEP_INT_AROUND -DLIMIT_ARGS -DBUILD_RRTMG_FAST=0 -DBUILD_RRTMK=0 -DBUILD_SBM_FAST=1 -DSHOW_ALL_VARS_USED=0 -DCONFIG_BUF_LEN=65536 -DMAX_DOMAINS_F=21 -DMAX_HISTORY=25 -DNMM_NEST=0 -D_OPENMP -traditional-cpp -DUSE_NETCDF4_FEATURES -DWRFIO_NCD_LARGE_FILE_SUPPORT" AR="k1om-mpss-linux-ar" ARFLAGS="ru" ;\
          k1om-mpss-linux-ranlib $R/work-stage3/ext-o1/external/RSL_LITE/librsl_lite.a )
echo "rc=$?"
