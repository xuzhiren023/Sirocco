/* SPDX-License-Identifier: Apache-2.0 */
/* Kernel 17 link-time memcpy/memmove replacement.  Link with
 *   -Wl,--wrap=memcpy -Wl,--wrap=memmove  memcpy_wrap.o copy.o
 * Every reference to memcpy / memmove in the linked objects (static MPICH, libgomp, libgfortran, WRF) then resolves to the functions
 * below; calls made inside the shared libc itself are not affected (they bind to libc's own symbols).
 *
 * Block copies of at least PHI_COPY_THRESH bytes whose pointers are 4-byte aligned and whose length is a multiple of 4 are done by the
 * IMCI kernel phi_copy_dwords (bit-exact: integer dword moves).  Everything else goes to the real function unchanged.
 * No state, no allocation, no TLS, no libc call except __real_memcpy / __real_memmove, nothing that could become a memcpy call
 * (-fno-builtin, no struct copies, no loops).  Thread-safe and async-signal-safe.
 */
#include <stddef.h>
#include <stdint.h>

#ifndef PHI_COPY_THRESH
#define PHI_COPY_THRESH 1024u
#endif

extern void phi_copy_dwords(void *dst, const void *src, long ndw);
extern void phi_move_dwords_fwd(void *dst, const void *src, long ndw);
extern void *__real_memcpy(void *dst, const void *src, size_t n);
extern void *__real_memmove(void *dst, const void *src, size_t n);

const unsigned long phi_wrap_thresh = PHI_COPY_THRESH;      /* exported for external tests */

void *__wrap_memcpy(void *dst, const void *src, size_t n)
{
    uintptr_t d = (uintptr_t)dst, s = (uintptr_t)src;
    /* (d - s) >= n && (s - d) >= n  <=>  the ranges [d, d+n) and [s, s+n) are disjoint (unsigned wrap-around makes one of the two
       differences huge).  Overlapping memcpy is undefined; it keeps the old behaviour by going to the real function. */
    if (n >= PHI_COPY_THRESH && ((d | s | (uintptr_t)n) & 3u) == 0 && (d - s) >= n && (s - d) >= n) {
        phi_copy_dwords(dst, src, (long)(n >> 2));
        return dst;
    }
    return __real_memcpy(dst, src, n);
}

void *__wrap_memmove(void *dst, const void *src, size_t n)
{
    uintptr_t d = (uintptr_t)dst, s = (uintptr_t)src;
    if (n >= PHI_COPY_THRESH && ((d | s | (uintptr_t)n) & 3u) == 0 && (d - s) >= n) {
        /* here d < s (any overlap: the kernel copies in strictly ascending order, so a forward copy is correct) or d >= s + n (disjoint).
           d == s is excluded by (d - s) >= n and goes to the real function. */
        if ((s - d) >= n)
            phi_copy_dwords(dst, src, (long)(n >> 2));          /* disjoint */
        else
            phi_move_dwords_fwd(dst, src, (long)(n >> 2));      /* d < s overlapping: no non-temporal stores */
        return dst;
    }
    return __real_memmove(dst, src, n);
}
