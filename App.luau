local Store=require('Core/Store')
local Theme=require('Theme/Theme')
local Gui=require('Core/Gui')
local Icon=require('Icons/Icon')
local Rows=require('Components/Rows')
local App={}; App.__index=App
local UIS=game:GetService('UserInputService')
local function offset(x,y) return UDim2.fromOffset(x,y) end
local defaults={density='Standard',scale=100,collapsed=false,animations=true,touch=false,rememberPosition=true,rememberTab=false,autoSave=false,loadStartup=true,profile='Default'}
function App.new(parent,schema,options)
    options=options or {}; local self=setmetatable({store=Store.new(schema),theme=Theme.new(),prefs=Store.copy(defaults),defaults=defaults,profiles={},page='General',expanded='Farming',folds={},nested='General',keyStatus='Idle',width=920,height=590,x=24,y=24,connections={},title=options.title or 'Lunyx — The Bench',options=options,dynamicCount=0,updated=false},App)
    self.g=Gui.new(self.theme); local g=self.g
    local existing=parent:FindFirstChild('LunyxBench'); if existing then existing:Destroy() end
    self.screen=g:make('ScreenGui',parent,{Name='LunyxBench',IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=100,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    self.root=g:frame(self.screen,0,0,0,0); self.root.Size=UDim2.fromScale(1,1); self.root.Name='Viewport'
    self.window=g:frame(self.root,24,24,920,590,'outer'); self.window.Name='Window'; self.window.Active=true
    self.scale=g:make('UIScale',self.window,{Scale=1})
    self.top=g:frame(self.window,9,9,902,36); self.top.Name='Topbar'
    self.brand=g:button(self.top,'',0,0,156,36,nil,'panel'); self.brand.Name='Brand'; g:corner(self.brand,4); Icon.draw(g,self.brand,'grid',12,10,15,'text'); self.brandText=g:label(self.brand,self.title,35,0,120,36,12,nil,true)
    self.collapseButton=g:button(self.top,'',161,5,26,26,function() self.prefs.collapsed=not self.prefs.collapsed; self:closePop(); self:layout(); self:render() end)
    self.searchWrap=g:frame(self.top,192,0,500,36); Icon.draw(g,self.searchWrap,'search',4,10,15)
    self.search=g:input(self.searchWrap,'',25,5,470,26,nil,'Search features...'); self.search.TextSize=12; self.search.BackgroundTransparency=1
    self.updateButton=g:button(self.top,'',0,5,26,26,function() if self.overlay=='update' then self:closePop() else self:updates() end end); Icon.draw(g,self.updateButton,'update',5,5,15); self.updateDot=g:frame(self.updateButton,18,3,5,5,'accent',3)
    self.settingsButton=g:button(self.top,'',0,5,26,26,function() if self.overlay=='settings' then self:closePop() else self:settings() end end); Icon.draw(g,self.settingsButton,'settings',5,5,15)
    self.minButton=g:button(self.top,'',0,5,26,26,function() self:hide(true) end); Icon.draw(g,self.minButton,'min',5,5,15)
    self.hideButton=g:button(self.top,'',0,5,26,26,function() self:hide(true) end); Icon.draw(g,self.hideButton,'hide',5,5,15)
    self.body=g:frame(self.window,9,45,902,536,'main',4); self.side=g:frame(self.body,0,0,156,536,'panel',4); self.nav=g:scroll(self.side,5,8,146,450); self.profile=g:frame(self.side,0,0,156,56); self.main=g:scroll(self.body,165,9,728,518); self.main.Name='Main'
    self.resize=g:button(self.window,'',900,570,18,18,nil); local l1=g:frame(self.resize,5,13,9,1,'muted'); local l2=g:frame(self.resize,13,5,1,9,'muted')
    self.reopen=g:button(self.root,'Show interface',14,14,105,32,function() self:hide(false) end,'panel',12); self.reopen.Visible=false
    self.toasts=g:frame(self.window,0,0,260,220); self.toasts.ZIndex=60; self.toastList={}
    self.brand.InputBegan:Connect(function(input) if self:isPointer(input) then self:closePop(); local start=input.Position; local x,y=self.x,self.y; self:drag(input,function(pos) self.x=x+(pos.X-start.X)/self.scale.Scale; self.y=y+(pos.Y-start.Y)/self.scale.Scale; self:fit() end) end end)
    self.resize.InputBegan:Connect(function(input) if self:isPointer(input) then self:closePop(); local start=input.Position; local w,h=self.width,self.height; self:drag(input,function(pos) self.width=w+(pos.X-start.X)/self.scale.Scale; self.height=h+(pos.Y-start.Y)/self.scale.Scale; self:layout(); self:render() end) end end)
    self.search:GetPropertyChangedSignal('Text'):Connect(function() if not self.suppressSearch then self:paintSearch() end end); self.search.Focused:Connect(function() self:paintSearch() end)
    self:connect(UIS.InputChanged,function(input) if self.dragState and (input==self.dragState.input or (self.dragState.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then self.dragState.move(input.Position) end end)
    self:connect(UIS.InputEnded,function(input) if self.dragState and input==self.dragState.input then self.dragState=nil end; self:keyUp(input) end)
    self:connect(UIS.InputBegan,function(input,processed) self:keyDown(input,processed); if self:isPointer(input) and self.pop then local p=self.pop; local m=input.Position; local a,b=p.AbsolutePosition,p.AbsoluteSize; if m.X<a.X or m.Y<a.Y or m.X>a.X+b.X or m.Y>a.Y+b.Y then -- allow the clicked control to finish first
            task.defer(function() if self.pop==p then self:closePop() end end)
        end end end)
    self:connect(self.root:GetPropertyChangedSignal('AbsoluteSize'),function() self:layout(); self:render() end)
    self.screen.Destroying:Connect(function() self.dead=true; for _,c in ipairs(self.connections) do c:Disconnect() end; self.connections={} end)
    self:layout(); self:render(); return self
end
function App:connect(signal,fn) local c=signal:Connect(fn); table.insert(self.connections,c); return c end
function App:isPointer(i) return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch end
function App:drag(i,move) self.dragState={input=i,move=move} end
function App:fit()
    local s=self.scale.Scale; local vw,vh=self.root.AbsoluteSize.X/s,self.root.AbsoluteSize.Y/s; if vw<1 or vh<1 then return end
    self.width=math.clamp(self.width,math.min(320,vw),vw); self.height=math.clamp(self.height,math.min(240,vh),vh); self.x=math.clamp(self.x,0,math.max(0,vw-self.width)); self.y=math.clamp(self.y,0,math.max(0,vh-self.height)); self.window.Position=offset(self.x,self.y); self.window.Size=offset(self.width,self.height)
end
function App:layout()
    if self.dead then return end; self.scale.Scale=self.prefs.scale/100; self:fit(); local g=self.g; local w,h=self.width,self.height; local side=self.prefs.collapsed and 44 or (self.root.AbsoluteSize.X<=540 and 115 or 156); self.sideWidth=side
    self.top.Size=offset(w-18,36); self.brand.Size=offset(side,36); self.brandText.Visible=not self.prefs.collapsed; self.brandText.Size=offset(math.max(0,side-48),36)
    if self.brandMask then self.brandMask:Destroy() end; self.brandMask=g:frame(self.brand,side-math.ceil(side*.1),0,math.ceil(side*.1),36); local mw=math.ceil(side*.1); for i=0,mw-1 do g:frame(self.brandMask,i,0,1,36*(i+1)/mw,'outer') end
    self.collapseButton.Position=offset(side+5,5); g:clear(self.collapseButton); g:corner(self.collapseButton,4); Icon.draw(g,self.collapseButton,self.prefs.collapsed and 'expand' or 'collapse',5,5,15)
    local buttons={self.updateButton,self.settingsButton,self.minButton,self.hideButton}; for i,b in ipairs(buttons) do b.Position=offset(w-18-(5-i)*31+5,5) end
    self.searchWrap.Position=offset(side+36,0); local sw=math.max(0,w-18-124-side-36); self.searchWrap.Size=offset(sw,36); self.search.Size=offset(math.max(0,sw-25),26); self.searchWrap.Visible=sw>=45
    self.body.Size=offset(w-18,h-54); self.side.Size=offset(side,h-54); self.nav.Size=offset(side-10,math.max(0,h-54-65)); self.profile.Position=offset(0,h-54-56); self.profile.Size=offset(side,56)
    self.main.Position=offset(side+9,9); self.main.Size=offset(math.max(1,w-18-side-18),math.max(1,h-72)); self.resize.Position=offset(w-20,h-20); self.toasts.Position=offset(w-272,h-234)
end
function App:hide(value) self:closePop(); self:closeSearch(); self.window.Visible=not value; self.reopen.Visible=value end
function App:hideTooltip() self.tipGeneration=(self.tipGeneration or 0)+1; if self.tip then self.tip:Destroy(); self.tip=nil end end
function App:tooltip(text,row) self:hideTooltip(); local gen=self.tipGeneration; task.delay(.45,function() if self.dead or self.tipGeneration~=gen or not row.Parent then return end; local pos=(row.AbsolutePosition-self.window.AbsolutePosition)/self.scale.Scale; local w=math.min(300,self.width-10); local tip=self.g:frame(self.window,math.clamp(pos.X,5,self.width-w-5),math.min(self.height-38,pos.Y+row.AbsoluteSize.Y/self.scale.Scale+5),w,33,'pop',3); tip.ZIndex=70; local l=self.g:label(tip,text,6,0,w-12,33,10); l.TextWrapped=true; self.tip=tip end) end
function App:notify(text)
    if self.dead then return end; local g=self.g; local toast=g:frame(self.toasts,0,0,260,42,'pop',4); Icon.draw(g,toast,'check',8,13,15); local l=g:label(toast,tostring(text),29,0,201,42,11); l.TextWrapped=true; table.insert(self.toastList,toast)
    local function reflow() if self.dead then return end; for i,t in ipairs(self.toastList) do t.Position=offset(0,220-(#self.toastList-i+1)*47) end end
    local function remove() if self.dead then return end; for i,t in ipairs(self.toastList) do if t==toast then table.remove(self.toastList,i); toast:Destroy(); break end end; reflow() end
    g:button(toast,'×',232,8,23,25,remove); if #self.toastList>4 then table.remove(self.toastList,1):Destroy() end; reflow(); task.delay(3.2,remove)
end
function App:autosave() if self.prefs.autoSave then self.profiles[self.prefs.profile]=self.store:snapshot() end end
function App:set(flag,value,source,noPaint) local v=self.store:set(flag,value,{source=source}); self:autosave(); if not noPaint then local featureFlag=self.overlay=='feature' and self.featureFlag; self:render(); if featureFlag and self.rowMap[featureFlag] then self:feature(featureFlag,self.rowMap[featureFlag]) end end; return v end
function App:save() self.profiles[self.prefs.profile]=self.store:snapshot(); self:notify('Configuration saved (session)'); return self.profiles[self.prefs.profile] end
function App:load() local s=self.profiles[self.prefs.profile]; if not s then self:notify('No saved configuration'); return false end; self.store:restore(s); self:render(); self:notify('Configuration loaded'); return true end
function App:action(d)
    if d.onAction then local ok,err=pcall(d.onAction); if not ok then warn(err) end; return end
    local a=d.action; if a=='run' then self.runGeneration=(self.runGeneration or 0)+1; local gen=self.runGeneration; task.spawn(function() for n=0,100,5 do if self.dead or self.runGeneration~=gen then return end; self:set('processing',n,'demo'); task.wait(.065) end; if self.store:get('notifications') then self:notify('Demo completed') end end)
    elseif a=='add' then self.dynamicCount=self.dynamicCount+1; self.store:add({flag='demo.'..self.dynamicCount,group='Tools',type='toggle',label='Demo control '..self.dynamicCount,default=false}); self:render(); self:notify('Control added')
    elseif a=='remove' then for i=#self.store.order,1,-1 do local f=self.store.order[i]; if f:match('^demo%.') then self.store:remove(f); self:render(); self:notify('Control removed'); return end end; self:notify('No dynamic control to remove')
    elseif a=='refresh' then self.store:refresh('selection',{'Option A','Option B','Option C','Option D','Option E'}); self:notify('Dropdown options refreshed'); self:render()
    elseif a=='apply' then self:notify('Preferences applied') elseif a=='configs' then self:settings('Save Configs') elseif a=='ui' then self:settings('UI Settings') end
end
local function combo(input)
    local key=input.KeyCode.Name; if key=='Unknown' then return nil end
    local map={LeftControl='Control',RightControl='Control',LeftAlt='Alt',RightAlt='Alt',LeftShift='Shift',RightShift='Shift',LeftMeta='Meta',RightMeta='Meta',Return='Enter'}; key=map[key] or key; if Store.contains({'Control','Alt','Shift','Meta'},key) then return nil end
    local parts={}; for _,m in ipairs({{'Ctrl',Enum.KeyCode.LeftControl,Enum.KeyCode.RightControl},{'Alt',Enum.KeyCode.LeftAlt,Enum.KeyCode.RightAlt},{'Shift',Enum.KeyCode.LeftShift,Enum.KeyCode.RightShift}}) do if UIS:IsKeyDown(m[2]) or UIS:IsKeyDown(m[3]) then table.insert(parts,m[1]) end end; table.insert(parts,key); return table.concat(parts,' + ')
end
function App:keyDown(input,processed)
    if input.UserInputType~=Enum.UserInputType.Keyboard then return end; local k=combo(input); if not k then return end
    if self.capture then local capture=self.capture; self.capture=nil; if k=='Escape' then capture.button.Text=self.store:get(capture.flag).key; return end; for _,f in ipairs({'interface_key','quick_search','demo_shortcut'}) do if f~=capture.flag and self.store:get(f).key:lower()==k:lower() then capture.button.Text=self.store:get(capture.flag).key; self:notify('Shortcut already assigned'); return end end; self:set(capture.flag,{key=k,mode=self.store:get(capture.flag).mode},'keybind',true); capture.button.Text=k; self:render(); return end
    if k=='Escape' then self:closePop(); self:closeSearch(); return end
    if self.searchResults and UIS:GetFocusedTextBox()==self.search then if k=='Enter' then self:chooseSearch(self.searchIndex); return elseif (k=='Up' or k=='Down') and #self.searchResults>0 then self.searchIndex=(self.searchIndex-1+(k=='Down' and 1 or -1))%#self.searchResults+1; for i,b in ipairs(self.searchButtons) do b.BackgroundTransparency=i==self.searchIndex and 0 or 1; b.BackgroundColor3=self.theme:get('hover') end; return end end
    if processed or UIS:GetFocusedTextBox() or not self.store.defs.shortcuts or not self.store:get('shortcuts') then return end
    for _,f in ipairs({'interface_key','quick_search','demo_shortcut'}) do if self.store.defs[f] then local v=self.store:get(f); if k:lower()==v.key:lower() then
        if f=='interface_key' then if v.mode=='Hold' then self.heldVisibility=input.KeyCode; self:hide(false) else self:hide(self.window.Visible) end
        elseif f=='quick_search' then self:hide(false); self.search:CaptureFocus()
        else if v.mode=='Hold' then self.heldDemo=input.KeyCode; self.keyStatus='Held' elseif v.mode=='Toggle' then self.keyStatus=self.keyStatus=='Active' and 'Idle' or 'Active' else self.keyStatus='Pressed'; task.delay(.45,function() if not self.dead then self.keyStatus='Idle'; self:render() end end) end; self:render() end; return end end end
end
function App:keyUp(input) if input.KeyCode==self.heldVisibility then self.heldVisibility=nil; self:hide(true) end; if input.KeyCode==self.heldDemo then self.heldDemo=nil; self.keyStatus='Idle'; self:render() end end
function App:destroy() if not self.dead then self.screen:Destroy() end end
require('Components/Navigation').install(App)
require('Components/Panels').install(App)
require('Components/Search').install(App)
require('Components/Overlays').install(App)
return App
