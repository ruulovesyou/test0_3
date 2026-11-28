local Icon=require('Icons/Icon')
local Rows=require('Components/Rows')
local Store=require('Core/Store')
local Overlay={}
function Overlay.install(App)
function App:closePop() if self.pop then self.pop:Destroy(); self.pop=nil end; self.capture=nil; self.overlay=nil end
function App:openPop(title,anchor,width,height,kind)
    self:closePop(); self:closeSearch(); self.overlay=kind
    width=math.min(width,self.width-14); height=math.min(height,self.height-47)
    local scale=self.scale.Scale; local pos=(anchor.AbsolutePosition-self.window.AbsolutePosition)/scale; local size=anchor.AbsoluteSize/scale
    local x=math.clamp(pos.X,7,math.max(7,self.width-width-7)); local y=pos.Y+size.Y+6
    if y+height>self.height and pos.Y-height-6>=40 then y=pos.Y-height-6 end; y=math.clamp(y,40,math.max(40,self.height-height-7))
    local p=self.g:frame(self.window,x,y,width,height,'pop',5); p.ZIndex=40; p.Active=true; p.Name='Popover_'..kind; self.pop=p
    self.g:label(p,title,12,3,width-44,28,12,nil,true); local b=self.g:button(p,'',width-33,3,26,26,function() self:closePop() end); Icon.draw(self.g,b,'hide',5,5,15)
    local body=self.g:scroll(p,9,35,width-18,height-44); body.ZIndex=41; return body,width-22,height-44
