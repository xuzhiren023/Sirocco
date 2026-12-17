/* SPDX-License-Identifier: Apache-2.0 */
/* Sirocco MPICH copy hook: copy of large MPICH shared-memory message chunks, called from MPIR_Typerep_pack / MPIR_Typerep_unpack (contiguous case) in place of
 * MPIR_Memcpy.  Two builds of this one file:
 *   default      (threaded)  copies n bytes with the OpenMP team when n >= PHI_THR_MIN (default 131072, env PHI_COPY_THREAD_MIN, 0 = never); every other copy is
 *                the plain memcpy() call MPICH made before (which the image's --wrap sends to the K17 IMCI copy exactly as before).
 *   -DPHI_HIST   (histogram) never threads; counts per (pack|unpack, log2 size bucket) calls and bytes and, for n >= 4096, the clock_gettime nanoseconds of the copy;
 *                writes copyhist-rank<N>.txt at process exit.  The copy itself is the same memcpy() call: results unchanged.
 * Bit-exactness of the threaded path: the bytes [0, n) are split into disjoint 16-dword-aligned slices, each copied by phi_copy_dwords (integer dword moves, the K17 kernel);
 * source and destination must be 4-byte aligned, n a multiple of 4 and the ranges disjoint, otherwise the plain memcpy runs.  Funneled MPI: only the master thread
 * (outside any parallel region) opens a team, the team threads execute no MPI call; a busy flag prevents a nested team if a wrapped copy runs inside the region setup.
 * Runtime knobs (read once, master only):  PHI_COPY_THREAD_MIN (bytes, default 131072; 0 disables),  PHI_COPY_THREAD_MAX (threads, default 0 = whole team),
 * PHI_COPY_THREAD_SLICE (minimum bytes per thread, default 32768).
 */
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
/* libgomp entry points declared here (no dependence on an omp.h of another tree) */
extern int omp_in_parallel(void);
extern int omp_get_thread_num(void);
extern int omp_get_num_threads(void);
extern int omp_get_max_threads(void);

#ifndef PHI_THR_MIN_DEFAULT
#define PHI_THR_MIN_DEFAULT 131072L
#endif
#ifndef PHI_THR_SLICE_DEFAULT
#define PHI_THR_SLICE_DEFAULT 32768L
#endif

extern void phi_copy_dwords(void *dst, const void *src, long ndw);

#ifdef PHI_HIST
#include <time.h>
#include <unistd.h>
#include <fcntl.h>
#include <stdio.h>
typedef unsigned long long u64;
static u64 h_calls[2][40], h_bytes[2][40], h_ns[2][40];
static int h_rank = -2;
static u64 h_now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return (u64)ts.tv_sec * 1000000000ull + (u64)ts.tv_nsec; }
static int h_bucket(size_t n) { int b = 0; while (n > 1 && b < 39) { n >>= 1; b++; } return b; }
static void h_dump(void) __attribute__((destructor));
static void h_dump(void)
{
    char path[64], buf[160];
    int fd, k, b, len;
    const char *r = getenv("PMI_RANK");
    if (!r) r = getenv("MPI_LOCALRANKID");
    h_rank = r ? atoi(r) : (int)getpid();
    snprintf(path, sizeof path, "copyhist-rank%d.txt", h_rank);
    fd = open(path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) return;
    len = snprintf(buf, sizeof buf, "# phi copy histogram: dir(0 pack,1 unpack) log2bucket(n in [2^b,2^(b+1))) calls bytes ns(0 if n<4096)\n");
    write(fd, buf, len);
    for (k = 0; k < 2; k++)
        for (b = 0; b < 40; b++)
            if (h_calls[k][b]) {
                len = snprintf(buf, sizeof buf, "%d %d %llu %llu %llu\n", k, b, h_calls[k][b], h_bytes[k][b], h_ns[k][b]);
                write(fd, buf, len);
            }
    close(fd);
}
void phi_threaded_copy(void *dst, const void *src, size_t n, int unpack)
{
    /* MPICH is funneled: the copies come from the master thread; guard anyway (a worker thread skips the counters). */
    if (omp_in_parallel() || omp_get_thread_num() != 0) { memcpy(dst, src, n); return; }
    {
        int k = unpack ? 1 : 0, b = h_bucket(n);
        h_calls[k][b]++; h_bytes[k][b] += n;
        if (n >= 4096) {
            u64 t0 = h_now();
            memcpy(dst, src, n);
            h_ns[k][b] += h_now() - t0;
        } else
            memcpy(dst, src, n);
    }
}
#else   /* threaded */
static long thr_min = -1, thr_slice = PHI_THR_SLICE_DEFAULT;
static int thr_max = 0;
static volatile int thr_busy = 0;

static long env_long(const char *name, long dflt)
{
    const char *e = getenv(name);
    long v = 0;
    if (!e || !*e) return dflt;
    for (; *e >= '0' && *e <= '9'; e++) v = v * 10 + (*e - '0');
    return v;
}

struct thr_args { char *dst; const char *src; long ndw; };

static void thr_body(void *p)
{
    struct thr_args *a = (struct thr_args *)p;
    long t = omp_get_thread_num(), m = omp_get_num_threads();      /* slices from the ACTUAL team size, so every dword is covered whatever the team */
    long per = ((a->ndw + m - 1) / m + 15) & ~15L;                  /* 16-dword (64 B) aligned slices */
    long lo = t * per, hi = lo + per;
    if (hi > a->ndw) hi = a->ndw;
    if (lo < hi)
        phi_copy_dwords(a->dst + 4 * lo, a->src + 4 * lo, hi - lo);
}

void phi_threaded_copy(void *dst, const void *src, size_t n, int unpack)
{
    uintptr_t d = (uintptr_t)dst, s = (uintptr_t)src;
    (void)unpack;
    if (thr_min < 0 && !omp_in_parallel()) {
        thr_min = env_long("PHI_COPY_THREAD_MIN", PHI_THR_MIN_DEFAULT);
        thr_max = (int)env_long("PHI_COPY_THREAD_MAX", 0);
        thr_slice = env_long("PHI_COPY_THREAD_SLICE", PHI_THR_SLICE_DEFAULT);
        if (thr_slice < 64) thr_slice = 64;
    }
    if (thr_min > 0 && n >= (size_t)thr_min && ((d | s | (uintptr_t)n) & 3u) == 0 && (d - s) >= n && (s - d) >= n
        && !thr_busy && !omp_in_parallel() && omp_get_thread_num() == 0) {
        long nt = omp_get_max_threads();
        long lim = (long)(n / (size_t)thr_slice);
        if (thr_max > 0 && nt > thr_max) nt = thr_max;
        if (nt > lim) nt = lim;
        if (nt >= 2) {
            struct thr_args a;
            long ndw = (long)(n >> 2);
            a.dst = (char *)dst; a.src = (const char *)src; a.ndw = ndw;
            thr_busy = 1;
#pragma omp parallel num_threads(nt)
            thr_body(&a);
            thr_busy = 0;
            return;
        }
    }
    memcpy(dst, src, n);
}
#endif
