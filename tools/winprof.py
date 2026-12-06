"""Tiny sampling profiler for Windows x64: suspends the target's threads
every ~1 ms, reads RIP, maps it to symbols (nm of the exe).
usage: python winprof.py <exe> <args...>   (prints top functions)
With LUAU_TRACE=1, samples in trace code are attributed to traces (it sets
LUAU_TRACE_ADDR=1 for that: the traces' address ranges go to stderr)."""
import os, ctypes, ctypes.wintypes as wt, subprocess, sys, time, bisect, collections, re

k32 = ctypes.WinDLL('kernel32', use_last_error=True)
psapi = ctypes.WinDLL('psapi', use_last_error=True)
TH32CS_SNAPTHREAD = 4
THREAD_ALL = 0x001F03FF
CONTEXT_CONTROL = 0x00100001

class THREADENTRY32(ctypes.Structure):
    _fields_ = [('dwSize', wt.DWORD), ('cntUsage', wt.DWORD), ('th32ThreadID', wt.DWORD), ('th32OwnerProcessID', wt.DWORD),
                ('tpBasePri', ctypes.c_long), ('tpDeltaPri', ctypes.c_long), ('dwFlags', wt.DWORD)]

class CONTEXT(ctypes.Structure):
    _pack_ = 16
    _fields_ = [('P1Home', ctypes.c_uint64), ('P2Home', ctypes.c_uint64), ('P3Home', ctypes.c_uint64), ('P4Home', ctypes.c_uint64),
                ('P5Home', ctypes.c_uint64), ('P6Home', ctypes.c_uint64), ('ContextFlags', wt.DWORD), ('MxCsr', wt.DWORD),
                ('SegCs', wt.WORD), ('SegDs', wt.WORD), ('SegEs', wt.WORD), ('SegFs', wt.WORD), ('SegGs', wt.WORD), ('SegSs', wt.WORD),
                ('EFlags', wt.DWORD), ('Dr0', ctypes.c_uint64), ('Dr1', ctypes.c_uint64), ('Dr2', ctypes.c_uint64), ('Dr3', ctypes.c_uint64),
                ('Dr6', ctypes.c_uint64), ('Dr7', ctypes.c_uint64), ('Rax', ctypes.c_uint64), ('Rcx', ctypes.c_uint64), ('Rdx', ctypes.c_uint64),
                ('Rbx', ctypes.c_uint64), ('Rsp', ctypes.c_uint64), ('Rbp', ctypes.c_uint64), ('Rsi', ctypes.c_uint64), ('Rdi', ctypes.c_uint64),
                ('R8', ctypes.c_uint64), ('R9', ctypes.c_uint64), ('R10', ctypes.c_uint64), ('R11', ctypes.c_uint64), ('R12', ctypes.c_uint64),
                ('R13', ctypes.c_uint64), ('R14', ctypes.c_uint64), ('R15', ctypes.c_uint64), ('Rip', ctypes.c_uint64),
                ('rest', ctypes.c_byte * 1232)]

def symbols(exe):
    out = subprocess.run(['nm', '-C', '--defined-only', exe], capture_output=True, text=True, errors='ignore').stdout
    syms = []
    for l in out.split('\n'):
        m = re.match(r'([0-9a-f]+) [tTwW] (.*)', l)
        if m:
            syms.append((int(m.group(1), 16), m.group(2)))
    syms.sort()
    return syms

def image_base(exe):
    out = subprocess.run(['objdump', '-p', exe], capture_output=True, text=True, errors='ignore').stdout
    m = re.search(r'ImageBase\s+([0-9a-fA-F]+)', out)
    return int(m.group(1), 16)

def module_base(hproc):
    mods = (ctypes.c_void_p * 1024)()
    need = wt.DWORD()
    for _ in range(200):
        if psapi.EnumProcessModules(hproc, mods, ctypes.sizeof(mods), ctypes.byref(need)) and need.value:
            return mods[0]
        time.sleep(0.002)
    return None

ALL = bool(__import__('os').environ.get('WINPROF_ALL'))
FOCUS = __import__('os').environ.get('WINPROF_FOCUS')
lines = collections.Counter()
jitrips = collections.Counter()

