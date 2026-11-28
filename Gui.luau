local Gui={}; Gui.__index=Gui
local function offset(x,y) return UDim2.fromOffset(x,y) end
function Gui.new(theme) return setmetatable({theme=theme},Gui) end
function Gui:make(class,parent,props)
    local o=Instance.new(class); o.Name=class
    if o:IsA('GuiObject') then o.BorderSizePixel=0; o.BackgroundTransparency=1 end
    if o:IsA('TextLabel') or o:IsA('TextButton') or o:IsA('TextBox') then o.Font=Enum.Font.Arial; o.TextSize=11; o.TextXAlignment=Enum.TextXAlignment.Left; o.Text=''; self.theme:bind(o,'TextColor3','text') end
    if o:IsA('GuiButton') then o.AutoButtonColor=false end
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent
    if parent and o:IsA('GuiObject') and parent:IsA('GuiObject') and not (props and props.ZIndex) then o.ZIndex=parent.ZIndex end
    return o
end
function Gui:corner(o,r) if r and r>0 then local c=o:FindFirstChildOfClass('UICorner') or self:make('UICorner',o); c.CornerRadius=UDim.new(0,r) end; return o end
function Gui:frame(p,x,y,w,h,token,r) local o=self:make('Frame',p,{Position=offset(x,y),Size=offset(w,h)}); if token then o.BackgroundTransparency=0; self.theme:bind(o,'BackgroundColor3',token) end; return self:corner(o,r) end
function Gui:label(p,text,x,y,w,h,size,token,bold) local o=self:make('TextLabel',p,{Text=text,Position=offset(x,y),Size=offset(w,h),TextSize=size or 11,Font=bold and Enum.Font.ArialBold or Enum.Font.Arial,TextTruncate=Enum.TextTruncate.AtEnd}); if token then self.theme:bind(o,'TextColor3',token) end; return o end
function Gui:button(p,text,x,y,w,h,cb,token,size)
    local o=self:make('TextButton',p,{Text=text,Position=offset(x,y),Size=offset(w,h),TextSize=size or 11,TextXAlignment=Enum.TextXAlignment.Center,BackgroundTransparency=token and 0 or 1}); self:corner(o,4); if token then self.theme:bind(o,'BackgroundColor3',token) end
    o.MouseEnter:Connect(function() o.BackgroundTransparency=0; o.BackgroundColor3=self.theme:get('hover') end)
    o.MouseLeave:Connect(function() o.BackgroundTransparency=token and 0 or 1; if token then o.BackgroundColor3=self.theme:get(token) end end)
    if cb then o.Activated:Connect(cb) end; return o
end
function Gui:input(p,text,x,y,w,h,cb,placeholder)
    local o=self:make('TextBox',p,{Text=tostring(text or ''),PlaceholderText=placeholder or '',ClearTextOnFocus=false,Position=offset(x,y),Size=offset(w,h),TextSize=10,BackgroundTransparency=0}); self.theme:bind(o,'BackgroundColor3','input'); self.theme:bind(o,'PlaceholderColor3','muted'); self:corner(o,3); self:make('UIPadding',o,{PaddingLeft=UDim.new(0,5),PaddingRight=UDim.new(0,5)}); if cb then o.FocusLost:Connect(function() cb(o.Text,o) end) end; return o
end
function Gui:scroll(p,x,y,w,h)
    local o=self:make('ScrollingFrame',p,{Position=offset(x,y),Size=offset(w,h),CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=3,ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true}); self.theme:bind(o,'ScrollBarImageColor3','muted'); return o
end
function Gui:clear(p) for _,o in ipairs(p:GetChildren()) do o:Destroy() end end
return Gui
