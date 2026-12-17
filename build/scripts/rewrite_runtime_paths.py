# SPDX-License-Identifier: Apache-2.0
"""Overwrite build-path __FILE__ strings in private copies of static archives, in place and
with the same byte length (host only).

    rewrite_runtime_paths.py <orig.a> <copy.a> <strings.json> <neutral-prefix> <out.json>

For every listed string S (absolute path ending in .../libgfortran/... or .../libgomp/...), each
NUL-bounded occurrence in <orig.a> is replaced by <neutral-prefix> + '/' * k + tail, where tail
starts at the runtime directory name (libgfortran/ or libgomp/) and k pads to len(S). Nothing else
is written. The proof compares the two files byte by byte: every differing byte must lie inside
one of the rewritten ranges, the lengths must be equal, and each occurrence is attributed to its
archive member and ELF section.
"""
import hashlib, json, struct, sys

orig, copy, strings_f, prefix, outp = sys.argv[1:6]
prefix = prefix.rstrip('/').encode()
src = open(orig, 'rb').read()
strings = [s.encode() for s in json.load(open(strings_f))]


def members(data):
    pos, out, lnames = 8, [], b''
    while pos + 60 <= len(data):
        h = data[pos:pos + 60]
        name = h[:16].decode('latin1').rstrip()
        size = int(h[48:58].decode().strip())
        body = pos + 60
        if name == '//':
            lnames = data[body:body + size]
        elif name.startswith('/') and name[1:].isdigit():
            o = int(name[1:]); name = lnames[o:lnames.index(b'/\n', o)].decode()
        out.append((name.rstrip('/'), body, size))
        pos = body + size + (size & 1)
    return out


def section_of(off):
    for name, body, size in MEM:
        if body <= off < body + size:
            e = src[body:body + size]
            if e[:4] != b'\x7fELF':
                return name, None
            shoff, = struct.unpack_from('<Q', e, 0x28)
            shentsize, shnum, shstrndx = struct.unpack_from('<HHH', e, 0x3a)
            secs = [struct.unpack_from('<IIQQQQ', e, shoff + i * shentsize) for i in range(shnum)]
            stro = secs[shstrndx][4]
            rel = off - body
            for nm, typ, fl, ad, so, sz in secs:
                if so <= rel < so + sz and typ != 8:
                    return name, e[stro + nm:e.index(b'\0', stro + nm)].decode()
            return name, '?'
    return None, None


MEM = members(src)
dst = bytearray(src)
recs, ranges = [], []
for s in strings:
    for marker in (b'/libgfortran/', b'/libgomp/'):
        i = s.find(marker)
        if i >= 0:
            break
    else:
        raise SystemExit('no runtime directory in ' + s.decode())
    tail = s[i + 1:]
    k = len(s) - len(prefix) - len(tail)
    if k < 1:
        raise SystemExit('neutral prefix too long for ' + s.decode())
    new = prefix + b'/' * k + tail
    assert len(new) == len(s)
    start, occ = 0, []
    while True:
        j = src.find(b'\0' + s + b'\0', start)
        if j < 0:
            break
        a = j + 1
        dst[a:a + len(s)] = new
        ranges.append((a, a + len(s)))
        m, sec = section_of(a)
        occ.append({'offset': a, 'member': m, 'section': sec})
        start = a + len(s)
    recs.append({'length': len(s), 'new': new.decode(), 'occurrences': occ})
open(copy, 'wb').write(dst)
diff = [i for i in range(len(src)) if src[i] != dst[i]]
outside = [i for i in diff if not any(a <= i < b for a, b in ranges)]
res = {'original': {'bytes': len(src), 'sha256': hashlib.sha256(src).hexdigest()},
       'copy': {'path': copy, 'bytes': len(dst), 'sha256': hashlib.sha256(bytes(dst)).hexdigest()},
       'sameLength': len(src) == len(dst), 'differingBytes': len(diff),
       'differingBytesOutsideRewrittenStrings': len(outside), 'rewrittenRanges': len(ranges),
       'strings': recs}
json.dump(res, open(outp, 'w'), indent=1)
print(json.dumps({k: v for k, v in res.items() if k != 'strings'}))
for r in recs:
    print(r['length'], r['new'], [(o['member'], o['section']) for o in r['occurrences']])
