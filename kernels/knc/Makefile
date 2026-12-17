# SPDX-License-Identifier: Apache-2.0
# Sirocco native KNC (k1om) objects that are linked into the executables next to libwrflib.a.
# Build out of tree:  make -f <WRF>/knc/Makefile -C <objdir> SRC=<WRF>/knc
# Link (done by the final link step, not by ./compile):
#   kernel objects + memcpy_wrap.o + len_trim_wrap.o, with
#   -Wl,--wrap=memcpy -Wl,--wrap=memmove -Wl,--wrap=_gfortran_string_len_trim
# phi_thr_copy.o (threaded copy behind the MPICH typerep hook) is linked into all four executables.
SRC     ?= .
KCC     ?= k1om-mpss-linux-gcc
VPATH    = $(SRC)
KERNELS  = acoustic2.o advect-pf.o copy.o hdiff-pf.o pack.o pd-xflux.o pd-yflux.o sint-pf.o sw.o
WRAPS    = memcpy_wrap.o len_trim_wrap.o

all : $(KERNELS) $(WRAPS) phi_thr_copy.o

$(KERNELS) : %.o : %.S
	$(KCC) -c $< -o $@

$(WRAPS) : %.o : %.c
	$(KCC) -O1 -mknc -c $< -o $@

phi_thr_copy.o : phi_thr_copy.c
	$(KCC) -O1 -mknc -fno-pic -fopenmp -c $< -o $@

# RSL_LITE halo members (patches 0108 and 0111: c_code.c halo B1, rsl_bcast.c, f_pack.F90) at the -O1
# recipe they were qualified with on the card. The final link puts these three objects in
# front of librsl_lite.a, so they replace the -O2 archive members.  Needs a finished
# ./compile (the C files are compiled inside RSL_LITE so __FILE__ is the bare file name, as in
# the WRF build; f_pack.f is the preprocessed f_pack.F90 that the WRF build leaves in RSL_LITE).
#   make -f <WRF>/knc/Makefile -C <objdir> SRC=<WRF>/knc rsl-o1
RSL       ?= $(SRC)/../external/RSL_LITE
RSL_CC    ?= mpicc
RSL_FC    ?= mpif90
RSL_CDEFS ?= -DRPC_TYPES=1 -DDM_PARALLEL -DLANDREAD_STUB=1 -DMAX_HISTORY=25 -DNMM_CORE=0
RSL_OPT   ?= -O1 -fno-tree-vectorize
RSL_FOPTS ?= -w -ffree-form -ffree-line-length-none -fconvert=big-endian -frecord-marker=4 -fopenmp

rsl-o1 : c_code.o rsl_bcast.o f_pack.o

c_code.o : $(RSL)/c_code.c
	cd $(RSL) && $(RSL_CC) -w $(RSL_OPT) -c $(RSL_CDEFS) -fopenmp -c c_code.c -o $(CURDIR)/$@

rsl_bcast.o : $(RSL)/rsl_bcast.c
	cd $(RSL) && $(RSL_CC) -w $(RSL_OPT) -c $(RSL_CDEFS) -c rsl_bcast.c -o $(CURDIR)/$@

f_pack.o : $(RSL)/f_pack.f
	$(RSL_FC) $(RSL_OPT) $(RSL_FOPTS) -o $@ -c $<
