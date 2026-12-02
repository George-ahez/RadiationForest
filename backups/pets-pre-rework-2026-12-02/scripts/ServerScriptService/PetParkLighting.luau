local M={}
function M.Build(park,offset)
 local old=park:FindFirstChild("GardenLighting")if old then old:Destroy()end
 local group=Instance.new("Folder")group.Name="GardenLighting"group.Parent=park
 local warm=Color3.fromRGB(243,224,191)
 for _,o in ipairs(park:GetDescendants())do if o.Name=="GardenLantern"and o:IsA("BasePart")then o.Color=warm o.Material=Enum.Material.SmoothPlastic local l=o:FindFirstChildOfClass("PointLight")if l then l.Color=warm l.Brightness=1.28 l.Range=24 l.Shadows=false end end end
 local function part(name,size,at,color)
  local p=Instance.new("Part")p.Name=name p.Size=size p.Position=offset+at p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Color=color p.Material=Enum.Material.Metal p.Parent=group return p
 end
 for _,at in ipairs({Vector3.new(-26,0,16),Vector3.new(26,0,16),Vector3.new(-10,0,0),Vector3.new(10,0,0)})do
  part("GardenLampPost",Vector3.new(.22,8,.22),at+Vector3.new(0,4,0),Color3.fromRGB(48,68,62))
  local bulb=part("GardenLamp",Vector3.new(1.3,.3,1.3),at+Vector3.new(0,8,0),warm)bulb.Material=Enum.Material.SmoothPlastic
  part("LampShade",Vector3.new(1.65,.18,1.65),at+Vector3.new(0,8.3,0),Color3.fromRGB(48,68,62))
  local light=Instance.new("PointLight")light.Color=warm light.Brightness=1.36 light.Range=24 light.Shadows=false light.Parent=bulb
 end
 park:SetAttribute("LightingVersion","WarmGardenV2")return group
end
return M