/* SPDX-License-Identifier: Apache-2.0
 * Sirocco IMCI kernel, native KNC (k1om).
 * Kernel 7: strided 32-bit row copy for the RSL_LITE halo pack/unpack loops.
 * ABI (k1om System V, Fortran by reference):
 *   ok = phi_pk_pack  (src, dst, n, nr, ss, ds)   copy nr rows of n 4-byte words, source row
 *   ok = phi_pk_unpack(src, dst, n, nr, ds, ss)   stride ss words, destination stride ds words
 * Return (%eax): nonzero = copied; 0 = declined, and the caller runs the upstream loops
 * (external/RSL_LITE/f_pack.F90).  Integer moves only: bit-exact.
 * Provenance: output of an internal IMCI code generator; the generator is not
 * part of this repository and this .S file is the maintained source.  Assembled with
 * GNU as for k1om (knc/Makefile); no compiler flags apply.
 */
.text
.balign 64
.globl phi_pk_pack_
.type phi_pk_pack_,@function
phi_pk_pack_:
pushq %rbx
pushq %r12
pushq %r13
pushq %r14
pushq %r15
movl (%rdx),%eax
movslq (%rcx),%r15
movslq (%r8),%r10
movslq (%r9),%r11
cmpl $0,%eax
jle .Lphi_pk_pack_done
cmpq $0,%r15
jle .Lphi_pk_pack_done
shlq $2,%r10
shlq $2,%r11
movq %r10,%r9
shlq $2,%r9
movl %eax,%r13d
shrl $4,%r13d
andl $15,%eax
movl %eax,%r14d
movl %eax,%ecx
movl $1,%edx
shll %cl,%edx
subl $1,%edx
kmov %edx,%k2
shll $2,%eax
movl $64,%r12d
subl %eax,%r12d
movl $65535,%edx
kmov %edx,%k1
cmpl $0,%r13d
je .Lphi_pk_pack_short
.Lphi_pk_pack_long_row:
movq %rdi,%rax
movq %rsi,%rdx
movl %r13d,%ebx
testl $63,%eax
je .Lphi_pk_pack_long_gen
testl $63,%edx
je .Lphi_pk_pack_long_gen
.Lphi_pk_pack_long_fast:
vprefetch0 (%rax,%r9,1)
vloadunpackld (%rax),%zmm0{%k1}
vloadunpackhd 64(%rax),%zmm0{%k1}
vpackstoreld %zmm0,(%rdx){%k1}
vpackstorehd %zmm0,64(%rdx){%k1}
addq $64,%rax
addq $64,%rdx
subl $1,%ebx
jne .Lphi_pk_pack_long_fast
jmp .Lphi_pk_pack_long_tail
.Lphi_pk_pack_long_gen:
vprefetch0 (%rax,%r9,1)
vloadunpackld (%rax),%zmm0{%k1}
testl $63,%eax
je .Lphi_pk_pack_gen_ld
vloadunpackhd 64(%rax),%zmm0{%k1}
.Lphi_pk_pack_gen_ld:
vpackstoreld %zmm0,(%rdx){%k1}
testl $63,%edx
je .Lphi_pk_pack_gen_st
vpackstorehd %zmm0,64(%rdx){%k1}
.Lphi_pk_pack_gen_st:
addq $64,%rax
addq $64,%rdx
subl $1,%ebx
jne .Lphi_pk_pack_long_gen
.Lphi_pk_pack_long_tail:
cmpl $0,%r14d
je .Lphi_pk_pack_long_next
vprefetch0 (%rax,%r9,1)
vloadunpackld (%rax),%zmm0{%k2}
movl %eax,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jle .Lphi_pk_pack_tail_ld
vloadunpackhd 64(%rax),%zmm0{%k2}
.Lphi_pk_pack_tail_ld:
vpackstoreld %zmm0,(%rdx){%k2}
movl %edx,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jle .Lphi_pk_pack_tail_st
vpackstorehd %zmm0,64(%rdx){%k2}
.Lphi_pk_pack_tail_st:
.Lphi_pk_pack_long_next:
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_pack_long_row
jmp .Lphi_pk_pack_done
.Lphi_pk_pack_short:
.Lphi_pk_pack_short_row:
vprefetch0 (%rdi,%r9,1)
vloadunpackld (%rdi),%zmm0{%k2}
movl %edi,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jg .Lphi_pk_pack_short_hild
.Lphi_pk_pack_short_backld:
vpackstoreld %zmm0,(%rsi){%k2}
movl %esi,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jg .Lphi_pk_pack_short_hist
.Lphi_pk_pack_short_backst:
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_pack_short_row
jmp .Lphi_pk_pack_done
.Lphi_pk_pack_short_hild:
vloadunpackhd 64(%rdi),%zmm0{%k2}
jmp .Lphi_pk_pack_short_backld
.Lphi_pk_pack_short_hist:
vpackstorehd %zmm0,64(%rsi){%k2}
jmp .Lphi_pk_pack_short_backst
.Lphi_pk_pack_done:
movl $1,%eax
popq %r15
popq %r14
popq %r13
popq %r12
popq %rbx
ret
.size phi_pk_pack_,.-phi_pk_pack_
.balign 64
.globl phi_pk_unpack_
.type phi_pk_unpack_,@function
phi_pk_unpack_:
pushq %rbx
pushq %r12
pushq %r13
pushq %r14
pushq %r15
movl (%rdx),%eax
movslq (%rcx),%r15
movslq (%r8),%r10
movslq (%r9),%r11
cmpl $0,%eax
jle .Lphi_pk_unpack_done
cmpq $0,%r15
jle .Lphi_pk_unpack_done
shlq $2,%r10
shlq $2,%r11
movq %r11,%r9
shlq $2,%r9
movl %eax,%r13d
shrl $4,%r13d
andl $15,%eax
movl %eax,%r14d
movl %eax,%ecx
movl $1,%edx
shll %cl,%edx
subl $1,%edx
kmov %edx,%k2
shll $2,%eax
movl $64,%r12d
subl %eax,%r12d
movl $65535,%edx
kmov %edx,%k1
cmpl $0,%r13d
je .Lphi_pk_unpack_short
.Lphi_pk_unpack_long_row:
movq %rdi,%rax
movq %rsi,%rdx
movl %r13d,%ebx
testl $63,%eax
je .Lphi_pk_unpack_long_gen
testl $63,%edx
je .Lphi_pk_unpack_long_gen
.Lphi_pk_unpack_long_fast:
vprefetche0 (%rdx,%r9,1)
vloadunpackld (%rax),%zmm0{%k1}
vloadunpackhd 64(%rax),%zmm0{%k1}
vpackstoreld %zmm0,(%rdx){%k1}
vpackstorehd %zmm0,64(%rdx){%k1}
addq $64,%rax
addq $64,%rdx
subl $1,%ebx
jne .Lphi_pk_unpack_long_fast
jmp .Lphi_pk_unpack_long_tail
.Lphi_pk_unpack_long_gen:
vprefetche0 (%rdx,%r9,1)
vloadunpackld (%rax),%zmm0{%k1}
testl $63,%eax
je .Lphi_pk_unpack_gen_ld
vloadunpackhd 64(%rax),%zmm0{%k1}
.Lphi_pk_unpack_gen_ld:
vpackstoreld %zmm0,(%rdx){%k1}
testl $63,%edx
je .Lphi_pk_unpack_gen_st
vpackstorehd %zmm0,64(%rdx){%k1}
.Lphi_pk_unpack_gen_st:
addq $64,%rax
addq $64,%rdx
subl $1,%ebx
jne .Lphi_pk_unpack_long_gen
.Lphi_pk_unpack_long_tail:
cmpl $0,%r14d
je .Lphi_pk_unpack_long_next
vprefetche0 (%rdx,%r9,1)
vloadunpackld (%rax),%zmm0{%k2}
movl %eax,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jle .Lphi_pk_unpack_tail_ld
vloadunpackhd 64(%rax),%zmm0{%k2}
.Lphi_pk_unpack_tail_ld:
vpackstoreld %zmm0,(%rdx){%k2}
movl %edx,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jle .Lphi_pk_unpack_tail_st
vpackstorehd %zmm0,64(%rdx){%k2}
.Lphi_pk_unpack_tail_st:
.Lphi_pk_unpack_long_next:
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_unpack_long_row
jmp .Lphi_pk_unpack_done
.Lphi_pk_unpack_short:
.Lphi_pk_unpack_short_row:
vprefetche0 (%rsi,%r9,1)
vloadunpackld (%rdi),%zmm0{%k2}
movl %edi,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jg .Lphi_pk_unpack_short_hild
.Lphi_pk_unpack_short_backld:
vpackstoreld %zmm0,(%rsi){%k2}
movl %esi,%ecx
andl $63,%ecx
cmpl %r12d,%ecx
jg .Lphi_pk_unpack_short_hist
.Lphi_pk_unpack_short_backst:
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_unpack_short_row
jmp .Lphi_pk_unpack_done
.Lphi_pk_unpack_short_hild:
vloadunpackhd 64(%rdi),%zmm0{%k2}
jmp .Lphi_pk_unpack_short_backld
.Lphi_pk_unpack_short_hist:
vpackstorehd %zmm0,64(%rsi){%k2}
jmp .Lphi_pk_unpack_short_backst
.Lphi_pk_unpack_done:
movl $1,%eax
popq %r15
popq %r14
popq %r13
popq %r12
popq %rbx
ret
.size phi_pk_unpack_,.-phi_pk_unpack_
.balign 64
.globl phi_pk_pack_nc_
.type phi_pk_pack_nc_,@function
phi_pk_pack_nc_:
pushq %rbx
pushq %r12
pushq %r13
pushq %r14
pushq %r15
movl (%rdx),%eax
movslq (%rcx),%r15
movslq (%r8),%r10
movslq (%r9),%r11
cmpl $0,%eax
jle .Lphi_pk_pack_nc_done
cmpq $0,%r15
jle .Lphi_pk_pack_nc_done
shlq $2,%r10
shlq $2,%r11
movq %r10,%r9
shlq $2,%r9
movl %eax,%r13d
shrl $4,%r13d
andl $15,%eax
movl %eax,%r14d
movl %eax,%ecx
movl $1,%edx
shll %cl,%edx
subl $1,%edx
kmov %edx,%k2
shll $2,%eax
movl $64,%r12d
subl %eax,%r12d
movl $65535,%edx
kmov %edx,%k1
cmpl $0,%r13d
je .Lphi_pk_pack_nc_short
.Lphi_pk_pack_nc_long_row:
movq %rdi,%rax
movq %rsi,%rdx
movl %r13d,%ebx
.Lphi_pk_pack_nc_long_fast:
vprefetch0 (%rax,%r9,1)
vloadunpackld (%rax),%zmm0{%k1}
vloadunpackhd 64(%rax),%zmm0{%k1}
vpackstoreld %zmm0,(%rdx){%k1}
vpackstorehd %zmm0,64(%rdx){%k1}
addq $64,%rax
addq $64,%rdx
subl $1,%ebx
jne .Lphi_pk_pack_nc_long_fast
jmp .Lphi_pk_pack_nc_long_tail
.Lphi_pk_pack_nc_long_tail:
cmpl $0,%r14d
je .Lphi_pk_pack_nc_long_next
vprefetch0 (%rax,%r9,1)
vloadunpackld (%rax),%zmm0{%k2}
vloadunpackhd 64(%rax),%zmm0{%k2}
vpackstoreld %zmm0,(%rdx){%k2}
vpackstorehd %zmm0,64(%rdx){%k2}
.Lphi_pk_pack_nc_long_next:
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_pack_nc_long_row
jmp .Lphi_pk_pack_nc_done
.Lphi_pk_pack_nc_short:
.Lphi_pk_pack_nc_short_row:
vprefetch0 (%rdi,%r9,1)
vloadunpackld (%rdi),%zmm0{%k2}
vloadunpackhd 64(%rdi),%zmm0{%k2}
vpackstoreld %zmm0,(%rsi){%k2}
vpackstorehd %zmm0,64(%rsi){%k2}
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_pack_nc_short_row
jmp .Lphi_pk_pack_nc_done
.Lphi_pk_pack_nc_done:
movl $1,%eax
popq %r15
popq %r14
popq %r13
popq %r12
popq %rbx
ret
.size phi_pk_pack_nc_,.-phi_pk_pack_nc_
.balign 64
.globl phi_pk_unpack_nc_
.type phi_pk_unpack_nc_,@function
phi_pk_unpack_nc_:
pushq %rbx
pushq %r12
pushq %r13
pushq %r14
pushq %r15
movl (%rdx),%eax
movslq (%rcx),%r15
movslq (%r8),%r10
movslq (%r9),%r11
cmpl $0,%eax
jle .Lphi_pk_unpack_nc_done
cmpq $0,%r15
jle .Lphi_pk_unpack_nc_done
shlq $2,%r10
shlq $2,%r11
movq %r11,%r9
shlq $2,%r9
movl %eax,%r13d
shrl $4,%r13d
andl $15,%eax
movl %eax,%r14d
movl %eax,%ecx
movl $1,%edx
shll %cl,%edx
subl $1,%edx
kmov %edx,%k2
shll $2,%eax
movl $64,%r12d
subl %eax,%r12d
movl $65535,%edx
kmov %edx,%k1
cmpl $0,%r13d
je .Lphi_pk_unpack_nc_short
.Lphi_pk_unpack_nc_long_row:
movq %rdi,%rax
movq %rsi,%rdx
movl %r13d,%ebx
.Lphi_pk_unpack_nc_long_fast:
vprefetche0 (%rdx,%r9,1)
vloadunpackld (%rax),%zmm0{%k1}
vloadunpackhd 64(%rax),%zmm0{%k1}
vpackstoreld %zmm0,(%rdx){%k1}
vpackstorehd %zmm0,64(%rdx){%k1}
addq $64,%rax
addq $64,%rdx
subl $1,%ebx
jne .Lphi_pk_unpack_nc_long_fast
jmp .Lphi_pk_unpack_nc_long_tail
.Lphi_pk_unpack_nc_long_tail:
cmpl $0,%r14d
je .Lphi_pk_unpack_nc_long_next
vprefetche0 (%rdx,%r9,1)
vloadunpackld (%rax),%zmm0{%k2}
vloadunpackhd 64(%rax),%zmm0{%k2}
vpackstoreld %zmm0,(%rdx){%k2}
vpackstorehd %zmm0,64(%rdx){%k2}
.Lphi_pk_unpack_nc_long_next:
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_unpack_nc_long_row
jmp .Lphi_pk_unpack_nc_done
.Lphi_pk_unpack_nc_short:
.Lphi_pk_unpack_nc_short_row:
vprefetche0 (%rsi,%r9,1)
vloadunpackld (%rdi),%zmm0{%k2}
vloadunpackhd 64(%rdi),%zmm0{%k2}
vpackstoreld %zmm0,(%rsi){%k2}
vpackstorehd %zmm0,64(%rsi){%k2}
addq %r10,%rdi
addq %r11,%rsi
subq $1,%r15
jne .Lphi_pk_unpack_nc_short_row
jmp .Lphi_pk_unpack_nc_done
.Lphi_pk_unpack_nc_done:
movl $1,%eax
popq %r15
popq %r14
popq %r13
popq %r12
popq %rbx
ret
.size phi_pk_unpack_nc_,.-phi_pk_unpack_nc_
.balign 64
.section .note.GNU-stack,"",@progbits
