/* SPDX-License-Identifier: Apache-2.0
 * Sirocco IMCI kernel, native KNC (k1om).
 * Kernel 17: large-copy kernel behind the memcpy/memmove link-time wrappers (memcpy_wrap.c)
 * and the MPICH copy hook (phi_thr_copy.c).  C ABI (k1om System V):
 *   void phi_copy_dwords    (void *dst, const void *src, long ndw)   disjoint ranges
 *   void phi_move_dwords_fwd(void *dst, const void *src, long ndw)   forward copy, dst below src
 * ndw = number of 4-byte words; dst and src 4-byte aligned.  Integer moves only: bit-exact.
 * Provenance: output of an internal IMCI code generator; the generator is not
 * part of this repository and this .S file is the maintained source.  Assembled with
 * GNU as for k1om (knc/Makefile); no compiler flags apply.
 */
.text
.balign 64
.globl phi_copy_dwords
.type phi_copy_dwords,@function
.globl phi_move_dwords_fwd
.type phi_move_dwords_fwd,@function
phi_move_dwords_fwd:
xorl %r8d,%r8d
jmp .Lphi_copy_dwords_body
phi_copy_dwords:
movl $1,%r8d
.Lphi_copy_dwords_body:
cmpq $0,%rdx
jle .Lphi_copy_dwords_done
movl %edi,%ecx
andl $63,%ecx
cmpl $0,%ecx
je .Lphi_copy_dwords_head_done
movl $64,%eax
subl %ecx,%eax
shrl $2,%eax
cmpq %rax,%rdx
jge .Lphi_copy_dwords_head_cnt
movq %rdx,%rax
.Lphi_copy_dwords_head_cnt:
movl %eax,%ecx
movl $1,%r9d
shll %cl,%r9d
subl $1,%r9d
kmov %r9d,%k2
movl %esi,%r10d
andl $63,%r10d
leaq (%r10,%rax,4),%r11
vloadunpackld (%rsi),%zmm0{%k2}
cmpq $64,%r11
jle .Lphi_copy_dwords_head_nohi
vloadunpackhd 64(%rsi),%zmm0{%k2}
.Lphi_copy_dwords_head_nohi:
vpackstoreld %zmm0,(%rdi){%k2}
leaq (%rsi,%rax,4),%rsi
leaq (%rdi,%rax,4),%rdi
subq %rax,%rdx
je .Lphi_copy_dwords_done
.Lphi_copy_dwords_head_done:
movl $65535,%ecx
kmov %ecx,%k1
movq %rdx,%r9
andq $-64,%r9
je .Lphi_copy_dwords_one
shlq $2,%r9
movq %r9,%r10
shrq $2,%r10
subq %r10,%rdx
leaq (%rsi,%r9,1),%rsi
leaq (%rdi,%r9,1),%rdi
xorl %eax,%eax
subq %r9,%rax
testl $63,%esi
jne .Lphi_copy_dwords_big_u
cmpl $0,%r8d
je .Lphi_copy_dwords_big_a_c
cmpq $262144,%r9
jl .Lphi_copy_dwords_big_a_c
.Lphi_copy_dwords_big_a_nt:
vprefetch0 512(%rsi,%rax,1)
vprefetch1 2048(%rsi,%rax,1)
vprefetch0 576(%rsi,%rax,1)
vprefetch1 2112(%rsi,%rax,1)
vprefetch0 640(%rsi,%rax,1)
vprefetch1 2176(%rsi,%rax,1)
vprefetch0 704(%rsi,%rax,1)
vprefetch1 2240(%rsi,%rax,1)
vmovaps 0(%rsi,%rax,1),%zmm0
vmovaps 64(%rsi,%rax,1),%zmm1
vmovaps 128(%rsi,%rax,1),%zmm2
vmovaps 192(%rsi,%rax,1),%zmm3
vmovnrngoaps %zmm0,0(%rdi,%rax,1)
vmovnrngoaps %zmm1,64(%rdi,%rax,1)
vmovnrngoaps %zmm2,128(%rdi,%rax,1)
vmovnrngoaps %zmm3,192(%rdi,%rax,1)
addq $256,%rax
jne .Lphi_copy_dwords_big_a_nt
lock addl $0,(%rsp)
jmp .Lphi_copy_dwords_one
.Lphi_copy_dwords_big_a_c:
.Lphi_copy_dwords_big_a_cl:
vprefetch0 512(%rsi,%rax,1)
vprefetch1 2048(%rsi,%rax,1)
vprefetch0 576(%rsi,%rax,1)
vprefetch1 2112(%rsi,%rax,1)
vprefetch0 640(%rsi,%rax,1)
vprefetch1 2176(%rsi,%rax,1)
vprefetch0 704(%rsi,%rax,1)
vprefetch1 2240(%rsi,%rax,1)
vmovaps 0(%rsi,%rax,1),%zmm0
vmovaps 64(%rsi,%rax,1),%zmm1
vmovaps 128(%rsi,%rax,1),%zmm2
vmovaps 192(%rsi,%rax,1),%zmm3
vmovaps %zmm0,0(%rdi,%rax,1)
vmovaps %zmm1,64(%rdi,%rax,1)
vmovaps %zmm2,128(%rdi,%rax,1)
vmovaps %zmm3,192(%rdi,%rax,1)
addq $256,%rax
jne .Lphi_copy_dwords_big_a_cl
jmp .Lphi_copy_dwords_one
.Lphi_copy_dwords_big_u:
cmpl $0,%r8d
je .Lphi_copy_dwords_big_u_c
cmpq $262144,%r9
jl .Lphi_copy_dwords_big_u_c
.Lphi_copy_dwords_big_u_nt:
vprefetch0 512(%rsi,%rax,1)
vprefetch1 2048(%rsi,%rax,1)
vprefetch0 576(%rsi,%rax,1)
vprefetch1 2112(%rsi,%rax,1)
vprefetch0 640(%rsi,%rax,1)
vprefetch1 2176(%rsi,%rax,1)
vprefetch0 704(%rsi,%rax,1)
vprefetch1 2240(%rsi,%rax,1)
vloadunpackld 0(%rsi,%rax,1),%zmm0{%k1}
vloadunpackld 64(%rsi,%rax,1),%zmm1{%k1}
vloadunpackld 128(%rsi,%rax,1),%zmm2{%k1}
vloadunpackld 192(%rsi,%rax,1),%zmm3{%k1}
vloadunpackhd 64(%rsi,%rax,1),%zmm0{%k1}
vloadunpackhd 128(%rsi,%rax,1),%zmm1{%k1}
vloadunpackhd 192(%rsi,%rax,1),%zmm2{%k1}
vloadunpackhd 256(%rsi,%rax,1),%zmm3{%k1}
vmovnrngoaps %zmm0,0(%rdi,%rax,1)
vmovnrngoaps %zmm1,64(%rdi,%rax,1)
vmovnrngoaps %zmm2,128(%rdi,%rax,1)
vmovnrngoaps %zmm3,192(%rdi,%rax,1)
addq $256,%rax
jne .Lphi_copy_dwords_big_u_nt
lock addl $0,(%rsp)
jmp .Lphi_copy_dwords_one
.Lphi_copy_dwords_big_u_c:
.Lphi_copy_dwords_big_u_cl:
vprefetch0 512(%rsi,%rax,1)
vprefetch1 2048(%rsi,%rax,1)
vprefetch0 576(%rsi,%rax,1)
vprefetch1 2112(%rsi,%rax,1)
vprefetch0 640(%rsi,%rax,1)
vprefetch1 2176(%rsi,%rax,1)
vprefetch0 704(%rsi,%rax,1)
vprefetch1 2240(%rsi,%rax,1)
vloadunpackld 0(%rsi,%rax,1),%zmm0{%k1}
vloadunpackld 64(%rsi,%rax,1),%zmm1{%k1}
vloadunpackld 128(%rsi,%rax,1),%zmm2{%k1}
vloadunpackld 192(%rsi,%rax,1),%zmm3{%k1}
vloadunpackhd 64(%rsi,%rax,1),%zmm0{%k1}
vloadunpackhd 128(%rsi,%rax,1),%zmm1{%k1}
vloadunpackhd 192(%rsi,%rax,1),%zmm2{%k1}
vloadunpackhd 256(%rsi,%rax,1),%zmm3{%k1}
vmovaps %zmm0,0(%rdi,%rax,1)
vmovaps %zmm1,64(%rdi,%rax,1)
vmovaps %zmm2,128(%rdi,%rax,1)
vmovaps %zmm3,192(%rdi,%rax,1)
addq $256,%rax
jne .Lphi_copy_dwords_big_u_cl
jmp .Lphi_copy_dwords_one
.Lphi_copy_dwords_one:
movq %rdx,%r9
shrq $4,%r9
cmpq $0,%r9
je .Lphi_copy_dwords_tail
testl $63,%esi
jne .Lphi_copy_dwords_one_u
.Lphi_copy_dwords_one_a:
vmovaps (%rsi),%zmm0
vmovaps %zmm0,(%rdi)
addq $64,%rsi
addq $64,%rdi
subq $1,%r9
jne .Lphi_copy_dwords_one_a
jmp .Lphi_copy_dwords_tail
.Lphi_copy_dwords_one_u:
vloadunpackld (%rsi),%zmm0{%k1}
vloadunpackhd 64(%rsi),%zmm0{%k1}
vmovaps %zmm0,(%rdi)
addq $64,%rsi
addq $64,%rdi
subq $1,%r9
jne .Lphi_copy_dwords_one_u
.Lphi_copy_dwords_tail:
andl $15,%edx
cmpl $0,%edx
je .Lphi_copy_dwords_done
movl %edx,%ecx
movl $1,%r9d
shll %cl,%r9d
subl $1,%r9d
kmov %r9d,%k2
movl %esi,%r10d
andl $63,%r10d
leaq (%r10,%rdx,4),%r11
vloadunpackld (%rsi),%zmm0{%k2}
cmpq $64,%r11
jle .Lphi_copy_dwords_tail_nohi
vloadunpackhd 64(%rsi),%zmm0{%k2}
.Lphi_copy_dwords_tail_nohi:
vpackstoreld %zmm0,(%rdi){%k2}
.Lphi_copy_dwords_done:
ret
.size phi_copy_dwords,.-phi_copy_dwords
.section .note.GNU-stack,"",@progbits
