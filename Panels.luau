local Store=require('Core/Store')
local Icon=require('Icons/Icon')
local Rows=require('Components/Rows')
local function offset(x,y) return UDim2.fromOffset(x,y) end
local Component={}
function Component.install(App)
function App:render()
    if self.dead then return end; self:renderNav(); local g=self.g; local main=self.main; local canvas=main.CanvasPosition; g:clear(main); self.rowMap={}
    local width=math.max(1,self.width-18-self.sideWidth-18-3); local cols=width<=490 and 1 or 2; local cw=(width-(cols-1)*9)/cols; local heights={0,0}; local groups={}
    if self.page=='Favorites' then groups={{'Favorites','Favorites'}} else for _,group in ipairs(self.store.groups) do if (self.page=='General' and Store.contains({'Configuration','Additional features','Preferences','Information'},group[1])) or (self.page~='General' and group[2]==self.page) then table.insert(groups,group) end end end
    local count=0; for _,group in ipairs(groups) do local ds={}; for _,flag in ipairs(self.store.order) do local d=self.store.defs[flag]; if not d.internal and self.store:allowed(d) and ((self.page=='Favorites' and self.store.pins[flag]) or (self.page~='Favorites' and d.group==group[1])) then table.insert(ds,d) end end
        if #ds>0 then count=count+1; local col=(count-1)%cols+1; local x=(col-1)*(cw+9); local y=heights[col]; local panel=g:frame(main,x,y,cw,35,'panel',5); panel.Name=group[1]; local header=g:button(panel,'',8,5,cw-16,27,function() self.folds[group[1]]=not self.folds[group[1]]; self:closePop(); self:render() end); g:label(header,group[1],4,0,cw-45,27,11.5,nil,true); Icon.draw(g,header,self.folds[group[1]] and 'right' or 'down',cw-32,8,12)
            local py=35; if not self.folds[group[1]] then for _,d in ipairs(ds) do local rh,row=Rows.mount(self,panel,d,8,py,cw-16); self.rowMap[d.flag]=row; py=py+rh+5 end end; local ph=py+3; panel.Size=offset(cw,ph); heights[col]=y+ph+9
        end end
    if count==0 then g:label(main,self.page=='Favorites' and 'No pinned features.' or 'No controls.',9,0,width-18,30,11,'muted') end
    main.CanvasSize=offset(0,math.max(heights[1],heights[2])); main.CanvasPosition=canvas
end
end
return Component
