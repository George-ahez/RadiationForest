-- A small replicated halo plus soft particles; one colour at a time, no stat effect.
local Catalog=require(script.Parent.PetAuraCatalog)
local Aura={}
function Aura.Apply(model,id)
 local old=model:FindFirstChild("PetAuraEffects");if old then old:Destroy()end
 model:SetAttribute("PetAura",Catalog.Items[id]and id or nil)
 local item=Catalog.Items[id];if not item then return end
 local frame,size=model:GetBoundingBox()
 local folder=Instance.new("Folder");folder.Name="PetAuraEffects";folder.Parent=model
 local function part(name,cf,scale,alpha)
  local p=Instance.new("Part");p.Name=name;p.Shape=Enum.PartType.Ball;p.Size=Vector3.one*scale;p.CFrame=cf
  p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
  p.Color=item.Color;p.Material=Enum.Material.Neon;p.Transparency=alpha;p.Parent=folder;return p
 end
 local center=part("AuraCenter",frame,.15,1)
 local radius=math.max(size.X,size.Z)*.5+.12
 for i=1,10 do local angle=i*math.pi*.2
  part("Halo",frame*CFrame.new(math.cos(angle)*radius,-size.Y*.34,math.sin(angle)*radius),.11,.3)
 end
 local attachment=Instance.new("Attachment");attachment.Parent=center
 local emitter=Instance.new("ParticleEmitter");emitter.Name="SoftAura";emitter.Texture="rbxasset://textures/particles/sparkles_main.dds"
 emitter.Color=ColorSequence.new(item.Color);emitter.LightEmission=.8;emitter.LightInfluence=0;emitter.Rate=6
 emitter.Lifetime=NumberRange.new(.65,1.1);emitter.Speed=NumberRange.new(.25,.6);emitter.SpreadAngle=Vector2.new(180,180)
 emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(1,0)})
 emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(1,1)})
 emitter.Parent=attachment
 local light=Instance.new("PointLight");light.Color=item.Color;light.Brightness=.4;light.Range=5;light.Shadows=false;light.Parent=center
 local outline=Instance.new("Highlight");outline.Adornee=model;outline.FillColor=item.Color;outline.FillTransparency=.94
 outline.OutlineColor=item.Color;outline.OutlineTransparency=.65;outline.DepthMode=Enum.HighlightDepthMode.Occluded;outline.Parent=folder
 return folder
end
return Aura
