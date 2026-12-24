#!/usr/bin/env python3
"""Build + validate. Uso: python3 tests/check.py"""
import subprocess,sys,glob
r=subprocess.run([sys.executable,'build.py'],capture_output=True,text=True)
print(r.stdout.strip() or r.stderr.strip())
if r.returncode!=0: sys.exit(1)
src=open('lunar_mm2.lua').read()
import lupa
L=lupa.LuaRuntime(); f=L.eval('function(s) local q,e=load(s) return q and "OK" or tostring(e) end')
res=f(src)
print('compile:',res)
assert res=='OK'
# invariantes basicas
checks={
 'cfg table':'local cfg={',
 'hook':'hookmetamethod',
 'i18n traversal':'translateTree',
 'esp fallback':'boxAlt',
 'config io':'night_cfg.txt',
}
for k,v in checks.items():
    ok=v in src
    print(f'  {k}: {"ok" if ok else "FALTA"}')
    assert ok
print('TUDO OK', len(src),'bytes')
