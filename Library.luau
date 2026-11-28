local App=require('Core/App')
local Schema=require('Demo/Schema')
local Library={Version='18.0-luau',Name='Lunyx — The Bench'}
function Library.mount(options)
    options=options or {}; local player=game:GetService('Players').LocalPlayer; assert(player,'Lunyx must run on a Roblox client')
    local parent=options.parent or player:WaitForChild('PlayerGui'); local app=App.new(parent,options.schema or Schema,options)
    local api={}
    function api.get(flag) return app.store:get(flag) end
    function api.set(flag,value,opts) opts=opts or {}; if opts.silent then local v=app.store:set(flag,value,opts); app:autosave(); app:render(); return v end; return app:set(flag,value,opts.source or 'api') end
    function api.add(spec) local f=app.store:add(spec); app:render(); app:autosave(); return f end
    function api.remove(flag) local ok=app.store:remove(flag); app:render(); app:autosave(); return ok end
    function api.on(flag,fn) return app.store:on(flag,fn) end
    function api.refresh(flag,options) local v=app.store:refresh(flag,options); app:render(); return v end
    function api.visible(flag,v) app.store.defs[flag].hidden=not v; app:render() end
    function api.disabled(flag,v) app.store.defs[flag].disabled=not not v; app:render() end
    function api.reset(flag) return app:set(flag,app.store.defs[flag].default,'reset') end
    function api.snapshot() return app.store:snapshot() end
    function api.restore(s) app.store:restore(s); app:render(); app:autosave() end
    function api.notify(text) app:notify(text) end
    function api.save() return app:save() end
    function api.load() return app:load() end
    function api.flags() local a={}; for i,v in ipairs(app.store.order) do a[i]=v end; return a end
    function api.navigate(page) app:navigate(page) end
    function api.theme(name) app.theme:apply(name) end
    function api.show(v) app:hide(v==false) end
    function api.destroy() app:destroy() end
    return api
end
return Library