def main():
    exe = sys.argv[1]
    syms = symbols(exe)
    addrs = [s[0] for s in syms]
    pref = image_base(exe)
    errf = open(os.environ.get('WINPROF_ERR', 'winprof_err.txt'), 'w')
    env = dict(os.environ)
    if env.get('LUAU_TRACE'):
        env.setdefault('LUAU_TRACE_ADDR', '1')
    p = subprocess.Popen(sys.argv[1:], stdout=subprocess.DEVNULL, stderr=errf, env=env)
    hproc = k32.OpenProcess(0x0410 | 0x1F0FFF, False, p.pid)
    base = module_base(hproc) or pref
    delta = base - pref
    counts = collections.Counter()
    total = 0
    ctx = CONTEXT()
    handles = {}
    it = 0
    while p.poll() is None:
        if it % 200 == 0:
            snap = k32.CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD, 0)
            te = THREADENTRY32(); te.dwSize = ctypes.sizeof(te)
            ok = k32.Thread32First(snap, ctypes.byref(te))
            while ok:
                if te.th32OwnerProcessID == p.pid and te.th32ThreadID not in handles:
                    h = k32.OpenThread(THREAD_ALL, False, te.th32ThreadID)
                    if h:
                        handles[te.th32ThreadID] = h
                ok = k32.Thread32Next(snap, ctypes.byref(te))
            k32.CloseHandle(snap)
        it += 1
        for h in list(handles.values()):
            if k32.SuspendThread(h) == 0xFFFFFFFF:
                continue
            ctx.ContextFlags = CONTEXT_CONTROL
            if k32.GetThreadContext(h, ctypes.byref(ctx)):
                rip = ctx.Rip - delta
                i = bisect.bisect_right(addrs, rip) - 1
                if addrs and addrs[0] <= rip <= addrs[-1] + (1 << 16) and i >= 0:
                    counts[syms[i][1]] += 1
                    total += 1
                    if FOCUS and FOCUS in syms[i][1]:
                        lines[rip] += 1
                elif ALL:
                    counts['[system dll]' if ctx.Rip >= 0x7ff000000000 else '[jit code]'] += 1
                    total += 1
                    if ctx.Rip < 0x7ff000000000:
                        jitrips[ctx.Rip] += 1
            k32.ResumeThread(h)
        time.sleep(0.0002)
    print(total, 'samples')
    if jitrips:
        errf.close()
        ranges = []
        for l in open(os.environ.get('WINPROF_ERR', 'winprof_err.txt'), errors='ignore'):
            m = re.search(r'\[ADDR\] tag=(\d+) id=(\d+) pc=(\d+) side_of=(.*) start=0x([0-9a-f]+) end=0x([0-9a-f]+)', l)
            if m:
                ranges.append((int(m.group(5), 16), int(m.group(6), 16), 'trace %s pc %s side %s' % (m.group(2), m.group(3), m.group(4))))
        per = collections.Counter()
        offs = collections.Counter()
        for rip, c in jitrips.items():
            hit = [r for r in ranges if r[0] <= rip < r[1]]
            if hit:
                per[hit[0][2]] += c
                offs[(hit[0][2], rip - hit[0][0])] += c
            else:
                per['(method jit / other)'] += c
        print('-- jit code by trace')
        for k, c in per.most_common(15):
            print('%6d %s' % (c, k))
        print('-- hottest offsets')
        for (k, o), c in offs.most_common(25):
            print('%6d %s +0x%x' % (c, k, o))
    if os.environ.get('WINPROF_GROUP'):
        g = collections.Counter()
        for name, c in counts.items():
            m = re.search(r'luau_rt::(jit::\w+|codegen::\w+|\w+)', name)
            key = m.group(1) if m else ('alloc/std' if ('alloc' in name or 'core::' in name or 'hashbrown' in name or '__rust' in name) else name[:40])
            g[key] += c
        for k, c in g.most_common(25):
            print('%5.1f%% [%s]' % (100 * c / max(total, 1), k))
    for name, c in counts.most_common(int(__import__('os').environ.get('WINPROF_TOP', '70'))):
        print('%5.1f%% %s' % (100 * c / max(total, 1), name[:150]))
    if FOCUS and lines:
        addrs_ = [a for a, _ in lines.most_common()]
        want = os.environ.get('WINPROF_FILE', '')
        bylines = collections.Counter()
        out = subprocess.run(['addr2line', '-a', '-i', '-e', exe] + ['%x' % a for a in addrs_], capture_output=True, text=True).stdout.splitlines()
        cur = None
        picked = {}
        for l in out:
            if l.startswith('0x'):
                cur = int(l, 16)
                continue
            name = l.replace(chr(92), '/').split('/')[-1]
            if cur is not None and cur not in picked and (not want or name.startswith(want)):
                picked[cur] = name
        for a in addrs_:
            bylines[picked.get(a, '?')] += lines[a]
        print('-- lines in', FOCUS)
        for l, c in bylines.most_common(30):
            print('%5d %s' % (c, l))

main()
