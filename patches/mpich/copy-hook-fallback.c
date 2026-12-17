/* SPDX-License-Identifier: Apache-2.0
 *
 * Sirocco MPICH glue: default for the copy hook of patch 0102.
 *
 * Patch 0102 makes MPIR_Typerep_pack/unpack call phi_threaded_copy().  This file
 * is added to libmpi.a as its own member (scripts/add_mpich_copy_hook_fallback.sh)
 * and defines the hook as a WEAK symbol that performs the same memcpy() the
 * unpatched contiguous path performed.  Any MPI program therefore links against
 * libmpi.a unchanged.  A program that wants the threaded copy (Sirocco wrf.exe)
 * puts its own phi_threaded_copy object (knc/phi_thr_copy.c) on the link line in
 * front of libmpi.a; the reference is then already resolved, this member is not
 * extracted, and even if it were, the strong definition would win.
 */
#include <stddef.h>
#include <string.h>

__attribute__((weak))
void phi_threaded_copy(void *dst, const void *src, size_t n, int unpack)
{
    (void) unpack;
    memcpy(dst, src, n);
}
