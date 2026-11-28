local Store = {}
Store.__index = Store
local function copy(v)
    if type(v) ~= 'table' then return v end
    local t = {}; for k,x in pairs(v) do t[k] = copy(x) end; return t
end
local function equal(a,b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= 'table' then return a == b end
    for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
local function contains(t,v) for _,x in ipairs(t or {}) do if x==v then return true end end return false end
local function num(d,v,default)
    v=tonumber(v); if not v or v~=v or math.abs(v)==math.huge then return default end
    local lo,hi,step=d.min or 0,d.max or 99999,d.step or 1
    return math.clamp(lo+math.floor((v-lo)/step+0.5)*step,lo,hi)
end
local function validate(d,v)
    local t=d.type
    if t=='toggle' or t=='check' then if type(v)=='boolean' then return v end return d.default end
    if t=='range' or t=='number' or t=='stepper' then return num(d,v,d.default) end
    if t=='dual' then
        if type(v)~='table' or #v~=2 then return copy(d.default) end
        local a,b=num(d,v[1],d.min),num(d,v[2],d.min); return {math.min(a,b),math.max(a,b)}
    end
    if t=='select' or t=='radio' or t=='segment' then return contains(d.options,v) and v or d.options[1] end
    if t=='multi' then local a={}; if type(v)=='table' then for _,x in ipairs(v) do if contains(d.options,x) and not contains(a,x) then table.insert(a,x) end end end; return a end
    if t=='color' then if type(v)=='string' and v:match('^#%x%x%x%x%x%x$') then return v:lower() end return d.default end
    if t=='key' then if type(v)=='table' and type(v.key)=='string' and #v.key<=80 and contains({'Toggle','Hold','Press'},v.mode) then return copy(v) end return copy(d.default) end
    if t=='text' then return tostring(v or ''):sub(1,120) end
    return copy(v)
end
function Store.new(schema)
    local self=setmetatable({defs={},order={},pins={},listeners={},groups=copy(schema.groups),cats=copy(schema.cats)},Store)
    for _,d in ipairs(schema.specs or {}) do self:add(d) end
    return self
end
function Store:add(spec)
    assert(type(spec.flag)=='string' and spec.flag:match('^[%w_.%-]+$') and not self.defs[spec.flag],'Invalid or duplicate flag')
    local valid=false; for _,g in ipairs(self.groups) do if g[1]==spec.group then valid=true end end; assert(valid,'Unknown group')
    local d=copy(spec); d.value=validate(d,copy(d.default)); self.defs[d.flag]=d; table.insert(self.order,d.flag); return d.flag
end
function Store:remove(flag) if not self.defs[flag] then return false end; self.defs[flag]=nil; self.pins[flag]=nil; self.listeners[flag]=nil; for i,x in ipairs(self.order) do if x==flag then table.remove(self.order,i); break end end; return true end
function Store:get(flag) assert(self.defs[flag],'Unknown flag: '..tostring(flag)); return copy(self.defs[flag].value) end
function Store:set(flag,v,options)
    options=options or {}; local d=assert(self.defs[flag],'Unknown flag: '..tostring(flag)); local nextValue=validate(d,v); local prev=d.value
    if equal(prev,nextValue) then return copy(prev) end
    d.value=copy(nextValue)
    if not options.silent then
        local meta={flag=flag,source=options.source or 'api'}
        for _,key in ipairs({flag,'*'}) do for _,cb in ipairs(self.listeners[key] or {}) do local ok,err=pcall(cb,copy(nextValue),copy(prev),meta); if not ok then warn(err) end end end
        if d.onChange then local ok,err=pcall(d.onChange,copy(nextValue),copy(prev),meta); if not ok then warn(err) end end
    end
    return copy(nextValue)
end
function Store:on(flag,fn) assert(flag=='*' or self.defs[flag],'Unknown flag'); assert(type(fn)=='function','Expected callback'); local a=self.listeners[flag] or {}; self.listeners[flag]=a; table.insert(a,fn); return function() for i,x in ipairs(a) do if x==fn then table.remove(a,i); break end end end end
function Store:allowed(d) return not d.hidden and (not d.depends or (self.defs[d.depends.flag] and equal(self.defs[d.depends.flag].value,d.depends.equals))) end
function Store:reset(flag) return self:set(flag,self.defs[flag].default,{source='reset'}) end
function Store:refresh(flag,opts)
    local d=assert(self.defs[flag]); assert(contains({'select','multi','segment','radio'},d.type),'Not an options control'); assert(type(opts)=='table' and #opts>0,'Expected nonempty options'); local a={}; for _,x in ipairs(opts) do assert(type(x)=='string','Expected string option'); if not contains(a,x) then table.insert(a,x) end end; d.options=a; return self:set(flag,d.value,{source='refresh'})
end
function Store:snapshot() local s={values={},pins={}}; for _,f in ipairs(self.order) do local d=self.defs[f]; if not contains({'action','paragraph','status','nested','progress'},d.type) then s.values[f]=copy(d.value) end; if self.pins[f] then table.insert(s.pins,f) end end; return s end
function Store:restore(s) assert(type(s)=='table' and type(s.values)=='table','Invalid configuration'); for f,v in pairs(s.values) do if self.defs[f] then self:set(f,v,{source='load'}) end end; self.pins={}; if type(s.pins)=='table' then for _,f in ipairs(s.pins) do if self.defs[f] then self.pins[f]=true end end end end
Store.copy=copy; Store.contains=contains
return Store
