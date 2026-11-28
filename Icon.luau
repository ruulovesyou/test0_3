local Paths=require('Icons/Paths')
local Icon={}
function Icon.draw(g,parent,name,x,y,size,token)
    local root=g:frame(parent,x,y,size,size); root.Name='Icon_'..name
    for _,v in ipairs(Paths[name] or Paths.settings) do
        local x1,y1,x2,y2=v[1]*size/24,v[2]*size/24,v[3]*size/24,v[4]*size/24
        local dx,dy=x2-x1,y2-y1; local length=math.sqrt(dx*dx+dy*dy)
        local line=g:frame(root,0,0,0,0,token or 'muted',1); line.AnchorPoint=Vector2.new(0.5,0.5); line.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2); line.Size=UDim2.fromOffset(length+0.7,math.max(1,size*1.5/24)); line.Rotation=math.deg(math.atan2(dy,dx))
    end
    return root
end
return Icon
