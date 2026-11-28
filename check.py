#!/usr/bin/env python3
"""Portable structural and Lua 5.4 syntax/state check (not a Roblox engine test)."""
from pathlib import Path
import ctypes as C,ctypes.util
import re,subprocess,sys
root=Path(__file__).resolve().parents[1]
lib=C.CDLL(ctypes.util.find_library('lua5.4') or 'liblua5.4.so.0')
lib.luaL_newstate.restype=C.c_void_p
lib.luaL_openlibs.argtypes=[C.c_void_p]
lib.luaL_loadstring.argtypes=[C.c_void_p,C.c_char_p];lib.luaL_loadstring.restype=C.c_int
lib.lua_pcallk.argtypes=[C.c_void_p,C.c_int,C.c_int,C.c_int,C.c_longlong,C.c_void_p];lib.lua_pcallk.restype=C.c_int
lib.lua_tolstring.argtypes=[C.c_void_p,C.c_int,C.c_void_p];lib.lua_tolstring.restype=C.c_char_p
lib.lua_close.argtypes=[C.c_void_p]
def check(code,run=False):
    L=lib.luaL_newstate();lib.luaL_openlibs(L)
    try:
        rc=lib.luaL_loadstring(L,code.encode())
        if not rc and run:rc=lib.lua_pcallk(L,0,0,0,0,None)
        if rc:raise RuntimeError(lib.lua_tolstring(L,-1,None).decode())
    finally:lib.lua_close(L)
files=list((root/'src').rglob('*.luau'))+list((root/'dist').glob('*.luau'))
for p in files:
    try:check(p.read_text())
    except Exception as e:raise RuntimeError(f'{p}: {e}')
store=(root/'src/Core/Store.luau').read_text(); schema=(root/'src/Demo/Schema.luau').read_text()
check('math.clamp=function(x,a,b) return math.min(math.max(x,a),b) end; warn=print\nlocal Store=(function()\n'+store+'\nend)()\nlocal schema=(function()\n'+schema+'''\nend)()
local s=Store.new(schema)
assert(#s.order==55)
assert(s:get('autofarm')==false)
local calls=0; local off=s:on('autofarm',function(n,p,m) assert(n==true and p==false and m.flag=='autofarm'); calls=calls+1 end)
s:set('autofarm',true); assert(calls==1); off(); s:reset('autofarm'); assert(s:get('autofarm')==false)
assert(s:set('adjustment',200)==100); assert(s:set('adjustment',-2)==0)
local d=s:set('range',{88,12}); assert(d[1]==12 and d[2]==88)
local m=s:set('selection',{'Option A','Option A','BAD'}); assert(#m==1 and m[1]=='Option A')
assert(not s:allowed(s.defs.delay)); s:set('advanced',true); assert(s:allowed(s.defs.delay))
s:refresh('selection',{'Z'}); assert(#s:get('selection')==0)
s.pins.autofarm=true; local snap=s:snapshot(); s:set('autofarm',true); s:restore(snap); assert(s:get('autofarm')==false and s.pins.autofarm)
s:add({flag='test',group='Tools',type='toggle',label='Test',default=false}); assert(s:remove('test'))
assert(s:set('color','#123ABC')=='#123abc'); assert(s:set('color','bad')=='#bbbbbb')
assert(s:get('interface_key').key=='Insert'); local v=s:get('interface_key'); v.key='F9'; assert(s:get('interface_key').key=='Insert')
''',True)
print(f'PASS: {len(files)} Lua syntax checks; 55 definitions; state assertions passed.')
