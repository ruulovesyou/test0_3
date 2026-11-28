local Palettes = require('Theme/Palette')
local Theme={}; Theme.__index=Theme
function Theme.new() return setmetatable({name='Original',custom={},bindings=setmetatable({},{__mode='k'})},Theme) end
function Theme:get(k) return Color3.fromHex((self.name=='Custom' and self.custom[k]) or (Palettes[self.name] or Palettes.Original)[k]) end
function Theme:bind(obj,property,token) local b=self.bindings[obj] or {}; self.bindings[obj]=b; b[property]=token; obj[property]=self:get(token) end
function Theme:apply(name) assert(Palettes[name] or name=='Custom','Unknown theme'); self.name=name; for obj,b in pairs(self.bindings) do if obj.Parent then for prop,token in pairs(b) do obj[prop]=self:get(token) end end end end
function Theme:setToken(k,v) assert(Palettes.Original[k] and type(v)=='string' and v:match('^#%x%x%x%x%x%x$'),'Invalid theme token'); self.custom[k]=v; self:apply('Custom') end
Theme.Palettes=Palettes
return Theme