end
function App:dropdown(flag,anchor)
    local d=self.store.defs[flag]; local multi=d.type=='multi'; local g=self.g; local body,w,h=self:openPop(d.label,anchor,260,math.min(300,84+#d.options*29+(multi and 30 or 0)),'drop')
    local query=g:input(body,'',0,0,w,25,nil,'Search options...'); local list=g:scroll(body,0,30,w,h-30-(multi and 29 or 0)); local function paint()
        g:clear(list); local y=0; local v=self.store:get(flag); for _,option in ipairs(d.options) do if option:lower():find(query.Text:lower(),1,true) then
            local selected=multi and Store.contains(v,option) or v==option
            local b=g:button(list,'',0,y,w-3,27,function() if multi then local a=self.store:get(flag); if Store.contains(a,option) then for i,x in ipairs(a) do if x==option then table.remove(a,i); break end end else table.insert(a,option) end; self:set(flag,a,'user',true); self:render(); paint() else self:set(flag,option,'user'); self:closePop() end end,selected and 'hover' or nil)
            g:label(b,option,multi and 25 or 7,0,w-47,27,11); if multi then local c=g:frame(b,6,6,14,14,selected and 'accent' or 'input',2); if selected then Icon.draw(g,c,'check',0,0,14,'ink') end elseif selected then Icon.draw(g,b,'check',w-24,6,15) end; y=y+28
        end end; if y==0 then g:label(list,'No matches.',6,0,w-12,26,11,'muted') end; list.CanvasSize=UDim2.fromOffset(0,y) end
    query:GetPropertyChangedSignal('Text'):Connect(paint); paint(); if multi then for i,opt in ipairs({'Select all','Clear','Done'}) do g:button(body,opt,(i-1)*w/3,h-25,w/3-3,24,function() if i==3 then self:closePop() else self:set(flag,i==1 and d.options or {},'user',true); self:render(); paint() end end,i==3 and 'input' or nil,10) end end
    body.CanvasSize=UDim2.fromOffset(0,h)
end
function App:feature(flag,anchor)
    local d=self.store.defs[flag]; local body,w=self:openPop(d.label..' settings',anchor,260,188,'feature'); self.featureFlag=flag; local y=0
    for _,suffix in ipairs({'mode','amount','extra'}) do local child=self.store.defs[flag..'.'..suffix]; if child then y=y+Rows.mount(self,body,child,0,y,w)+5 end end
    self.g:button(body,'Reset defaults',0,y,100,25,function() for _,suffix in ipairs({'mode','amount','extra'}) do local f=flag..'.'..suffix; if self.store.defs[f] then self.store:reset(f) end end; self:closePop(); self:render() end,nil,10); self.g:button(body,'Done',w-50,y,50,25,function() self:closePop() end,'input',10); body.CanvasSize=UDim2.fromOffset(0,y+28)
end
function App:context(flag,anchor)
    local d=self.store.defs[flag]; local body,w=self:openPop(d.label,anchor,164,128,'context'); local y=0
    if self.store.defs[flag..'.mode'] then self.g:button(body,'Settings',0,y,w,26,function() self:feature(flag,anchor) end); y=y+27 end
    self.g:button(body,self.store.pins[flag] and 'Remove favorite' or 'Add to favorites',0,y,w,26,function() self.store.pins[flag]=not self.store.pins[flag] or nil; self:closePop(); self:render(); self:autosave() end); y=y+27
    self.g:button(body,'Reset defaults',0,y,w,26,function() self.store:reset(flag); self:closePop(); self:render(); self:notify('Default value restored') end); body.CanvasSize=UDim2.fromOffset(0,y+27)
end
function App:colorEditor(flag,anchor)
    local g=self.g; local body,w=self:openPop(self.store.defs[flag].label,anchor,260,185,'color'); local v=self.store:get(flag); local preview=g:frame(body,w-37,1,34,25,nil,3); preview.BackgroundTransparency=0; preview.BackgroundColor3=Color3.fromHex(v); g:label(body,'Color',5,0,100,27)
    local hex,rgb; local function change(n) if not n:match('^#%x%x%x%x%x%x$') then self:notify('Enter a six-digit HEX color'); n=self.store:get(flag) end; self:set(flag,n,'color',true); self:render(); hex.Text=n; preview.BackgroundColor3=Color3.fromHex(n); for i,b in ipairs(rgb) do b.Text=tostring(tonumber(n:sub(i*2,i*2+1),16)) end end
    g:label(body,'HEX',5,31,75,26); hex=g:input(body,v,w-95,31,95,25,function(n) if n:sub(1,1)~='#' then n='#'..n end; change(n) end); g:label(body,'RGB',5,62,75,26); rgb={}; for i=1,3 do rgb[i]=g:input(body,tonumber(v:sub(i*2,i*2+1),16),w-153+(i-1)*52,62,48,25,function() local a={}; for j,b in ipairs(rgb) do a[j]=math.clamp(math.floor((tonumber(b.Text) or 0)+.5),0,255) end; change(string.format('#%02x%02x%02x',a[1],a[2],a[3])) end) end
    g:button(body,'Done',w-50,98,50,25,function() self:closePop() end,'input',10); body.CanvasSize=UDim2.fromOffset(0,125)
end
function App:keyEditor(flag,anchor)
    local g=self.g; local d=self.store.defs[flag]; local body,w=self:openPop(d.label,anchor,260,175,'key'); local v=self.store:get(flag); g:label(body,'Key',5,0,70,27); local b=g:button(body,v.key,w-130,0,130,25,function() self.capture={flag=flag,button=nil}; self.capture.button=body:FindFirstChild('Capture'); self.capture.button.Text='Press key...' end,'input',10); b.Name='Capture'
    g:label(body,'Activation',5,32,70,27); for i,mode in ipairs({'Toggle','Hold','Press'}) do g:button(body,mode,w-150+(i-1)*50,32,48,25,function() self:set(flag,{key=self.store:get(flag).key,mode=mode},'key',true); self:render(); self:keyEditor(flag,anchor.Parent and anchor or self.settingsButton) end,v.mode==mode and 'hover' or 'input',10) end
    g:button(body,'Reset',0,67,60,25,function() self.store:reset(flag); self:closePop(); self:render() end,nil,10); g:button(body,'Done',w-50,67,50,25,function() self:closePop() end,'input',10); body.CanvasSize=UDim2.fromOffset(0,95)
end
function App:settings(tab)
    self.settingsTab=tab or self.settingsTab or 'Themes'; local g=self.g; local body,w=self:openPop('Settings',self.settingsButton,316,self.settingsTab=='Themes' and (self.customEditor and 520 or 315) or 395,'settings'); local y=31
    for i,name in ipairs({'Themes','UI Settings','Save Configs'}) do g:button(body,name,(i-1)*w/3,0,w/3-2,25,function() self:settings(name) end,self.settingsTab==name and 'hover' or 'input',10) end
    local function setting(label,value,cb)
        g:label(body,label,5,y,w-120,30,11); g:button(body,value,w-108,y+3,108,24,cb,'input',10); y=y+32
    end
    local function prefToggle(label,key) local v=self.prefs[key]; g:label(body,label,5,y,w-45,30,11); local b=g:button(body,'',w-35,y+7,30,16,function() self.prefs[key]=not self.prefs[key]; self:autosave(); self:layout(); self:render(); self:settings() end,v and 'accent' or 'hover'); g:corner(b,9); g:frame(b,v and 16 or 2,2,12,12,v and 'ink' or 'muted',6); y=y+32 end
    local function cycle(label,key,options) setting(label,tostring(self.prefs[key]),function() local idx=1; for i,v in ipairs(options) do if v==self.prefs[key] then idx=i%#options+1; break end end; self.prefs[key]=options[idx]; self:layout(); self:render(); self:settings() end) end
    if self.settingsTab=='Themes' then
        for _,name in ipairs({'Original','Obsidian','Graphite','Midnight','Titanium','Porcelain'}) do local b=g:button(body,'',0,y,w,30,function() self.customEditor=false; self.theme:apply(name); self:settings() end,self.theme.name==name and 'hover' or nil); local pal=self.theme.Palettes[name]; for i,k in ipairs({'main','row','hover','accent'}) do local s=g:frame(b,7+(i-1)*11,9,9,12,nil,2); s.BackgroundTransparency=0; s.BackgroundColor3=Color3.fromHex(pal[k]) end; g:label(b,name,57,0,w-90,30,11); if self.theme.name==name then Icon.draw(g,b,'check',w-23,7,15) end; y=y+30 end
        g:button(body,'Custom theme',0,y,w,27,function() if self.theme.name~='Custom' then self.theme.custom=Store.copy(self.theme.Palettes[self.theme.name]); self.theme:apply('Custom') end; self.customEditor=not self.customEditor; self:settings() end,self.theme.name=='Custom' and 'hover' or nil); y=y+31
        if self.customEditor then for _,k in ipairs({'outer','main','panel','row','input','hover','selected','text','muted','accent','ink','pop','fill','rail'}) do g:label(body,k,5,y,w-110,27,11); g:input(body,self.theme.custom[k] or self.theme.Palettes.Original[k],w-94,y,94,25,function(v) local ok=pcall(function() self.theme:setToken(k,v) end); if not ok then self:notify('Invalid HEX color') end end); y=y+28 end end
    elseif self.settingsTab=='UI Settings' then
        cycle('Interface density','density',{'Standard','Compact'}); cycle('UI scale','scale',{75,85,100,110,125}); prefToggle('Collapse sidebar','collapsed'); prefToggle('Animations','animations'); prefToggle('Touch targets','touch'); prefToggle('Remember window position','rememberPosition'); prefToggle('Remember last tab','rememberTab'); setting('Visibility shortcut',self.store:get('interface_key').key,function() self:keyEditor('interface_key',self.settingsButton) end)
    else
        cycle('Profile','profile',{'Default','Custom 1','Custom 2'}); prefToggle('Auto save','autoSave'); prefToggle('Load on startup','loadStartup'); setting('Configuration','Save',function() self:save(); self:settings() end); setting('Configuration','Load',function() self:load(); self:settings() end); setting('File','Import / Export',function() self:configText() end); setting('Saved profile','Delete',function() self:confirm('Delete saved configuration?','This removes the saved snapshot, not your current values.',function() self.profiles[self.prefs.profile]=nil; self:settings() end) end); g:label(body,self.profiles[self.prefs.profile] and 'Saved configuration available.' or 'No saved configuration. (Session only)',4,y,w-8,23,10,'muted'); y=y+25
    end
    g:button(body,'Reset defaults',0,y,105,24,function() self:confirm('Reset defaults?','Only the current settings category will be reset.',function() if self.settingsTab=='Themes' then self.theme.custom={}; self.theme:apply('Original'); self.customEditor=false elseif self.settingsTab=='UI Settings' then for _,k in ipairs({'density','scale','collapsed','animations','touch','rememberPosition','rememberTab'}) do self.prefs[k]=self.defaults[k] end else for _,k in ipairs({'autoSave','loadStartup','profile'}) do self.prefs[k]=self.defaults[k] end end; self:layout(); self:render(); self:settings() end) end,nil,10); g:button(body,'Done',w-50,y,50,24,function() self:closePop() end,'input',10); body.CanvasSize=UDim2.fromOffset(0,y+28)
end
function App:confirm(title,text,cb)
    local g=self.g; local body,w=self:openPop(title,self.settingsButton,280,150,'confirm'); local l=g:label(body,text,4,0,w-8,52,11,'muted'); l.TextWrapped=true; l.TextTruncate=Enum.TextTruncate.None; g:button(body,'Cancel',w-132,60,62,25,function() self:closePop() end,'input',10); g:button(body,'Confirm',w-65,60,65,25,function() self:closePop(); cb() end,'input',10); body.CanvasSize=UDim2.fromOffset(0,87)
end
function App:configText()
    local g=self.g; local http=game:GetService('HttpService'); local body,w,h=self:openPop('Import / Export JSON',self.settingsButton,316,265,'config'); local data=self.store:snapshot(); data.version=1; data.profile=self.prefs.profile; local box=g:input(body,http:JSONEncode(data),0,0,w,h-35,nil); box.MultiLine=true; box.TextWrapped=true; box.TextYAlignment=Enum.TextYAlignment.Top; box.TextTruncate=Enum.TextTruncate.None; g:button(body,'Import JSON',0,h-28,100,25,function() local ok,s=pcall(function() return http:JSONDecode(box.Text) end); if not ok or type(s)~='table' or s.version~=1 or type(s.values)~='table' then self:notify('Invalid configuration'); return end; self:confirm('Import configuration?','Known feature flags will be updated.',function() self.store:restore(s); self:save(); self:render(); self:settings('Save Configs') end) end,'input',10); g:button(body,'Done',w-50,h-28,50,25,function() self:closePop() end,'input',10); body.CanvasSize=UDim2.fromOffset(0,h)
end
function App:updates()
    local g=self.g; local body,w=self:openPop('Updates',self.updateButton,260,152,'update'); g:label(body,'Installed',4,0,100,28); g:label(body,self.updated and 'v18.1' or 'v18.0',w-55,0,55,28); g:label(body,'Latest',4,29,100,28); g:label(body,'v18.1',w-55,29,55,28); g:label(body,self.updated and 'Up to date' or 'Update available',4,61,w-120,24,10,'muted'); g:button(body,self.updated and 'Reset demo' or 'Update (demo)',w-110,61,110,24,function() self.updated=not self.updated; self.updateDot.Visible=not self.updated; self:closePop(); self:notify(self.updated and 'Demo update installed' or 'Demo update reset') end,'input',10); body.CanvasSize=UDim2.fromOffset(0,88)
end
end
return Overlay
