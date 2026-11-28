local Icon=require('Icons/Icon')
local Rows={}
function Rows.mount(app,parent,d,x,y,w)
    local g=app.g; local t=d.type; local v=d.value
    local h=app.prefs.touch and 43 or app.prefs.density=='Compact' and 28 or 33
    if t=='multi' or t=='progress' then h=61 elseif t=='paragraph' then h=73 elseif t=='nested' then h=64 elseif (t=='range' or t=='dual') and w<205 then h=60 end
    local row=g:frame(parent,x,y,w,h,'row',4); row.Name=d.flag; row.Active=true
    local labelX=7; local right=w-7; local cy=math.floor(h/2)
    local function set(val) app:set(d.flag,val,'user') end
    local function label(width) return g:label(row,d.label,labelX,0,math.max(0,width or right-labelX),h,11) end
    local function btn(text,bw,cb) return g:button(row,text,right-bw,cy-12,bw,24,cb,'input',10) end
    local function toggle(value,bx,by,cb)
        local b=g:button(row,'',bx,by,30,16,cb,value and 'accent' or 'hover'); g:corner(b,9)
        g:frame(b,value and 16 or 2,2,12,12,value and 'ink' or 'muted',6); return b
    end
    if t=='toggle' then
        if app.store.defs[d.flag..'.mode'] then local b=g:button(row,'',4,cy-12,23,24,function() app:feature(d.flag,row) end); Icon.draw(g,b,'settings',4,4,15); labelX=30 end
        label(right-labelX-36); toggle(v,right-30,cy-8,function() set(not v) end)
    elseif t=='check' then
        label(right-25); local b=g:button(row,'',right-14,cy-7,14,14,function() set(not v) end,v and 'accent' or 'input'); if v then Icon.draw(g,b,'check',0,0,14,'ink') end
    elseif t=='select' then
        local bw=math.min(math.max(76,#tostring(v)*6+25),math.floor(w*.57)); label(right-bw-labelX-5)
        local b=btn(tostring(v)..'   ',bw,function() app:dropdown(d.flag,row) end); Icon.draw(g,b,'down',bw-15,6,11)
    elseif t=='multi' then
        g:label(row,d.label,7,1,w-90,23,11); local l=g:label(row,tostring(#v)..' selected',w-82,1,75,23,10,'muted'); l.TextXAlignment=Enum.TextXAlignment.Right
        local b=g:button(row,'',7,28,w-14,26,function() app:dropdown(d.flag,row) end,'input'); local bx=5
        for _,option in ipairs(v) do local bw=#option*5.6+10; if bx+bw>w-37 then break end; local c=g:frame(b,bx,4,bw,18,'hover',3); local l2=g:label(c,option,0,0,bw,18,10); l2.TextXAlignment=Enum.TextXAlignment.Center; bx=bx+bw+4 end
        if #v==0 then g:label(b,'Select options...',5,0,w-35,26,10,'muted') end; Icon.draw(g,b,'down',w-31,8,11)
    elseif t=='segment' or t=='radio' then
        local bw=math.min(math.floor(w*.65),#d.options*50); label(right-bw-labelX-5); local bg=g:frame(row,right-bw,cy-12,bw,24,'input',3); local sw=(bw-4)/#d.options
        for i,opt in ipairs(d.options) do g:button(bg,opt,2+(i-1)*sw,2,sw-2,20,function() set(opt) end,v==opt and 'hover' or nil,10) end
    elseif t=='number' or t=='text' then
        local bw=math.min(110,math.floor(w*.43)); label(right-bw-labelX-5); g:input(row,v,right-bw,cy-11,bw,22,function(text,box) set(text); if box.Parent then box.Text=tostring(app.store:get(d.flag)) end end)
    elseif t=='stepper' then
        label(right-75-labelX); local bg=g:frame(row,right-70,cy-12,70,24,'input',3); g:button(bg,'−',0,0,23,24,function() set(v-(d.step or 1)) end); local l=g:label(bg,tostring(v),23,0,24,24,10); l.TextXAlignment=Enum.TextXAlignment.Center; g:button(bg,'+',47,0,23,24,function() set(v+(d.step or 1)) end)
    elseif t=='range' or t=='dual' then
        local dual=t=='dual'; local values=dual and {v[1],v[2]} or {v}; local nw=dual and 87 or (d.unit and #d.unit>0 and 60 or 44); local small=w<205
        local lx=small and 7 or math.min(math.max(65,#d.label*5.7+10),math.floor(w*.43)); local rw=small and w-14 or math.max(12,w-lx-nw-17); local ry=small and 42 or cy
        g:label(row,d.label,7,0,small and w-nw-18 or lx-8,small and 25 or h,10.5)
        local rail=g:frame(row,lx,ry-3,rw,6,'rail',2); local fill=g:frame(rail,0,0,0,6,'fill',2); local handles={}; local boxes={}
        local function pct(a) return d.max==d.min and 0 or (a-d.min)/(d.max-d.min) end
        local function draw()
            local a=dual and pct(values[1]) or 0; local b=pct(values[#values]); fill.Position=UDim2.fromOffset(rw*a,0); fill.Size=UDim2.fromOffset(rw*(b-a),6)
            for i,n in ipairs(values) do handles[i].Position=UDim2.fromOffset(rw*pct(n)-2.5,-4); if boxes[i] then boxes[i].Text=tostring(n) end end
        end
        local function change(i,n)
            n=tonumber(n); if not n then draw(); return end; n=math.clamp(d.min+math.floor((n-d.min)/d.step+.5)*d.step,d.min,d.max)
            if dual then n=i==1 and math.min(n,values[2]) or math.max(n,values[1]) end; values[i]=n
            app:set(d.flag,dual and {values[1],values[2]} or values[1],'slider',true); draw()
        end
        for i=1,#values do handles[i]=g:frame(rail,0,-4,5,14,'accent',2); local bx=right-nw+(i-1)*43; boxes[i]=g:input(row,values[i],bx,small and 3 or cy-11,dual and 36 or nw-(d.unit and #d.unit>0 and 16 or 0),22,function(text) change(i,text) end); boxes[i].TextXAlignment=Enum.TextXAlignment.Right end
        if dual then g:label(row,'–',right-49,small and 3 or cy-11,8,22,10,'muted') elseif d.unit and #d.unit>0 then g:label(row,d.unit,right-15,small and 3 or cy-11,17,22,10,'muted') end
        draw(); local hit=g:button(row,'',lx-5,ry-12,rw+10,24,nil); hit.MouseEnter:Connect(function() hit.BackgroundTransparency=1 end)
        hit.InputBegan:Connect(function(input)
            if d.disabled or not app:isPointer(input) then return end
            local function point(pos) return d.min+math.clamp((pos.X-rail.AbsolutePosition.X)/math.max(1,rail.AbsoluteSize.X),0,1)*(d.max-d.min) end
            local n=point(input.Position); local idx=dual and (math.abs(n-values[1])<=math.abs(n-values[2]) and 1 or 2) or 1
            change(idx,n); app:drag(input,function(pos) if row.Parent then change(idx,point(pos)) end end)
        end)
    elseif t=='color' then
        label(right-35-labelX); local b=g:button(row,'',right-28,cy-10,28,21,function() app:colorEditor(d.flag,row) end); b.BackgroundTransparency=0; b.BackgroundColor3=Color3.fromHex(v); g:make('UIStroke',b,{Color=app.theme:get('muted'),Thickness=1}); b.MouseLeave:Connect(function() b.BackgroundTransparency=0; b.BackgroundColor3=Color3.fromHex(v) end)
    elseif t=='key' then local bw=math.min(math.max(60,#v.key*6+14),w*.6); label(right-bw-labelX-5); btn(v.key,bw,function() app:keyEditor(d.flag,row) end)
    elseif t=='paragraph' then
        g:label(row,d.label,9,4,w-18,20,11); local l=g:label(row,d.text or '',9,25,w-18,h-30,10,'muted'); l.TextWrapped=true; l.TextTruncate=Enum.TextTruncate.None; l.TextYAlignment=Enum.TextYAlignment.Top
    elseif t=='progress' then
        g:label(row,d.label,7,4,w-70,23,11); local l=g:label(row,tostring(v)..'%',w-62,4,55,23,10,'muted'); l.TextXAlignment=Enum.TextXAlignment.Right; local rail=g:frame(row,7,36,w-14,5,'hover',3); g:frame(rail,0,0,(w-14)*v/100,5,'accent',3)
    elseif t=='status' then
        g:frame(row,7,cy-3,6,6,'accent',3); labelX=19; label(w-95); local l=g:label(row,d.flag=='key_status' and app.keyStatus or 'Demo',w-74,0,67,h,10,'muted'); l.TextXAlignment=Enum.TextXAlignment.Right
    elseif t=='action' then
        local texts={run='Run',add='Add',remove='Remove',refresh='Refresh',apply='Apply',configs='Open',ui='Open'}; label(right-64-labelX); btn(texts[d.action] or 'Run',60,function() app:action(d) end)
    elseif t=='nested' then
        local bg=g:frame(row,5,4,w-10,24,'input',3); for i,n in ipairs({'General','Advanced'}) do g:button(bg,n,2+(i-1)*(w-14)/2,2,(w-14)/2-2,20,function() app.nested=n; app:render() end,app.nested==n and 'hover' or nil,10) end
        local child=app.store.defs[app.nested=='General' and 'input_feedback' or 'debug']; if child then g:label(row,child.label,8,29,w-45,30,10); toggle(child.value,right-30,36,function() app:set(child.flag,not child.value,'user') end) end
    else label() end
    row.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton2 and not d.disabled then app:context(d.flag,row) end end)
    for _,obj in ipairs(row:GetDescendants()) do if obj:IsA('GuiButton') or obj:IsA('TextBox') then obj.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton2 and not d.disabled then app:context(d.flag,row) end end) end end
    if d.disabled then for _,obj in ipairs(row:GetDescendants()) do if obj:IsA('GuiButton') then obj.Interactable=false elseif obj:IsA('TextBox') then obj.TextEditable=false end end; row.BackgroundTransparency=.45 end
    if d.tooltip then row.MouseEnter:Connect(function() app:tooltip(d.tooltip,row) end); row.MouseLeave:Connect(function() app:hideTooltip() end) end
    return h,row
end
return Rows
