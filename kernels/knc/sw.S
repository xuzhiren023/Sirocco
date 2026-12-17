/* SPDX-License-Identifier: Apache-2.0
 * Sirocco IMCI kernel, native KNC (k1om).
 * Kernel 5: RRTMG shortwave g-point bundle (spcvmc_sw body + reftra_sw + vrtqdr_sw), 16 g-point lanes.
 *   phi_sw_gblock(phi_sw_ptrs(29), phi_sw_shape(6), phi_sw_params(7))
 * ABI (k1om System V, Fortran by reference): %rdi = INTEGER(KIND=8) table of LOC() row
 * base addresses, %rsi = default-INTEGER shape array, %rdx = default-REAL parameter array;
 * returns a default INTEGER in %eax.
 * Return: nonzero = bundle computed; 0 = declined, and the caller runs the upstream loop.
 * Layout: spcvmc_sw in phys/module_ra_rrtmg_sw.F.
 * Provenance: output of an internal IMCI code generator; the generator is not
 * part of this repository and this .S file is the maintained source.  Assembled with
 * GNU as for k1om (knc/Makefile); no compiler flags apply.
 */
.text
.globl phi_sw_gblock_
.type phi_sw_gblock_,@function
phi_sw_gblock_:
pushq %rbp
movq %rsp,%rbp
pushq %rbx
pushq %r12
pushq %r13
pushq %r14
pushq %r15
movq %rdi,%r12
movq %rsi,%r13
movq %rdx,%r14
xorl %eax,%eax
movl (%r13),%ecx
cmpl $1,%ecx
jl .Lphi_sw_gblock_ret
cmpl $64,%ecx
jg .Lphi_sw_gblock_ret
cmpl $1,8(%r13)
jl .Lphi_sw_gblock_ret
andq $-64,%rsp
subq $128000,%rsp
movslq (%r13),%r11
movq 112(%r12),%r8
movl $65535,%eax
kmov %eax,%k7
vbroadcastss 0(%r14),%zmm0
vrcp23ps %zmm0,%zmm1
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm2
vfnmadd231ps %zmm0,%zmm1,%zmm2
vfmadd231ps %zmm2,%zmm1,%zmm1
vmovaps %zmm1,0(%rsp)
vpxord %zmm2,%zmm2,%zmm2
movq $64,%r9
.Lphi_sw_gblock_zacc:
vmovaps %zmm2,68864(%rsp,%r9,1)
vmovaps %zmm2,73088(%rsp,%r9,1)
vmovaps %zmm2,77312(%rsp,%r9,1)
vmovaps %zmm2,81536(%rsp,%r9,1)
vmovaps %zmm2,85760(%rsp,%r9,1)
vmovaps %zmm2,89984(%rsp,%r9,1)
vmovaps %zmm2,94208(%rsp,%r9,1)
vmovaps %zmm2,98432(%rsp,%r9,1)
vmovaps %zmm2,102656(%rsp,%r9,1)
vmovaps %zmm2,106880(%rsp,%r9,1)
vmovaps %zmm2,111104(%rsp,%r9,1)
vmovaps %zmm2,115328(%rsp,%r9,1)
vmovaps %zmm2,119552(%rsp,%r9,1)
vmovaps %zmm2,123776(%rsp,%r9,1)
addq $64,%r9
leaq 1(%r11),%rax
shlq $6,%rax
cmpq %rax,%r9
jle .Lphi_sw_gblock_zacc
movl 4(%r13),%r15d
movl 8(%r13),%eax
addl %r15d,%eax
movl %eax,1216(%rsp)
.Lphi_sw_gblock_blk:
movl %r15d,%eax
shll $4,%eax
movl %eax,1224(%rsp)
vmovaps .Lphi_sw_gblock_iota(%rip),%zmm0
vpaddd 1224(%rsp){1to16},%zmm0,%zmm0
vmovaps %zmm0,320(%rsp)
vpmulld 12(%r13){1to16},%zmm0,%zmm1
vmovaps %zmm1,64(%rsp)
vpmulld 16(%r13){1to16},%zmm0,%zmm1
vmovaps %zmm1,128(%rsp)
movq 104(%r12),%rax
kmov %k7,%k1
.Lphi_sw_gblock_gath_1:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_1
vmovaps %zmm1,256(%rsp)
vpmulld 20(%r13){1to16},%zmm1,%zmm2
vmovaps %zmm2,192(%rsp)
movq 96(%r12),%rax
kmov %k7,%k1
.Lphi_sw_gblock_gath_2:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_2
vmovaps %zmm1,384(%rsp)
leaq 1(%r11),%r9
shlq $6,%r9
movq 80(%r12),%rax
vmovaps 256(%rsp),%zmm0
kmov %k7,%k1
.Lphi_sw_gblock_gath_3:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_3
movq 88(%r12),%rax
vmovaps 256(%rsp),%zmm0
kmov %k7,%k1
.Lphi_sw_gblock_gath_4:
vgatherdps 0(%rax,%zmm0,4),%zmm2{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_4
vmovaps %zmm1,22400(%rsp,%r9,1)
vmovaps %zmm1,51968(%rsp,%r9,1)
vmovaps %zmm2,26624(%rsp,%r9,1)
vmovaps %zmm2,56192(%rsp,%r9,1)
movq %r11,%r9
shlq $6,%r9
xorl %r10d,%r10d
movq %r11,%rbx
.Lphi_sw_gblock_A:
movq 8(%r12),%rax
addq %r10,%rax
vmovaps 64(%rsp),%zmm2
kmov %k7,%k1
.Lphi_sw_gblock_gath_5:
vgatherdps 0(%rax,%zmm2,4),%zmm1{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_5
movq 0(%r12),%rax
addq %r10,%rax
vmovaps 64(%rsp),%zmm2
kmov %k7,%k1
.Lphi_sw_gblock_gath_6:
vgatherdps 0(%rax,%zmm2,4),%zmm0{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_6
movq 56(%r12),%rax
addq %r10,%rax
vmovaps 192(%rsp),%zmm2
kmov %k7,%k1
.Lphi_sw_gblock_gath_7:
vgatherdps 0(%rax,%zmm2,4),%zmm3{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_7
vaddps %zmm0,%zmm1,%zmm2
vaddps %zmm3,%zmm2,%zmm4
movq 64(%r12),%rax
addq %r10,%rax
vmovaps 192(%rsp),%zmm0
kmov %k7,%k1
.Lphi_sw_gblock_gath_8:
vgatherdps 0(%rax,%zmm0,4),%zmm2{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_8
movq 72(%r12),%rax
addq %r10,%rax
vmovaps 192(%rsp),%zmm0
kmov %k7,%k1
.Lphi_sw_gblock_gath_9:
vgatherdps 0(%rax,%zmm0,4),%zmm5{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_9
vmulps %zmm2,%zmm3,%zmm0
vaddps %zmm0,%zmm1,%zmm6
vmulps %zmm2,%zmm5,%zmm1
vmulps %zmm3,%zmm1,%zmm2
vrcp23ps %zmm6,%zmm3
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm1
vfnmadd231ps %zmm6,%zmm3,%zmm1
vfmadd231ps %zmm3,%zmm1,%zmm3
vmulps %zmm2,%zmm3,%zmm5
vmovaps %zmm2,%zmm1
vfnmadd231ps %zmm6,%zmm5,%zmm1
vfmadd231ps %zmm3,%zmm1,%zmm5
vrcp23ps %zmm4,%zmm2
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm1
vfnmadd231ps %zmm4,%zmm2,%zmm1
vfmadd231ps %zmm2,%zmm1,%zmm2
vmulps %zmm6,%zmm2,%zmm3
vmovaps %zmm6,%zmm1
vfnmadd231ps %zmm4,%zmm3,%zmm1
vfmadd231ps %zmm2,%zmm1,%zmm3
movq 16(%r12),%rax
addq %r10,%rax
vmovaps 128(%rsp),%zmm6
kmov %k7,%k1
.Lphi_sw_gblock_gath_10:
vgatherdps 0(%rax,%zmm6,4),%zmm1{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_10
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm1,%zmm6
vmovaps %zmm1,704(%rsp)
vmovaps %zmm6,640(%rsp)
movq 48(%r12),%rax
addq %r10,%rax
vmovaps 128(%rsp),%zmm2
kmov %k7,%k1
.Lphi_sw_gblock_gath_11:
vgatherdps 0(%rax,%zmm2,4),%zmm0{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_11
vaddps %zmm0,%zmm4,%zmm2
vmulps 0(%rsp),%zmm4,%zmm0
vmovaps %zmm4,%zmm7
vfnmadd231ps 0(%r14){1to16},%zmm0,%zmm7
vfmadd231ps 0(%rsp),%zmm7,%zmm0
vmulps 0(%rsp),%zmm2,%zmm7
vmovaps %zmm2,%zmm8
vfnmadd231ps 0(%r14){1to16},%zmm7,%zmm8
vfmadd231ps 0(%rsp),%zmm8,%zmm7
vaddps 16(%r14){1to16},%zmm0,%zmm2
vaddps 16(%r14){1to16},%zmm7,%zmm8
vrcp23ps %zmm2,%zmm9
vrcp23ps %zmm8,%zmm10
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm11
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm12
vfnmadd231ps %zmm2,%zmm9,%zmm11
vfnmadd231ps %zmm8,%zmm10,%zmm12
vfmadd231ps %zmm9,%zmm11,%zmm9
vfmadd231ps %zmm10,%zmm12,%zmm10
vmulps %zmm0,%zmm9,%zmm13
vmulps %zmm7,%zmm10,%zmm14
vmovaps %zmm0,%zmm11
vmovaps %zmm7,%zmm12
vfnmadd231ps %zmm2,%zmm13,%zmm11
vfnmadd231ps %zmm8,%zmm14,%zmm12
vfmadd231ps %zmm9,%zmm11,%zmm13
vfmadd231ps %zmm10,%zmm12,%zmm14
vmulps 12(%r14){1to16},%zmm13,%zmm8
vmulps 12(%r14){1to16},%zmm14,%zmm2
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm8,%zmm14
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm2,%zmm13
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm14,%zmm2
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm13,%zmm8
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm2,%zmm12
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm8,%zmm11
vcmpps $1,%zmm12,%zmm14,%k1
vcmpps $1,%zmm11,%zmm13,%k2
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm2,%zmm13
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm8,%zmm14
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm13,%zmm13{%k1}
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm14,%zmm14{%k2}
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm13,%zmm13
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm14,%zmm14
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm13,%zmm13
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm14,%zmm14
kmov %k7,%k2
.Lphi_sw_gblock_gath_12:
vgatherdps 0(%r8,%zmm13,4),%zmm8{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_12
kmov %k7,%k1
.Lphi_sw_gblock_gath_13:
vgatherdps 0(%r8,%zmm14,4),%zmm2{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_13
vcmpps $2,8(%r14){1to16},%zmm0,%k1
vcmpps $2,8(%r14){1to16},%zmm7,%k2
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm0,%zmm14
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm13
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm0,%zmm11
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm7,%zmm12
vmulps %zmm0,%zmm11,%zmm10
vmulps %zmm7,%zmm12,%zmm9
vaddps %zmm10,%zmm14,%zmm12
vaddps %zmm9,%zmm13,%zmm11
vmovaps %zmm12,%zmm8{%k1}
vmovaps %zmm11,%zmm2{%k2}
vmovaps %zmm8,64640(%rsp,%r9,1)
vmulps %zmm8,%zmm6,%zmm11
vmulps %zmm2,%zmm1,%zmm12
vaddps %zmm12,%zmm11,%zmm7
vmovaps %zmm7,60416(%rsp,%r9,1)
vmulps %zmm5,%zmm5,%zmm7
vmulps %zmm7,%zmm3,%zmm6
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm6,%zmm1
vmulps %zmm4,%zmm1,%zmm2
vsubps %zmm6,%zmm3,%zmm4
vrcp23ps %zmm1,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm12
vfnmadd231ps %zmm1,%zmm8,%zmm12
vfmadd231ps %zmm8,%zmm12,%zmm8
vmulps %zmm4,%zmm8,%zmm11
vmovaps %zmm4,%zmm12
vfnmadd231ps %zmm1,%zmm11,%zmm12
vfmadd231ps %zmm8,%zmm12,%zmm11
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm3
vsubps %zmm7,%zmm5,%zmm6
vrcp23ps %zmm3,%zmm1
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm4
vfnmadd231ps %zmm3,%zmm1,%zmm4
vfmadd231ps %zmm1,%zmm4,%zmm1
vmulps %zmm6,%zmm1,%zmm12
vmovaps %zmm6,%zmm4
vfnmadd231ps %zmm3,%zmm12,%zmm4
vfmadd231ps %zmm1,%zmm4,%zmm12
vmovaps %zmm2,448(%rsp)
vmovaps %zmm11,512(%rsp)
vmovaps %zmm12,576(%rsp)
vmovaps 576(%rsp),%zmm7
vmulps .Lphi_sw_gblock_c_40400000(%rip){1to16},%zmm7,%zmm3
vaddps .Lphi_sw_gblock_c_40a00000(%rip){1to16},%zmm3,%zmm6
vmulps 512(%rsp),%zmm6,%zmm4
vsubrps .Lphi_sw_gblock_c_41000000(%rip){1to16},%zmm4,%zmm6
vmulps .Lphi_sw_gblock_c_3e800000(%rip){1to16},%zmm6,%zmm4
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm6
vmulps 512(%rsp),%zmm6,%zmm1
vmulps .Lphi_sw_gblock_c_40400000(%rip){1to16},%zmm1,%zmm6
vmulps .Lphi_sw_gblock_c_3e800000(%rip){1to16},%zmm6,%zmm1
vmulps 0(%r14){1to16},%zmm3,%zmm6
vsubrps .Lphi_sw_gblock_c_40000000(%rip){1to16},%zmm6,%zmm8
vmulps .Lphi_sw_gblock_c_3e800000(%rip){1to16},%zmm8,%zmm6
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm6,%zmm3
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm8
vrcp23ps %zmm8,%zmm0
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm9
vfnmadd231ps %zmm8,%zmm0,%zmm9
vfmadd231ps %zmm0,%zmm9,%zmm0
vmulps %zmm7,%zmm0,%zmm10
vmovaps %zmm7,%zmm9
vfnmadd231ps %zmm8,%zmm10,%zmm9
vfmadd231ps %zmm0,%zmm9,%zmm10
vmulps %zmm10,%zmm10,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm10
vsubps 512(%rsp),%zmm10,%zmm9
vmulps %zmm8,%zmm9,%zmm10
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm10,%zmm8
vcmpps $4,.Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%k2
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm7
vmovaps %zmm8,%zmm7{%k2}
vmovaps 512(%rsp),%zmm8
vrcp23ps %zmm7,%zmm10
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm9
vfnmadd231ps %zmm7,%zmm10,%zmm9
vfmadd231ps %zmm10,%zmm9,%zmm10
vmulps %zmm8,%zmm10,%zmm0
vmovaps %zmm8,%zmm9
vfnmadd231ps %zmm7,%zmm0,%zmm9
vfmadd231ps %zmm10,%zmm9,%zmm0
vcmpps $6,.Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm8,%k2
vcmpps $4,.Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm7,%k1
kmov %k2,%k3
kand %k1,%k3
vpxord %zmm7,%zmm7,%zmm7
vmovaps %zmm0,%zmm7{%k3}
vbroadcastss 20(%r14),%zmm0
vcmpps $2,%zmm7,%zmm0,%k3
kmov %k3,%k1
kand %k7,%k1
kmov %k7,%k3
kxor %k1,%k3
kortest %k1,%k1
jz .Lphi_sw_gblock_nocons_14
vmulps 0(%r14){1to16},%zmm4,%zmm7
vsubps %zmm6,%zmm7,%zmm0
vmulps 448(%rsp),%zmm4,%zmm7
vmovaps 448(%rsp),%zmm8
vmulps 0(%rsp),%zmm8,%zmm9
vmovaps %zmm8,%zmm10
vfnmadd231ps 0(%r14){1to16},%zmm9,%zmm10
vfmadd231ps 0(%rsp),%zmm10,%zmm9
vgminps .Lphi_sw_gblock_c_43fa0000(%rip){1to16},%zmm9,%zmm8
vaddps 16(%r14){1to16},%zmm8,%zmm9
vrcp23ps %zmm9,%zmm10
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm13
vfnmadd231ps %zmm9,%zmm10,%zmm13
vfmadd231ps %zmm10,%zmm13,%zmm10
vmulps %zmm8,%zmm10,%zmm14
vmovaps %zmm8,%zmm13
vfnmadd231ps %zmm9,%zmm14,%zmm13
vfmadd231ps %zmm10,%zmm13,%zmm14
vmulps 12(%r14){1to16},%zmm14,%zmm9
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm9,%zmm14
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm14,%zmm9
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm9,%zmm13
vcmpps $1,%zmm13,%zmm14,%k2
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm9,%zmm14
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm14,%zmm14{%k2}
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm14,%zmm14
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm14,%zmm14
kmov %k7,%k2
.Lphi_sw_gblock_gath_15:
vgatherdps 0(%r8,%zmm14,4),%zmm9{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_15
vcmpps $2,8(%r14){1to16},%zmm8,%k2
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm8,%zmm14
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm8,%zmm13
vmulps %zmm8,%zmm13,%zmm10
vaddps %zmm10,%zmm14,%zmm13
vmovaps %zmm13,%zmm9{%k2}
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm9,%zmm8
vmulps %zmm8,%zmm0,%zmm13
vsubps %zmm13,%zmm7,%zmm0
vaddps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm13
vrcp23ps %zmm13,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm10
vfnmadd231ps %zmm13,%zmm8,%zmm10
vfmadd231ps %zmm8,%zmm10,%zmm8
vmulps %zmm0,%zmm8,%zmm14
vmovaps %zmm0,%zmm10
vfnmadd231ps %zmm13,%zmm14,%zmm10
vfmadd231ps %zmm8,%zmm10,%zmm14
vmovaps %zmm14,%zmm12{%k1}
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm14,%zmm0
vmovaps %zmm0,%zmm2{%k1}
vrcp23ps %zmm13,%zmm14
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm0
vfnmadd231ps %zmm13,%zmm14,%zmm0
vfmadd231ps %zmm14,%zmm0,%zmm14
vmulps %zmm7,%zmm14,%zmm10
vmovaps %zmm7,%zmm0
vfnmadd231ps %zmm13,%zmm10,%zmm0
vfmadd231ps %zmm14,%zmm0,%zmm10
vmovaps %zmm10,%zmm11{%k1}
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm10,%zmm7
vmovaps %zmm7,%zmm5{%k1}
vcmpps $0,.Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm9,%k2{%k1}
vbroadcastss .Lphi_sw_gblock_c_00000000(%rip),%zmm12{%k2}
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm2{%k2}
vbroadcastss .Lphi_sw_gblock_c_00000000(%rip),%zmm11{%k2}
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm5{%k2}
.Lphi_sw_gblock_nocons_14:
kortest %k3,%k3
jz .Lphi_sw_gblock_nogen_16
vmulps %zmm4,%zmm4,%zmm9
vmulps %zmm1,%zmm1,%zmm10
vsubps %zmm10,%zmm9,%zmm7
vrsqrt23ps %zmm7,%zmm10
vmulps %zmm7,%zmm10,%zmm9
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm10,%zmm10
vmovaps %zmm7,%zmm13
vfnmadd231ps %zmm9,%zmm9,%zmm13
vfmadd231ps %zmm10,%zmm13,%zmm9
vmovaps 448(%rsp),%zmm7
vmulps %zmm7,%zmm9,%zmm13
vgminps .Lphi_sw_gblock_c_43fa0000(%rip){1to16},%zmm13,%zmm10
vmulps 0(%rsp),%zmm7,%zmm13
vmovaps %zmm7,%zmm0
vfnmadd231ps 0(%r14){1to16},%zmm13,%zmm0
vfmadd231ps 0(%rsp),%zmm0,%zmm13
vgminps .Lphi_sw_gblock_c_43fa0000(%rip){1to16},%zmm13,%zmm0
vaddps 16(%r14){1to16},%zmm10,%zmm7
vaddps 16(%r14){1to16},%zmm0,%zmm13
vrcp23ps %zmm7,%zmm14
vrcp23ps %zmm13,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm15
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm16
vfnmadd231ps %zmm7,%zmm14,%zmm15
vfnmadd231ps %zmm13,%zmm8,%zmm16
vfmadd231ps %zmm14,%zmm15,%zmm14
vfmadd231ps %zmm8,%zmm16,%zmm8
vmulps %zmm10,%zmm14,%zmm17
vmulps %zmm0,%zmm8,%zmm18
vmovaps %zmm10,%zmm15
vmovaps %zmm0,%zmm16
vfnmadd231ps %zmm7,%zmm17,%zmm15
vfnmadd231ps %zmm13,%zmm18,%zmm16
vfmadd231ps %zmm14,%zmm15,%zmm17
vfmadd231ps %zmm8,%zmm16,%zmm18
vmulps 12(%r14){1to16},%zmm17,%zmm13
vmulps 12(%r14){1to16},%zmm18,%zmm7
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm13,%zmm18
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm7,%zmm17
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm18,%zmm7
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm17,%zmm13
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm7,%zmm16
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm13,%zmm15
vcmpps $1,%zmm16,%zmm18,%k1
vcmpps $1,%zmm15,%zmm17,%k2
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm7,%zmm17
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm13,%zmm18
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm17,%zmm17{%k1}
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm18,%zmm18{%k2}
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm17,%zmm17
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm18,%zmm18
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm17,%zmm17
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm18,%zmm18
kmov %k7,%k2
.Lphi_sw_gblock_gath_17:
vgatherdps 0(%r8,%zmm17,4),%zmm13{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_17
kmov %k7,%k1
.Lphi_sw_gblock_gath_18:
vgatherdps 0(%r8,%zmm18,4),%zmm7{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_18
vcmpps $2,8(%r14){1to16},%zmm10,%k1
vcmpps $2,8(%r14){1to16},%zmm0,%k2
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm10,%zmm18
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm0,%zmm17
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm10,%zmm15
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm0,%zmm16
vmulps %zmm10,%zmm15,%zmm8
vmulps %zmm0,%zmm16,%zmm14
vaddps %zmm8,%zmm18,%zmm16
vaddps %zmm14,%zmm17,%zmm15
vmovaps %zmm16,%zmm13{%k1}
vmovaps %zmm15,%zmm7{%k2}
vrcp23ps %zmm13,%zmm15
vrcp23ps %zmm7,%zmm16
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm0
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm10
vfnmadd231ps %zmm13,%zmm15,%zmm0
vfnmadd231ps %zmm7,%zmm16,%zmm10
vfmadd231ps %zmm15,%zmm0,%zmm15
vfmadd231ps %zmm16,%zmm10,%zmm16
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm15,%zmm14
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm16,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm0
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm10
vfnmadd231ps %zmm13,%zmm14,%zmm0
vfnmadd231ps %zmm7,%zmm8,%zmm10
vfmadd231ps %zmm15,%zmm0,%zmm14
vfmadd231ps %zmm16,%zmm10,%zmm8
vmulps %zmm3,%zmm4,%zmm10
vmulps %zmm6,%zmm1,%zmm0
vaddps %zmm0,%zmm10,%zmm16
vmulps %zmm6,%zmm4,%zmm0
vmulps %zmm3,%zmm1,%zmm10
vaddps %zmm10,%zmm0,%zmm15
vmulps 0(%r14){1to16},%zmm9,%zmm10
vaddps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm10,%zmm0
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm10,%zmm17
vmulps .Lphi_sw_gblock_c_40000000(%rip){1to16},%zmm9,%zmm18
vmulps %zmm10,%zmm10,%zmm19
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm19,%zmm20
vaddps %zmm4,%zmm9,%zmm10
vmulps %zmm6,%zmm9,%zmm19
vaddps %zmm19,%zmm15,%zmm21
vmulps %zmm21,%zmm17,%zmm22
vsubps %zmm19,%zmm15,%zmm21
vmulps %zmm21,%zmm0,%zmm23
vmulps 0(%r14){1to16},%zmm15,%zmm19
vsubps %zmm19,%zmm6,%zmm21
vmulps %zmm21,%zmm18,%zmm19
vmulps %zmm10,%zmm20,%zmm15
vsubps %zmm4,%zmm9,%zmm21
vmulps %zmm21,%zmm20,%zmm24
vmulps %zmm3,%zmm9,%zmm20
vaddps %zmm20,%zmm16,%zmm21
vmulps %zmm21,%zmm0,%zmm25
vsubps %zmm20,%zmm16,%zmm0
vmulps %zmm0,%zmm17,%zmm21
vmulps 0(%r14){1to16},%zmm16,%zmm17
vaddps %zmm17,%zmm3,%zmm20
vmulps %zmm20,%zmm18,%zmm17
vsubps %zmm9,%zmm4,%zmm16
vrcp23ps %zmm10,%zmm20
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm0
vfnmadd231ps %zmm10,%zmm20,%zmm0
vfmadd231ps %zmm20,%zmm0,%zmm20
vmulps %zmm16,%zmm20,%zmm26
vmovaps %zmm16,%zmm0
vfnmadd231ps %zmm10,%zmm26,%zmm0
vfmadd231ps %zmm20,%zmm0,%zmm26
vmulps %zmm14,%zmm15,%zmm9
vmulps %zmm13,%zmm24,%zmm16
vaddps %zmm16,%zmm9,%zmm0
vmulps %zmm14,%zmm22,%zmm24
vmulps %zmm13,%zmm23,%zmm15
vsubps %zmm15,%zmm24,%zmm16
vmulps %zmm7,%zmm19,%zmm23
vsubps %zmm23,%zmm16,%zmm22
vmulps 512(%rsp),%zmm22,%zmm19
vrcp23ps %zmm0,%zmm22
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm23
vfnmadd231ps %zmm0,%zmm22,%zmm23
vfmadd231ps %zmm22,%zmm23,%zmm22
vmulps %zmm19,%zmm22,%zmm16
vmovaps %zmm19,%zmm23
vfnmadd231ps %zmm0,%zmm16,%zmm23
vfmadd231ps %zmm22,%zmm23,%zmm16
vmulps %zmm14,%zmm25,%zmm19
vmulps %zmm13,%zmm21,%zmm23
vsubps %zmm23,%zmm19,%zmm22
vmulps %zmm8,%zmm17,%zmm21
vsubps %zmm21,%zmm22,%zmm25
vmulps 512(%rsp),%zmm7,%zmm17
vmulps %zmm25,%zmm17,%zmm21
vrcp23ps %zmm0,%zmm17
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm25
vfnmadd231ps %zmm0,%zmm17,%zmm25
vfmadd231ps %zmm17,%zmm25,%zmm17
vmulps %zmm21,%zmm17,%zmm22
vmovaps %zmm21,%zmm25
vfnmadd231ps %zmm0,%zmm22,%zmm25
vfmadd231ps %zmm17,%zmm25,%zmm22
vsubps %zmm22,%zmm7,%zmm21
vpandd .Lphi_sw_gblock_c_7fffffff(%rip){1to16},%zmm0,%zmm22
vcmpps $2,24(%r14){1to16},%zmm22,%k2{%k3}
kmov %k3,%k1
kxor %k2,%k1
vmovaps %zmm16,%zmm12{%k1}
vmovaps %zmm21,%zmm2{%k1}
vbroadcastss 24(%r14),%zmm12{%k2}
vmovaps %zmm7,%zmm2{%k2}
vmulps %zmm13,%zmm13,%zmm21
vmulps %zmm21,%zmm26,%zmm16
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm16,%zmm22
vmulps %zmm10,%zmm22,%zmm16
vrcp23ps %zmm16,%zmm22
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm0
vfnmadd231ps %zmm16,%zmm22,%zmm0
vfmadd231ps %zmm22,%zmm0,%zmm22
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm22,%zmm25
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm0
vfnmadd231ps %zmm16,%zmm25,%zmm0
vfmadd231ps %zmm22,%zmm0,%zmm25
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm21,%zmm10
vmulps %zmm10,%zmm1,%zmm26
vmulps %zmm25,%zmm26,%zmm10
vmovaps %zmm10,%zmm11{%k3}
vmulps %zmm13,%zmm18,%zmm21
vmulps %zmm25,%zmm21,%zmm10
vmovaps %zmm10,%zmm5{%k3}
.Lphi_sw_gblock_nogen_16:
vmovaps %zmm12,30848(%rsp,%r9,1)
vmovaps %zmm11,35072(%rsp,%r9,1)
vmovaps %zmm2,39296(%rsp,%r9,1)
vmovaps %zmm5,43520(%rsp,%r9,1)
movq 24(%r12),%rax
addq %r10,%rax
vmovaps 128(%rsp),%zmm5
kmov %k7,%k3
.Lphi_sw_gblock_gath_19:
vgatherdps 0(%rax,%zmm5,4),%zmm12{%k3}
kortest %k3,%k3
jnz .Lphi_sw_gblock_gath_19
vmovaps 448(%rsp),%zmm5
vaddps %zmm12,%zmm5,%zmm11
vmovaps %zmm11,768(%rsp)
vmovaps %zmm12,832(%rsp)
vmovaps 704(%rsp),%zmm12
vcmpps $6,4(%r14){1to16},%zmm12,%k3
vbroadcastss .Lphi_sw_gblock_c_00000000(%rip),%zmm12
vbroadcastss .Lphi_sw_gblock_c_00000000(%rip),%zmm11
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm5
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm2
kortest %k3,%k3
jz .Lphi_sw_gblock_nocloud_20
vmovaps 448(%rsp),%zmm3
vmovaps 512(%rsp),%zmm6
vmovaps 576(%rsp),%zmm1
vmovaps 832(%rsp),%zmm4
movq 32(%r12),%rax
addq %r10,%rax
vmovaps 128(%rsp),%zmm25
kmov %k7,%k2
.Lphi_sw_gblock_gath_21:
vgatherdps 0(%rax,%zmm25,4),%zmm18{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_21
movq 40(%r12),%rax
addq %r10,%rax
vmovaps 128(%rsp),%zmm25
kmov %k7,%k2
.Lphi_sw_gblock_gath_22:
vgatherdps 0(%rax,%zmm25,4),%zmm8{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_22
vmulps %zmm6,%zmm3,%zmm25
vmulps %zmm18,%zmm4,%zmm6
vaddps %zmm6,%zmm25,%zmm18
vmulps %zmm8,%zmm6,%zmm4
vmulps %zmm1,%zmm25,%zmm8
vaddps %zmm8,%zmm4,%zmm1
vrcp23ps %zmm18,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm4
vfnmadd231ps %zmm18,%zmm8,%zmm4
vfmadd231ps %zmm8,%zmm4,%zmm8
vmulps %zmm1,%zmm8,%zmm25
vmovaps %zmm1,%zmm4
vfnmadd231ps %zmm18,%zmm25,%zmm4
vfmadd231ps %zmm8,%zmm4,%zmm25
vmovaps 768(%rsp),%zmm1
vrcp23ps %zmm1,%zmm4
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm8
vfnmadd231ps %zmm1,%zmm4,%zmm8
vfmadd231ps %zmm4,%zmm8,%zmm4
vmulps %zmm18,%zmm4,%zmm6
vmovaps %zmm18,%zmm8
vfnmadd231ps %zmm1,%zmm6,%zmm8
vfmadd231ps %zmm4,%zmm8,%zmm6
vmovaps %zmm25,896(%rsp)
vmovaps %zmm6,960(%rsp)
vmovaps 896(%rsp),%zmm6
vmulps .Lphi_sw_gblock_c_40400000(%rip){1to16},%zmm6,%zmm25
vaddps .Lphi_sw_gblock_c_40a00000(%rip){1to16},%zmm25,%zmm18
vmulps 960(%rsp),%zmm18,%zmm8
vsubrps .Lphi_sw_gblock_c_41000000(%rip){1to16},%zmm8,%zmm18
vmulps .Lphi_sw_gblock_c_3e800000(%rip){1to16},%zmm18,%zmm8
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm6,%zmm18
vmulps 960(%rsp),%zmm18,%zmm4
vmulps .Lphi_sw_gblock_c_40400000(%rip){1to16},%zmm4,%zmm18
vmulps .Lphi_sw_gblock_c_3e800000(%rip){1to16},%zmm18,%zmm4
vmulps 0(%r14){1to16},%zmm25,%zmm18
vsubrps .Lphi_sw_gblock_c_40000000(%rip){1to16},%zmm18,%zmm1
vmulps .Lphi_sw_gblock_c_3e800000(%rip){1to16},%zmm1,%zmm18
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm18,%zmm25
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm6,%zmm1
vrcp23ps %zmm1,%zmm3
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm14
vfnmadd231ps %zmm1,%zmm3,%zmm14
vfmadd231ps %zmm3,%zmm14,%zmm3
vmulps %zmm6,%zmm3,%zmm7
vmovaps %zmm6,%zmm14
vfnmadd231ps %zmm1,%zmm7,%zmm14
vfmadd231ps %zmm3,%zmm14,%zmm7
vmulps %zmm7,%zmm7,%zmm1
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm7
vsubps 960(%rsp),%zmm7,%zmm14
vmulps %zmm1,%zmm14,%zmm7
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm1
vcmpps $4,.Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm6,%k2
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm6
vmovaps %zmm1,%zmm6{%k2}
vmovaps 960(%rsp),%zmm1
vrcp23ps %zmm6,%zmm7
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm14
vfnmadd231ps %zmm6,%zmm7,%zmm14
vfmadd231ps %zmm7,%zmm14,%zmm7
vmulps %zmm1,%zmm7,%zmm3
vmovaps %zmm1,%zmm14
vfnmadd231ps %zmm6,%zmm3,%zmm14
vfmadd231ps %zmm7,%zmm14,%zmm3
vcmpps $6,.Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm1,%k2
vcmpps $4,.Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm6,%k1
kmov %k2,%k4
kand %k1,%k4
vpxord %zmm6,%zmm6,%zmm6
vmovaps %zmm3,%zmm6{%k4}
vbroadcastss 20(%r14),%zmm3
vcmpps $2,%zmm6,%zmm3,%k4
kmov %k4,%k1
kand %k3,%k1
kmov %k3,%k4
kxor %k1,%k4
kortest %k1,%k1
jz .Lphi_sw_gblock_nocons_23
vmulps 0(%r14){1to16},%zmm8,%zmm6
vsubps %zmm18,%zmm6,%zmm3
vmulps 768(%rsp),%zmm8,%zmm6
vmovaps 768(%rsp),%zmm1
vmulps 0(%rsp),%zmm1,%zmm14
vmovaps %zmm1,%zmm7
vfnmadd231ps 0(%r14){1to16},%zmm14,%zmm7
vfmadd231ps 0(%rsp),%zmm7,%zmm14
vgminps .Lphi_sw_gblock_c_43fa0000(%rip){1to16},%zmm14,%zmm1
vaddps 16(%r14){1to16},%zmm1,%zmm14
vrcp23ps %zmm14,%zmm7
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm13
vfnmadd231ps %zmm14,%zmm7,%zmm13
vfmadd231ps %zmm7,%zmm13,%zmm7
vmulps %zmm1,%zmm7,%zmm10
vmovaps %zmm1,%zmm13
vfnmadd231ps %zmm14,%zmm10,%zmm13
vfmadd231ps %zmm7,%zmm13,%zmm10
vmulps 12(%r14){1to16},%zmm10,%zmm14
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm14,%zmm10
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm10,%zmm14
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm14,%zmm13
vcmpps $1,%zmm13,%zmm10,%k2
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm14,%zmm10
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm10,%zmm10{%k2}
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm10,%zmm10
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm10,%zmm10
kmov %k7,%k2
.Lphi_sw_gblock_gath_24:
vgatherdps 0(%r8,%zmm10,4),%zmm14{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_24
vcmpps $2,8(%r14){1to16},%zmm1,%k2
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm1,%zmm10
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm1,%zmm13
vmulps %zmm1,%zmm13,%zmm7
vaddps %zmm7,%zmm10,%zmm13
vmovaps %zmm13,%zmm14{%k2}
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm14,%zmm1
vmulps %zmm1,%zmm3,%zmm13
vsubps %zmm13,%zmm6,%zmm3
vaddps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm6,%zmm13
vrcp23ps %zmm13,%zmm1
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm7
vfnmadd231ps %zmm13,%zmm1,%zmm7
vfmadd231ps %zmm1,%zmm7,%zmm1
vmulps %zmm3,%zmm1,%zmm10
vmovaps %zmm3,%zmm7
vfnmadd231ps %zmm13,%zmm10,%zmm7
vfmadd231ps %zmm1,%zmm7,%zmm10
vmovaps %zmm10,%zmm12{%k1}
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm10,%zmm3
vmovaps %zmm3,%zmm5{%k1}
vrcp23ps %zmm13,%zmm10
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm3
vfnmadd231ps %zmm13,%zmm10,%zmm3
vfmadd231ps %zmm10,%zmm3,%zmm10
vmulps %zmm6,%zmm10,%zmm7
vmovaps %zmm6,%zmm3
vfnmadd231ps %zmm13,%zmm7,%zmm3
vfmadd231ps %zmm10,%zmm3,%zmm7
vmovaps %zmm7,%zmm11{%k1}
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm6
vmovaps %zmm6,%zmm2{%k1}
vcmpps $0,.Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm14,%k2{%k1}
vbroadcastss .Lphi_sw_gblock_c_00000000(%rip),%zmm12{%k2}
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm5{%k2}
vbroadcastss .Lphi_sw_gblock_c_00000000(%rip),%zmm11{%k2}
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm2{%k2}
.Lphi_sw_gblock_nocons_23:
kortest %k4,%k4
jz .Lphi_sw_gblock_nogen_25
vmulps %zmm8,%zmm8,%zmm14
vmulps %zmm4,%zmm4,%zmm7
vsubps %zmm7,%zmm14,%zmm6
vrsqrt23ps %zmm6,%zmm7
vmulps %zmm6,%zmm7,%zmm14
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm7,%zmm7
vmovaps %zmm6,%zmm13
vfnmadd231ps %zmm14,%zmm14,%zmm13
vfmadd231ps %zmm7,%zmm13,%zmm14
vmovaps 768(%rsp),%zmm6
vmulps %zmm6,%zmm14,%zmm13
vgminps .Lphi_sw_gblock_c_43fa0000(%rip){1to16},%zmm13,%zmm7
vmulps 0(%rsp),%zmm6,%zmm13
vmovaps %zmm6,%zmm3
vfnmadd231ps 0(%r14){1to16},%zmm13,%zmm3
vfmadd231ps 0(%rsp),%zmm3,%zmm13
vgminps .Lphi_sw_gblock_c_43fa0000(%rip){1to16},%zmm13,%zmm3
vaddps 16(%r14){1to16},%zmm7,%zmm6
vaddps 16(%r14){1to16},%zmm3,%zmm13
vrcp23ps %zmm6,%zmm10
vrcp23ps %zmm13,%zmm1
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm21
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm26
vfnmadd231ps %zmm6,%zmm10,%zmm21
vfnmadd231ps %zmm13,%zmm1,%zmm26
vfmadd231ps %zmm10,%zmm21,%zmm10
vfmadd231ps %zmm1,%zmm26,%zmm1
vmulps %zmm7,%zmm10,%zmm16
vmulps %zmm3,%zmm1,%zmm0
vmovaps %zmm7,%zmm21
vmovaps %zmm3,%zmm26
vfnmadd231ps %zmm6,%zmm16,%zmm21
vfnmadd231ps %zmm13,%zmm0,%zmm26
vfmadd231ps %zmm10,%zmm21,%zmm16
vfmadd231ps %zmm1,%zmm26,%zmm0
vmulps 12(%r14){1to16},%zmm16,%zmm13
vmulps 12(%r14){1to16},%zmm0,%zmm6
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm13,%zmm0
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm6,%zmm16
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm0,%zmm6
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm16,%zmm13
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm6,%zmm26
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm13,%zmm21
vcmpps $1,%zmm26,%zmm0,%k1
vcmpps $1,%zmm21,%zmm16,%k2
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm6,%zmm16
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm13,%zmm0
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm16,%zmm16{%k1}
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm0,%zmm0{%k2}
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm16,%zmm16
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm0,%zmm0
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm16,%zmm16
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm0,%zmm0
kmov %k7,%k2
.Lphi_sw_gblock_gath_26:
vgatherdps 0(%r8,%zmm16,4),%zmm13{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_26
kmov %k7,%k1
.Lphi_sw_gblock_gath_27:
vgatherdps 0(%r8,%zmm0,4),%zmm6{%k1}
kortest %k1,%k1
jnz .Lphi_sw_gblock_gath_27
vcmpps $2,8(%r14){1to16},%zmm7,%k1
vcmpps $2,8(%r14){1to16},%zmm3,%k2
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm0
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm3,%zmm16
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm7,%zmm21
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm3,%zmm26
vmulps %zmm7,%zmm21,%zmm1
vmulps %zmm3,%zmm26,%zmm10
vaddps %zmm1,%zmm0,%zmm26
vaddps %zmm10,%zmm16,%zmm21
vmovaps %zmm26,%zmm13{%k1}
vmovaps %zmm21,%zmm6{%k2}
vrcp23ps %zmm13,%zmm21
vrcp23ps %zmm6,%zmm26
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm3
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm7
vfnmadd231ps %zmm13,%zmm21,%zmm3
vfnmadd231ps %zmm6,%zmm26,%zmm7
vfmadd231ps %zmm21,%zmm3,%zmm21
vfmadd231ps %zmm26,%zmm7,%zmm26
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm21,%zmm10
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm26,%zmm1
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm3
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm7
vfnmadd231ps %zmm13,%zmm10,%zmm3
vfnmadd231ps %zmm6,%zmm1,%zmm7
vfmadd231ps %zmm21,%zmm3,%zmm10
vfmadd231ps %zmm26,%zmm7,%zmm1
vmulps %zmm25,%zmm8,%zmm7
vmulps %zmm18,%zmm4,%zmm3
vaddps %zmm3,%zmm7,%zmm26
vmulps %zmm18,%zmm8,%zmm3
vmulps %zmm25,%zmm4,%zmm7
vaddps %zmm7,%zmm3,%zmm21
vmulps 0(%r14){1to16},%zmm14,%zmm7
vaddps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm3
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm7,%zmm16
vmulps .Lphi_sw_gblock_c_40000000(%rip){1to16},%zmm14,%zmm0
vmulps %zmm7,%zmm7,%zmm22
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm22,%zmm17
vaddps %zmm8,%zmm14,%zmm7
vmulps %zmm18,%zmm14,%zmm22
vaddps %zmm22,%zmm21,%zmm23
vmulps %zmm23,%zmm16,%zmm19
vsubps %zmm22,%zmm21,%zmm23
vmulps %zmm23,%zmm3,%zmm15
vmulps 0(%r14){1to16},%zmm21,%zmm22
vsubps %zmm22,%zmm18,%zmm23
vmulps %zmm23,%zmm0,%zmm22
vmulps %zmm7,%zmm17,%zmm21
vsubps %zmm8,%zmm14,%zmm23
vmulps %zmm23,%zmm17,%zmm24
vmulps %zmm25,%zmm14,%zmm17
vaddps %zmm17,%zmm26,%zmm23
vmulps %zmm23,%zmm3,%zmm9
vsubps %zmm17,%zmm26,%zmm3
vmulps %zmm3,%zmm16,%zmm23
vmulps 0(%r14){1to16},%zmm26,%zmm16
vaddps %zmm16,%zmm25,%zmm17
vmulps %zmm17,%zmm0,%zmm16
vsubps %zmm14,%zmm8,%zmm26
vrcp23ps %zmm7,%zmm17
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm3
vfnmadd231ps %zmm7,%zmm17,%zmm3
vfmadd231ps %zmm17,%zmm3,%zmm17
vmulps %zmm26,%zmm17,%zmm20
vmovaps %zmm26,%zmm3
vfnmadd231ps %zmm7,%zmm20,%zmm3
vfmadd231ps %zmm17,%zmm3,%zmm20
vmulps %zmm10,%zmm21,%zmm14
vmulps %zmm13,%zmm24,%zmm26
vaddps %zmm26,%zmm14,%zmm3
vmulps %zmm10,%zmm19,%zmm24
vmulps %zmm13,%zmm15,%zmm21
vsubps %zmm21,%zmm24,%zmm26
vmulps %zmm6,%zmm22,%zmm15
vsubps %zmm15,%zmm26,%zmm19
vmulps 960(%rsp),%zmm19,%zmm22
vrcp23ps %zmm3,%zmm19
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm15
vfnmadd231ps %zmm3,%zmm19,%zmm15
vfmadd231ps %zmm19,%zmm15,%zmm19
vmulps %zmm22,%zmm19,%zmm26
vmovaps %zmm22,%zmm15
vfnmadd231ps %zmm3,%zmm26,%zmm15
vfmadd231ps %zmm19,%zmm15,%zmm26
vmulps %zmm10,%zmm9,%zmm22
vmulps %zmm13,%zmm23,%zmm15
vsubps %zmm15,%zmm22,%zmm19
vmulps %zmm1,%zmm16,%zmm23
vsubps %zmm23,%zmm19,%zmm9
vmulps 960(%rsp),%zmm6,%zmm16
vmulps %zmm9,%zmm16,%zmm23
vrcp23ps %zmm3,%zmm16
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm9
vfnmadd231ps %zmm3,%zmm16,%zmm9
vfmadd231ps %zmm16,%zmm9,%zmm16
vmulps %zmm23,%zmm16,%zmm19
vmovaps %zmm23,%zmm9
vfnmadd231ps %zmm3,%zmm19,%zmm9
vfmadd231ps %zmm16,%zmm9,%zmm19
vsubps %zmm19,%zmm6,%zmm23
vpandd .Lphi_sw_gblock_c_7fffffff(%rip){1to16},%zmm3,%zmm19
vcmpps $2,24(%r14){1to16},%zmm19,%k2{%k4}
kmov %k4,%k1
kxor %k2,%k1
vmovaps %zmm26,%zmm12{%k1}
vmovaps %zmm23,%zmm5{%k1}
vbroadcastss 24(%r14),%zmm12{%k2}
vmovaps %zmm6,%zmm5{%k2}
vmulps %zmm13,%zmm13,%zmm23
vmulps %zmm23,%zmm20,%zmm26
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm26,%zmm19
vmulps %zmm7,%zmm19,%zmm26
vrcp23ps %zmm26,%zmm19
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm3
vfnmadd231ps %zmm26,%zmm19,%zmm3
vfmadd231ps %zmm19,%zmm3,%zmm19
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm19,%zmm9
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm3
vfnmadd231ps %zmm26,%zmm9,%zmm3
vfmadd231ps %zmm19,%zmm3,%zmm9
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm23,%zmm7
vmulps %zmm7,%zmm4,%zmm20
vmulps %zmm9,%zmm20,%zmm7
vmovaps %zmm7,%zmm11{%k4}
vmulps %zmm13,%zmm0,%zmm23
vmulps %zmm9,%zmm23,%zmm7
vmovaps %zmm7,%zmm2{%k4}
.Lphi_sw_gblock_nogen_25:
.Lphi_sw_gblock_nocloud_20:
vmovaps 640(%rsp),%zmm25
vmovaps 704(%rsp),%zmm18
vmulps 30848(%rsp,%r9,1),%zmm25,%zmm4
vmulps %zmm12,%zmm18,%zmm8
vaddps %zmm8,%zmm4,%zmm9
vmovaps %zmm9,1280(%rsp,%r9,1)
vmulps 35072(%rsp,%r9,1),%zmm25,%zmm9
vmulps %zmm11,%zmm18,%zmm8
vaddps %zmm8,%zmm9,%zmm4
vmovaps %zmm4,5504(%rsp,%r9,1)
vmulps 39296(%rsp,%r9,1),%zmm25,%zmm4
vmulps %zmm5,%zmm18,%zmm8
vaddps %zmm8,%zmm4,%zmm9
vmovaps %zmm9,9728(%rsp,%r9,1)
vmulps 43520(%rsp,%r9,1),%zmm25,%zmm9
vmulps %zmm2,%zmm18,%zmm8
vaddps %zmm8,%zmm9,%zmm4
vmovaps %zmm4,13952(%rsp,%r9,1)
vmovaps 448(%rsp),%zmm2
vmovaps 768(%rsp),%zmm12
vmulps 0(%rsp),%zmm2,%zmm11
vmovaps %zmm2,%zmm5
vfnmadd231ps 0(%r14){1to16},%zmm11,%zmm5
vfmadd231ps 0(%rsp),%zmm5,%zmm11
vmulps 0(%rsp),%zmm12,%zmm5
vmovaps %zmm12,%zmm4
vfnmadd231ps 0(%r14){1to16},%zmm5,%zmm4
vfmadd231ps 0(%rsp),%zmm4,%zmm5
vaddps 16(%r14){1to16},%zmm11,%zmm4
vaddps 16(%r14){1to16},%zmm5,%zmm8
vrcp23ps %zmm4,%zmm9
vrcp23ps %zmm8,%zmm0
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm1
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm10
vfnmadd231ps %zmm4,%zmm9,%zmm1
vfnmadd231ps %zmm8,%zmm0,%zmm10
vfmadd231ps %zmm9,%zmm1,%zmm9
vfmadd231ps %zmm0,%zmm10,%zmm0
vmulps %zmm11,%zmm9,%zmm6
vmulps %zmm5,%zmm0,%zmm13
vmovaps %zmm11,%zmm1
vmovaps %zmm5,%zmm10
vfnmadd231ps %zmm4,%zmm6,%zmm1
vfnmadd231ps %zmm8,%zmm13,%zmm10
vfmadd231ps %zmm9,%zmm1,%zmm6
vfmadd231ps %zmm0,%zmm10,%zmm13
vmulps 12(%r14){1to16},%zmm6,%zmm8
vmulps 12(%r14){1to16},%zmm13,%zmm4
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm8,%zmm13
vaddps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm4,%zmm6
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm13,%zmm4
vaddps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm6,%zmm8
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm4,%zmm10
vsubps .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm8,%zmm1
vcmpps $1,%zmm10,%zmm13,%k3
vcmpps $1,%zmm1,%zmm6,%k4
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm4,%zmm6
vpsubd .Lphi_sw_gblock_c_4b000000(%rip){1to16},%zmm8,%zmm13
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm6,%zmm6{%k3}
vpsubd .Lphi_sw_gblock_c_00000001(%rip){1to16},%zmm13,%zmm13{%k4}
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm6,%zmm6
vpmaxsd .Lphi_sw_gblock_c_00000000(%rip){1to16},%zmm13,%zmm13
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm6,%zmm6
vpminsd .Lphi_sw_gblock_c_00002710(%rip){1to16},%zmm13,%zmm13
kmov %k7,%k4
.Lphi_sw_gblock_gath_28:
vgatherdps 0(%r8,%zmm6,4),%zmm8{%k4}
kortest %k4,%k4
jnz .Lphi_sw_gblock_gath_28
kmov %k7,%k3
.Lphi_sw_gblock_gath_29:
vgatherdps 0(%r8,%zmm13,4),%zmm4{%k3}
kortest %k3,%k3
jnz .Lphi_sw_gblock_gath_29
vcmpps $2,8(%r14){1to16},%zmm11,%k3
vcmpps $2,8(%r14){1to16},%zmm5,%k4
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm11,%zmm13
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm5,%zmm6
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm11,%zmm1
vmulps .Lphi_sw_gblock_c_3f000000(%rip){1to16},%zmm5,%zmm10
vmulps %zmm11,%zmm1,%zmm0
vmulps %zmm5,%zmm10,%zmm9
vaddps %zmm0,%zmm13,%zmm10
vaddps %zmm9,%zmm6,%zmm1
vmovaps %zmm10,%zmm8{%k3}
vmovaps %zmm1,%zmm4{%k4}
vmovaps %zmm8,47744(%rsp,%r9,1)
vmulps %zmm8,%zmm25,%zmm12
vmulps %zmm4,%zmm18,%zmm2
vaddps %zmm2,%zmm12,%zmm1
vmovaps %zmm1,18176(%rsp,%r9,1)
vmovaps 35072(%rsp,%r9,1),%zmm1
vmovaps 5504(%rsp,%r9,1),%zmm18
vmovaps 56256(%rsp,%r9,1),%zmm25
vmovaps 26688(%rsp,%r9,1),%zmm4
vmulps %zmm1,%zmm25,%zmm8
vmulps %zmm18,%zmm4,%zmm2
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm8,%zmm12
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm2,%zmm10
vrcp23ps %zmm12,%zmm2
vrcp23ps %zmm10,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm5
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm11
vfnmadd231ps %zmm12,%zmm2,%zmm5
vfnmadd231ps %zmm10,%zmm8,%zmm11
vfmadd231ps %zmm2,%zmm5,%zmm2
vfmadd231ps %zmm8,%zmm11,%zmm8
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm2,%zmm9
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm8,%zmm0
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm5
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm11
vfnmadd231ps %zmm12,%zmm9,%zmm5
vfnmadd231ps %zmm10,%zmm0,%zmm11
vfmadd231ps %zmm2,%zmm5,%zmm9
vfmadd231ps %zmm8,%zmm11,%zmm0
vmovaps 39296(%rsp,%r9,1),%zmm10
vmovaps 9728(%rsp,%r9,1),%zmm12
vmovaps 47744(%rsp,%r9,1),%zmm11
vmovaps 18176(%rsp,%r9,1),%zmm5
vsubps %zmm11,%zmm10,%zmm8
vsubps %zmm5,%zmm12,%zmm2
vmulps %zmm25,%zmm8,%zmm12
vmulps %zmm4,%zmm2,%zmm10
vmulps 52032(%rsp,%r9,1),%zmm11,%zmm2
vmulps 22464(%rsp,%r9,1),%zmm5,%zmm8
vaddps %zmm2,%zmm12,%zmm5
vaddps %zmm8,%zmm10,%zmm11
vmovaps 43520(%rsp,%r9,1),%zmm8
vmovaps 13952(%rsp,%r9,1),%zmm2
vmulps %zmm5,%zmm8,%zmm10
vmulps %zmm11,%zmm2,%zmm12
vmulps %zmm9,%zmm10,%zmm11
vmulps %zmm0,%zmm12,%zmm5
vmovaps 30848(%rsp,%r9,1),%zmm12
vmovaps 1280(%rsp,%r9,1),%zmm10
vaddps %zmm11,%zmm12,%zmm6
vaddps %zmm5,%zmm10,%zmm13
vmovaps %zmm6,51968(%rsp,%r9,1)
vmovaps %zmm13,22400(%rsp,%r9,1)
vmulps %zmm8,%zmm8,%zmm13
vmulps %zmm2,%zmm2,%zmm6
vmulps %zmm25,%zmm13,%zmm5
vmulps %zmm4,%zmm6,%zmm11
vmulps %zmm9,%zmm5,%zmm6
vmulps %zmm0,%zmm11,%zmm13
vaddps %zmm6,%zmm1,%zmm11
vaddps %zmm13,%zmm18,%zmm5
vmovaps %zmm11,56192(%rsp,%r9,1)
vmovaps %zmm5,26624(%rsp,%r9,1)
subq $64,%r9
addq $4,%r10
subq $1,%rbx
jnz .Lphi_sw_gblock_A
vmovaps 256(%rsp),%zmm0
vpcmpd $5,.Lphi_sw_gblock_c_00000009(%rip){1to16},%zmm0,%k5
vpcmpd $2,.Lphi_sw_gblock_c_0000000c(%rip){1to16},%zmm0,%k1
kand %k1,%k5
vpcmpd $0,.Lphi_sw_gblock_c_0000000d(%rip){1to16},%zmm0,%k6
vpcmpd $2,.Lphi_sw_gblock_c_00000008(%rip){1to16},%zmm0,%k1
kor %k1,%k6
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm0
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm1
vpxord %zmm2,%zmm2,%zmm2
vpxord %zmm3,%zmm3,%zmm3
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm4
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm5
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm6
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm7
movq $64,%r9
movl $1,%ebx
.Lphi_sw_gblock_F:
vprefetch0 52032(%rsp,%r9,1)
vprefetch0 22464(%rsp,%r9,1)
vprefetch0 56256(%rsp,%r9,1)
vprefetch0 26688(%rsp,%r9,1)
vprefetch0 47808(%rsp,%r9,1)
vprefetch0 18240(%rsp,%r9,1)
vprefetch0 30912(%rsp,%r9,1)
vprefetch0 1344(%rsp,%r9,1)
vprefetch0 35136(%rsp,%r9,1)
vprefetch0 5568(%rsp,%r9,1)
vprefetch0 39360(%rsp,%r9,1)
vprefetch0 9792(%rsp,%r9,1)
vprefetch0 43584(%rsp,%r9,1)
vprefetch0 14016(%rsp,%r9,1)
vprefetch0 64704(%rsp,%r9,1)
vprefetch0 60480(%rsp,%r9,1)
vprefetch0 68928(%rsp,%r9,1)
vprefetch0 73152(%rsp,%r9,1)
vprefetch0 77376(%rsp,%r9,1)
vprefetch0 81600(%rsp,%r9,1)
vprefetch0 85824(%rsp,%r9,1)
vprefetch0 90048(%rsp,%r9,1)
vprefetch0 94272(%rsp,%r9,1)
vprefetch0 98496(%rsp,%r9,1)
vprefetch0 102720(%rsp,%r9,1)
vprefetch0 106944(%rsp,%r9,1)
vprefetch0 111168(%rsp,%r9,1)
vprefetch0 115392(%rsp,%r9,1)
vprefetch0 119616(%rsp,%r9,1)
vprefetch0 123840(%rsp,%r9,1)
vmulps 56192(%rsp,%r9,1),%zmm2,%zmm8
vmulps 26624(%rsp,%r9,1),%zmm3,%zmm9
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm8,%zmm10
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm9,%zmm11
vrcp23ps %zmm10,%zmm9
vrcp23ps %zmm11,%zmm8
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm12
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm13
vfnmadd231ps %zmm10,%zmm9,%zmm12
vfnmadd231ps %zmm11,%zmm8,%zmm13
vfmadd231ps %zmm9,%zmm12,%zmm9
vfmadd231ps %zmm8,%zmm13,%zmm8
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm9,%zmm14
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm8,%zmm15
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm12
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm13
vfnmadd231ps %zmm10,%zmm14,%zmm12
vfnmadd231ps %zmm11,%zmm15,%zmm13
vfmadd231ps %zmm9,%zmm12,%zmm14
vfmadd231ps %zmm8,%zmm13,%zmm15
vmulps 51968(%rsp,%r9,1),%zmm4,%zmm11
vmulps 22400(%rsp,%r9,1),%zmm5,%zmm10
vsubps %zmm4,%zmm0,%zmm13
vsubps %zmm5,%zmm1,%zmm12
vmulps 56192(%rsp,%r9,1),%zmm13,%zmm8
vmulps 26624(%rsp,%r9,1),%zmm12,%zmm9
vaddps %zmm8,%zmm11,%zmm16
vaddps %zmm9,%zmm10,%zmm17
vmulps %zmm14,%zmm16,%zmm9
vmulps %zmm15,%zmm17,%zmm8
vmulps %zmm2,%zmm11,%zmm17
vmulps %zmm3,%zmm10,%zmm16
vaddps %zmm17,%zmm13,%zmm10
vaddps %zmm16,%zmm12,%zmm11
vmulps %zmm14,%zmm10,%zmm16
vmulps %zmm15,%zmm11,%zmm17
vaddps %zmm16,%zmm4,%zmm15
vaddps %zmm17,%zmm5,%zmm14
vmulps 384(%rsp),%zmm8,%zmm17
vaddps 68864(%rsp,%r9,1),%zmm17,%zmm16
vmovaps %zmm16,68864(%rsp,%r9,1)
vmulps 384(%rsp),%zmm9,%zmm17
vaddps 77312(%rsp,%r9,1),%zmm17,%zmm16
vmovaps %zmm16,77312(%rsp,%r9,1)
vmulps 384(%rsp),%zmm14,%zmm8
vaddps 73088(%rsp,%r9,1),%zmm8,%zmm9
vmovaps %zmm9,73088(%rsp,%r9,1)
vmulps 384(%rsp),%zmm15,%zmm9
vaddps 81536(%rsp,%r9,1),%zmm9,%zmm17
vmovaps %zmm17,81536(%rsp,%r9,1)
vmulps 384(%rsp),%zmm7,%zmm14
vaddps 85760(%rsp,%r9,1),%zmm14,%zmm15
vmovaps %zmm15,85760(%rsp,%r9,1)
vmulps 384(%rsp),%zmm6,%zmm15
vaddps 89984(%rsp,%r9,1),%zmm15,%zmm17
vmovaps %zmm17,89984(%rsp,%r9,1)
vmovaps 94208(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm9,%zmm17{%k5}
vmovaps %zmm17,94208(%rsp,%r9,1)
vmovaps 98432(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm8,%zmm17{%k5}
vmovaps %zmm17,98432(%rsp,%r9,1)
vmovaps 102656(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm15,%zmm17{%k5}
vmovaps %zmm17,102656(%rsp,%r9,1)
vmovaps 106880(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm14,%zmm17{%k5}
vmovaps %zmm17,106880(%rsp,%r9,1)
vmovaps 111104(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm9,%zmm17{%k6}
vmovaps %zmm17,111104(%rsp,%r9,1)
vmovaps 115328(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm8,%zmm17{%k6}
vmovaps %zmm17,115328(%rsp,%r9,1)
vmovaps 119552(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm15,%zmm17{%k6}
vmovaps %zmm17,119552(%rsp,%r9,1)
vmovaps 123776(%rsp,%r9,1),%zmm17
vaddps %zmm17,%zmm14,%zmm17{%k6}
vmovaps %zmm17,123776(%rsp,%r9,1)
cmpq %r11,%rbx
jg .Lphi_sw_gblock_Fdone
vmulps 35072(%rsp,%r9,1),%zmm2,%zmm15
vmulps 5504(%rsp,%r9,1),%zmm3,%zmm14
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm15,%zmm9
vsubrps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm14,%zmm8
vrcp23ps %zmm9,%zmm14
vrcp23ps %zmm8,%zmm15
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm17
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm16
vfnmadd231ps %zmm9,%zmm14,%zmm17
vfnmadd231ps %zmm8,%zmm15,%zmm16
vfmadd231ps %zmm14,%zmm17,%zmm14
vfmadd231ps %zmm15,%zmm16,%zmm15
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm14,%zmm11
vmulps .Lphi_sw_gblock_c_3f800000(%rip){1to16},%zmm15,%zmm10
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm17
vbroadcastss .Lphi_sw_gblock_c_3f800000(%rip),%zmm16
vfnmadd231ps %zmm9,%zmm11,%zmm17
vfnmadd231ps %zmm8,%zmm10,%zmm16
vfmadd231ps %zmm14,%zmm17,%zmm11
vfmadd231ps %zmm15,%zmm16,%zmm10
vmulps 30848(%rsp,%r9,1),%zmm4,%zmm8
vmulps 1280(%rsp,%r9,1),%zmm5,%zmm9
vmulps %zmm2,%zmm8,%zmm16
vmulps %zmm3,%zmm9,%zmm17
vaddps %zmm16,%zmm13,%zmm9
vaddps %zmm17,%zmm12,%zmm8
vmovaps 43520(%rsp,%r9,1),%zmm12
vmovaps 13952(%rsp,%r9,1),%zmm13
vmulps %zmm9,%zmm12,%zmm17
vmulps %zmm8,%zmm13,%zmm16
vmulps %zmm11,%zmm17,%zmm8
vmulps %zmm10,%zmm16,%zmm9
vmulps 39296(%rsp,%r9,1),%zmm4,%zmm16
vmulps 9728(%rsp,%r9,1),%zmm5,%zmm17
vaddps %zmm8,%zmm16,%zmm0
vaddps %zmm9,%zmm17,%zmm1
vmulps %zmm12,%zmm12,%zmm9
vmulps %zmm13,%zmm13,%zmm8
vmulps %zmm2,%zmm9,%zmm13
vmulps %zmm3,%zmm8,%zmm12
vmulps %zmm11,%zmm13,%zmm8
vmulps %zmm10,%zmm12,%zmm9
vmovaps 35072(%rsp,%r9,1),%zmm10
vmovaps 5504(%rsp,%r9,1),%zmm11
vaddps %zmm8,%zmm10,%zmm2
vaddps %zmm9,%zmm11,%zmm3
vmulps 47744(%rsp,%r9,1),%zmm4,%zmm4
vmulps 18176(%rsp,%r9,1),%zmm5,%zmm5
vmulps 64640(%rsp,%r9,1),%zmm6,%zmm6
vmulps 60416(%rsp,%r9,1),%zmm7,%zmm7
addq $64,%r9
addq $1,%rbx
jmp .Lphi_sw_gblock_F
.Lphi_sw_gblock_Fdone:
addl $1,%r15d
cmpl 1216(%rsp),%r15d
jl .Lphi_sw_gblock_blk
movl $1,%ebx
.Lphi_sw_gblock_red:
leal 2(%r11),%eax
subl %ebx,%eax
movl %eax,%edx
movl $16,%ecx
cmpl %ecx,%eax
jle .Lphi_sw_gblock_rc1
movl %ecx,%eax
.Lphi_sw_gblock_rc1:
movl %eax,%esi
shll $2,%esi
movl %esi,1232(%rsp)
movl %eax,%ecx
movl $1,%esi
shll %cl,%esi
subl $1,%esi
kmov %esi,%k1
movl %edx,1240(%rsp)
vbroadcastss 1240(%rsp),%zmm0
vpsubd .Lphi_sw_gblock_iota(%rip),%zmm0,%zmm0
vpslld $4,%zmm0,%zmm0
leaq 68864(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_30:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_30
kmov %k1,%k2
.Lphi_sw_gblock_gath_31:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_31
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_32:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_32
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_33:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_33
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_34:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_34
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_35:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_35
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_36:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_36
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_37:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_37
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_38:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_38
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_39:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_39
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_40:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_40
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_41:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_41
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_42:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_42
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_43:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_43
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_44:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_44
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_45:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_45
vaddps %zmm1,%zmm2,%zmm1
movq 120(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs0
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs0:
leaq 73088(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_46:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_46
kmov %k1,%k2
.Lphi_sw_gblock_gath_47:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_47
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_48:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_48
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_49:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_49
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_50:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_50
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_51:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_51
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_52:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_52
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_53:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_53
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_54:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_54
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_55:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_55
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_56:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_56
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_57:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_57
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_58:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_58
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_59:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_59
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_60:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_60
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_61:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_61
vaddps %zmm1,%zmm2,%zmm1
movq 128(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs1
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs1:
leaq 77312(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_62:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_62
kmov %k1,%k2
.Lphi_sw_gblock_gath_63:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_63
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_64:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_64
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_65:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_65
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_66:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_66
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_67:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_67
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_68:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_68
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_69:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_69
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_70:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_70
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_71:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_71
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_72:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_72
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_73:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_73
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_74:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_74
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_75:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_75
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_76:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_76
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_77:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_77
vaddps %zmm1,%zmm2,%zmm1
movq 136(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs2
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs2:
leaq 81536(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_78:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_78
kmov %k1,%k2
.Lphi_sw_gblock_gath_79:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_79
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_80:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_80
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_81:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_81
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_82:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_82
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_83:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_83
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_84:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_84
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_85:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_85
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_86:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_86
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_87:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_87
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_88:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_88
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_89:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_89
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_90:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_90
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_91:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_91
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_92:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_92
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_93:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_93
vaddps %zmm1,%zmm2,%zmm1
movq 144(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs3
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs3:
leaq 85760(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_94:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_94
kmov %k1,%k2
.Lphi_sw_gblock_gath_95:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_95
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_96:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_96
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_97:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_97
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_98:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_98
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_99:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_99
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_100:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_100
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_101:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_101
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_102:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_102
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_103:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_103
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_104:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_104
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_105:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_105
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_106:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_106
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_107:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_107
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_108:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_108
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_109:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_109
vaddps %zmm1,%zmm2,%zmm1
movq 152(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs4
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs4:
leaq 89984(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_110:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_110
kmov %k1,%k2
.Lphi_sw_gblock_gath_111:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_111
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_112:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_112
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_113:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_113
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_114:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_114
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_115:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_115
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_116:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_116
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_117:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_117
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_118:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_118
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_119:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_119
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_120:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_120
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_121:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_121
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_122:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_122
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_123:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_123
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_124:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_124
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_125:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_125
vaddps %zmm1,%zmm2,%zmm1
movq 160(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs5
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs5:
leaq 94208(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_126:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_126
kmov %k1,%k2
.Lphi_sw_gblock_gath_127:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_127
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_128:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_128
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_129:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_129
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_130:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_130
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_131:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_131
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_132:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_132
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_133:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_133
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_134:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_134
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_135:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_135
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_136:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_136
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_137:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_137
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_138:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_138
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_139:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_139
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_140:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_140
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_141:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_141
vaddps %zmm1,%zmm2,%zmm1
movq 168(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs6
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs6:
leaq 98432(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_142:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_142
kmov %k1,%k2
.Lphi_sw_gblock_gath_143:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_143
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_144:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_144
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_145:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_145
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_146:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_146
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_147:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_147
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_148:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_148
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_149:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_149
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_150:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_150
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_151:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_151
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_152:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_152
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_153:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_153
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_154:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_154
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_155:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_155
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_156:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_156
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_157:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_157
vaddps %zmm1,%zmm2,%zmm1
movq 176(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs7
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs7:
leaq 102656(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_158:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_158
kmov %k1,%k2
.Lphi_sw_gblock_gath_159:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_159
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_160:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_160
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_161:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_161
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_162:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_162
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_163:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_163
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_164:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_164
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_165:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_165
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_166:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_166
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_167:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_167
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_168:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_168
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_169:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_169
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_170:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_170
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_171:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_171
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_172:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_172
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_173:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_173
vaddps %zmm1,%zmm2,%zmm1
movq 184(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs8
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs8:
leaq 106880(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_174:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_174
kmov %k1,%k2
.Lphi_sw_gblock_gath_175:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_175
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_176:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_176
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_177:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_177
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_178:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_178
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_179:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_179
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_180:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_180
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_181:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_181
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_182:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_182
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_183:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_183
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_184:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_184
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_185:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_185
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_186:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_186
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_187:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_187
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_188:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_188
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_189:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_189
vaddps %zmm1,%zmm2,%zmm1
movq 192(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs9
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs9:
leaq 111104(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_190:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_190
kmov %k1,%k2
.Lphi_sw_gblock_gath_191:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_191
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_192:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_192
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_193:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_193
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_194:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_194
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_195:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_195
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_196:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_196
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_197:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_197
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_198:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_198
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_199:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_199
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_200:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_200
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_201:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_201
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_202:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_202
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_203:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_203
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_204:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_204
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_205:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_205
vaddps %zmm1,%zmm2,%zmm1
movq 200(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs10
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs10:
leaq 115328(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_206:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_206
kmov %k1,%k2
.Lphi_sw_gblock_gath_207:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_207
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_208:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_208
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_209:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_209
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_210:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_210
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_211:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_211
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_212:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_212
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_213:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_213
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_214:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_214
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_215:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_215
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_216:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_216
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_217:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_217
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_218:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_218
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_219:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_219
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_220:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_220
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_221:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_221
vaddps %zmm1,%zmm2,%zmm1
movq 208(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs11
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs11:
leaq 119552(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_222:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_222
kmov %k1,%k2
.Lphi_sw_gblock_gath_223:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_223
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_224:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_224
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_225:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_225
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_226:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_226
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_227:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_227
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_228:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_228
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_229:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_229
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_230:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_230
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_231:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_231
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_232:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_232
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_233:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_233
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_234:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_234
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_235:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_235
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_236:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_236
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_237:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_237
vaddps %zmm1,%zmm2,%zmm1
movq 216(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs12
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs12:
leaq 123776(%rsp),%rax
kmov %k1,%k2
.Lphi_sw_gblock_gath_238:
vgatherdps 0(%rax,%zmm0,4),%zmm1{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_238
kmov %k1,%k2
.Lphi_sw_gblock_gath_239:
vgatherdps 4(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_239
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_240:
vgatherdps 8(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_240
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_241:
vgatherdps 12(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_241
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_242:
vgatherdps 16(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_242
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_243:
vgatherdps 20(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_243
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_244:
vgatherdps 24(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_244
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_245:
vgatherdps 28(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_245
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_246:
vgatherdps 32(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_246
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_247:
vgatherdps 36(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_247
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_248:
vgatherdps 40(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_248
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_249:
vgatherdps 44(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_249
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_250:
vgatherdps 48(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_250
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_251:
vgatherdps 52(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_251
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_252:
vgatherdps 56(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_252
vaddps %zmm1,%zmm2,%zmm1
kmov %k1,%k2
.Lphi_sw_gblock_gath_253:
vgatherdps 60(%rax,%zmm0,4),%zmm2{%k2}
kortest %k2,%k2
jnz .Lphi_sw_gblock_gath_253
vaddps %zmm1,%zmm2,%zmm1
movq 224(%r12),%rdi
leaq -4(%rdi,%rbx,4),%rdi
vpackstorelps %zmm1,(%rdi){%k1}
movl %edi,%ecx
andl $63,%ecx
addl 1232(%rsp),%ecx
cmpl $64,%ecx
jle .Lphi_sw_gblock_rs13
vpackstorehps %zmm1,64(%rdi){%k1}
.Lphi_sw_gblock_rs13:
addl $16,%ebx
leaq 1(%r11),%rax
cmpq %rax,%rbx
jle .Lphi_sw_gblock_red
movl $1,%eax
.Lphi_sw_gblock_ret:
leaq -40(%rbp),%rsp
popq %r15
popq %r14
popq %r13
popq %r12
popq %rbx
popq %rbp
ret
.size phi_sw_gblock_,.-phi_sw_gblock_
.balign 64
.Lphi_sw_gblock_c_3f800000: .long 0x3f800000
.Lphi_sw_gblock_c_3f000000: .long 0x3f000000
.Lphi_sw_gblock_c_4b000000: .long 0x4b000000
.Lphi_sw_gblock_c_00000001: .long 0x00000001
.Lphi_sw_gblock_c_00000000: .long 0x00000000
.Lphi_sw_gblock_c_00002710: .long 0x00002710
.Lphi_sw_gblock_c_40400000: .long 0x40400000
.Lphi_sw_gblock_c_40a00000: .long 0x40a00000
.Lphi_sw_gblock_c_41000000: .long 0x41000000
.Lphi_sw_gblock_c_3e800000: .long 0x3e800000
.Lphi_sw_gblock_c_40000000: .long 0x40000000
.Lphi_sw_gblock_c_43fa0000: .long 0x43fa0000
.Lphi_sw_gblock_c_7fffffff: .long 0x7fffffff
.Lphi_sw_gblock_c_00000009: .long 0x00000009
.Lphi_sw_gblock_c_0000000c: .long 0x0000000c
.Lphi_sw_gblock_c_0000000d: .long 0x0000000d
.Lphi_sw_gblock_c_00000008: .long 0x00000008
.balign 64
.Lphi_sw_gblock_iota: .long 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
.section .note.GNU-stack,"",@progbits
