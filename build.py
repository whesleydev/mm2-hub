#!/usr/bin/env python3
import glob,subprocess,sys
parts=sorted(glob.glob('src/*.lua'))
out=''.join(open(p).read() for p in parts)
open('lunar_mm2.lua','w').write(out)
try:
    import lupa
    L=lupa.LuaRuntime(); f=L.eval('function(s) local q,e=load(s) return q and "OK" or tostring(e) end')
    r=f(out)
    print('build:',len(parts),'parts',len(out),'bytes ->',r)
    sys.exit(0 if r=='OK' else 1)
except ImportError:
    print('build:',len(parts),'parts',len(out),'bytes (sem lupa)')
