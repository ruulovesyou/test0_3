local Store=require('Core/Store')
local Icon=require('Icons/Icon')
local Rows=require('Components/Rows')
local function offset(x,y) return UDim2.fromOffset(x,y) end
local Component={}
function Component.install(App)
function App:closeSearch() if self.searchPop then self.searchPop:Destroy(); self.searchPop=nil end; self.searchResults=nil end
function App:paintSearch()
    if self.dead then return end; self:closeSearch(); local q=self.search.Text:lower():match('^%s*(.-)%s*$'); local items={}
    if q=='' then items=self.recent or {} else
        local function add(label,page,flag) if (label..' '..page..' '..self:category(page)):lower():find(q,1,true) and #items<12 then table.insert(items,{label=label,page=page,flag=flag}) end end
        for _,flag in ipairs(self.store.order) do local d=self.store.defs[flag]; if not d.internal and self.store:allowed(d) then for _,group in ipairs(self.store.groups) do if group[1]==d.group then add(d.label,group[2],flag); break end end end end
        for _,c in ipairs(self.store.cats) do for _,p in ipairs(c[3]) do add(p,p) end end
    end
    if q=='' and #items==0 then return end; self.searchResults=items; self.searchIndex=1; local g=self.g; local w=math.min(340,math.max(120,self.width-self.sideWidth-50)); local h=math.min(250,math.max(32,#items*29+8)); local p=g:frame(self.window,self.sideWidth+45,40,w,h,'pop',4); p.ZIndex=35; self.searchPop=p; local list=g:scroll(p,4,4,w-8,h-8); self.searchButtons={}
    for i,item in ipairs(items) do local b=g:button(list,'',0,(i-1)*29,w-12,28,function() self:chooseSearch(i) end,i==1 and 'hover' or nil); self.searchButtons[i]=b; Icon.draw(g,b,'search',5,6,15); g:label(b,item.label,26,0,w-140,28,11); local l=g:label(b,self:category(item.page)..' / '..item.page,w-134,0,116,28,9,'muted'); l.TextXAlignment=Enum.TextXAlignment.Right end; if #items==0 then g:label(list,'No results.',5,0,w-20,28,11,'muted') end; list.CanvasSize=offset(0,#items*29)
end
function App:chooseSearch(i)
    local item=self.searchResults and self.searchResults[i]; if not item then return end; self.recent=self.recent or {}; for j=#self.recent,1,-1 do if self.recent[j].flag==item.flag and self.recent[j].page==item.page then table.remove(self.recent,j) end end; table.insert(self.recent,1,item); if #self.recent>5 then table.remove(self.recent) end
    if item.flag then self.folds[self.store.defs[item.flag].group]=nil end; self.suppressSearch=true; self.search.Text=''; self.search:ReleaseFocus(); self.suppressSearch=false; self:navigate(item.page); local row=self.rowMap[item.flag]; if row then local stroke=self.g:make('UIStroke',row,{Color=self.theme:get('muted'),Thickness=1}); task.delay(1.3,function() if stroke.Parent then stroke:Destroy() end end); self.main.CanvasPosition=Vector2.new(0,math.max(0,(row.AbsolutePosition.Y-self.main.AbsolutePosition.Y)/self.scale.Scale-10)) end
end
end
return Component
