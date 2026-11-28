local Store=require('Core/Store')
local Icon=require('Icons/Icon')
local Rows=require('Components/Rows')
local function offset(x,y) return UDim2.fromOffset(x,y) end
local Component={}
function Component.install(App)
function App:category(page) for _,c in ipairs(self.store.cats) do if Store.contains(c[3],page) then return c[1] end end; return '' end
function App:navigate(page)
    local valid=page=='Favorites'; for _,c in ipairs(self.store.cats) do if Store.contains(c[3],page) then valid=true end end; assert(valid,'Unknown page: '..tostring(page)); self.page=page; self.expanded=self:category(page); self:closePop(); self:closeSearch(); self.main.CanvasPosition=Vector2.new(0,0); self:render()
end
function App:renderNav()
    local g=self.g; local p=self.nav; local w=self.sideWidth-10; g:clear(p); local y=0; local collapsed=self.prefs.collapsed; local rh=self.prefs.touch and 40 or 32; local sh=self.prefs.touch and 36 or 27
    local function navbutton(name,icon,selected,callback,chevron)
        local b=g:button(p,'',0,y,w,rh,callback,selected and 'row' or nil); Icon.draw(g,b,icon,collapsed and (w-15)/2 or 9,(rh-15)/2,15,selected and 'text' or 'muted'); if not collapsed then g:label(b,name,33,0,w-49,rh,11,selected and 'text' or 'muted',selected); if chevron then Icon.draw(g,b,chevron,w-18,(rh-10)/2,10) end end; y=y+rh+3
    end
    navbutton('Favorites','star',self.page=='Favorites',function() self:navigate('Favorites') end)
    for _,c in ipairs(self.store.cats) do local open=self.expanded==c[1]; navbutton(c[1],c[2],open,function() self:closePop(); if self.prefs.collapsed then self.prefs.collapsed=false; self.expanded=c[1]; self:layout(); self:render() else self.expanded=self.expanded==c[1] and '' or c[1]; self:renderNav() end end,open and 'down' or 'right'); if open and not collapsed then local bg=g:frame(p,0,y-3,w,#c[3]*sh+8,'main',4); for i,name in ipairs(c[3]) do local b=g:button(bg,'',5,3+(i-1)*sh,w-10,sh,function() self:navigate(name) end,self.page==name and 'selected' or nil); if self.page==name then g:frame(b,8,sh/2-2,4,4,'text',2); g:frame(b,15,sh/2-2,4,4,'muted',2) end; g:label(b,name,26,0,w-38,sh,11,self.page==name and 'text' or 'muted') end; y=y+#c[3]*sh+8 end end
    p.CanvasSize=offset(0,y); g:clear(self.profile); local avatar=g:frame(self.profile,collapsed and (self.sideWidth-29)/2 or 12,13,29,29,'hover',15); Icon.draw(g,avatar,'user',7,7,15); if not collapsed then local user=self.options.username or 'Username'; g:label(self.profile,self.options.plan or 'Status / Plan',49,4,self.sideWidth-52,15,9,'muted'); g:label(self.profile,user,49,19,self.sideWidth-52,16,12); g:label(self.profile,self.options.userId or 'User ID',49,35,self.sideWidth-52,15,9,'muted') end
end
end
return Component
