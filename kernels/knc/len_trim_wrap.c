/* SPDX-License-Identifier: Apache-2.0 */
/* Sirocco: link-time replacement of libgfortran's _gfortran_string_len_trim.
 *
 *   link with:  -Wl,--wrap=_gfortran_string_len_trim  len_trim_wrap.o
 *
 * Every reference to _gfortran_string_len_trim in the linked objects (WRF's LEN_TRIM and TRIM calls) then resolves
 * to __wrap__gfortran_string_len_trim below.  Same contract as GCC 5.1.1 libgfortran
 * (intrinsics/string_intrinsics_inc.c: gfc_charlen_type = GFC_INTEGER_4 = int; the string is `len` bytes at `s`):
 * the result is the index + 1 of the last character that is not a blank (0x20), 0 when all characters are blank
 * or len == 0, and len itself when len < 0 (libgfortran returns i + 1 with i = len - 1).  Only bytes inside
 * [s, s + len) are read; 8-byte words are read only at 8-byte-aligned addresses (the end is first aligned by a byte
 * scan), so no read leaves the string.  Pure integer function: the result is bit-identical to libgfortran's.
 *
 * What changes: libgfortran scans from the end in 8-byte words (movabs 0x2020202020202020 / cmp / sub, 4 instructions
 * per 8 bytes; see the base image at _gfortran_string_len_trim+0xa0); this scans 32 bytes per compare (4 words
 * OR-combined) and then finishes with the same word and byte steps.  No state, no allocation, no libc call; nothing that
 * could become a memcpy/memset call (-fno-builtin).  Thread-safe and async-signal-safe.
 */
#include <stddef.h>
#include <stdint.h>

typedef unsigned long word_t __attribute__((may_alias));
#define BLANKS 0x2020202020202020UL

int __wrap__gfortran_string_len_trim(int len, const char *s)
{
    const unsigned char *p = (const unsigned char *) s;
    long i = len;                                   /* characters still considered: p[0..i) */

    /* byte scan until p + i is 8-byte aligned (or the string is exhausted) */
    while (i > 0 && (((uintptr_t) (p + i)) & 7u) != 0) {
        if (p[i - 1] != ' ')
            return (int) i;
        --i;
    }
    /* 32 bytes per compare: all four words blank <=> the OR of their differences from BLANKS is zero */
    while (i >= 32) {
        const word_t *w = (const word_t *) (p + i - 32);
        if (((w[0] ^ BLANKS) | (w[1] ^ BLANKS) | (w[2] ^ BLANKS) | (w[3] ^ BLANKS)) != 0)
            break;
        i -= 32;
    }
    /* remaining whole words */
    while (i >= 8) {
        if (*(const word_t *) (p + i - 8) != BLANKS)
            break;
        i -= 8;
    }
    /* last bytes */
    while (i > 0 && p[i - 1] == ' ')
        --i;
    return (int) i;
}
