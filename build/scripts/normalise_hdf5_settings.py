# SPDX-License-Identifier: Apache-2.0
"""Replace the build-host lines of an HDF5 libhdf5.settings file with neutral text of the same length
("Configured on" -> date only, "Configured by" -> "not recorded", "Uname information" -> generic
Cygwin x86_64 text). The same length keeps H5lib_settings.o, and so the image layout, the same size.
usage: normalise_hdf5_settings.py <file>"""
import re, sys
p = sys.argv[1]
t = open(p, 'rb').read()
def sub(label, neutral_fn):
    global t
    m = re.search(rb'(?m)^( *' + label + rb': )(.*)$', t)
    assert m, label
    old = m.group(2); new = neutral_fn(old)
    assert len(new) <= len(old), (label, len(new), len(old))
    new = new + b' ' * (len(old) - len(new))
    t = t[:m.start(2)] + new + t[m.end(2):]
    print(label.decode(), len(old), 'bytes ->', new.rstrip().decode())
def date_only(old):
    m = re.match(rb'\w{3} (\w{3}) +(\d+) [\d:]+ \S+ (\d{4})$', old)
    if not m:
        assert old.startswith(b'2026-'), old
        return old.rstrip()
    mon = {b'Jan':1,b'Feb':2,b'Mar':3,b'Apr':4,b'May':5,b'Jun':6,b'Jul':7,b'Aug':8,b'Sep':9,b'Oct':10,b'Nov':11,b'Dec':12}[m.group(1)]
    return b'%s-%02d-%02d (time omitted)' % (m.group(3), mon, int(m.group(2)))
sub(rb'Configured on', date_only)
sub(rb'Configured by', lambda old: b'not recorded')
sub(rb'Uname information', lambda old: b'Cygwin x86_64 (build host details omitted)')
n0 = len(open(p, 'rb').read())
assert len(t) == n0
open(p, 'wb').write(t)
