-- Cosmetic random park visitor. Park play sessions and their XP interaction are retired.
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local Tags=game:GetService("CollectionService")
local Buddy={}
function Buddy.Build(grass,settings,rng)
 if not grass or not grass.Parent then return end
 local previews=RS:FindFirstChild("CollectionPreviews")
 local catalog=require(RS.Shared.PetCatalog)
 local choices={}
 for id,info in pairs(catalog)do
  local source=previews and previews:FindFirstChild(info.PreviewKind or "")
  if source and source:IsA("Model")then table.insert(choices,{id=id,info=info,source=source})end
 end
 table.sort(choices,function(a,b)return a.id<b.id end)
 if #choices==0 then warn("[PetParkBuddy] No pet previews available.");return end
 local choice=choices[(rng or Random.new()):NextInteger(1,#choices)]
 local previous=grass.Parent:FindFirstChild("ParkBuddy")
 if previous and previous:GetAttribute("ParkBuddyNPC")then previous:Destroy()end
 local model=choice.source:Clone();model.Name="ParkBuddy"
 for _,tag in Tags:GetTags(model)do Tags:RemoveTag(model,tag)end
 for _,x in model:GetDescendants()do
  if x:IsA("LuaSourceContainer")or x:IsA("Humanoid")or x:IsA("AnimationController")
   or x:IsA("Animator")or x:IsA("JointInstance")or x:IsA("Constraint")or x:IsA("ProximityPrompt")then x:Destroy()
  elseif x:IsA("BasePart")then
   x.Anchored=true;x.CanCollide=false;x.CanTouch=false;x.CanQuery=false;x.Massless=true;x.CastShadow=false
  end
 end
 local root=model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true)
 if not root then model:Destroy();return end
 model.PrimaryPart=root
 local _,size=model:GetBoundingBox();model:ScaleTo(model:GetScale()*2.5/math.max(size.Y,.1))
 local box,scaled=model:GetBoundingBox();model:PivotTo(model:GetPivot()-box.Position)
 model:SetAttribute("ParkBuddyNPC",true);model:SetAttribute("DisplayOnly",true)
 model:SetAttribute("VisitorSpeciesId",choice.id);model:SetAttribute("PlayInteractionEnabled",false)
 model:SetAttribute("OwnerUserId",nil);model:SetAttribute("PetId",nil);model:SetAttribute("PetCompanion",nil)
 model.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
 local pivot=model:GetPivot()
 local center=grass.CFrame:PointToWorldSpace(Vector3.new(0,grass.Size.Y*.5+scaled.Y*.5+.03,0))
 model:PivotTo(CFrame.new(center)*pivot)
 local tag=Instance.new("BillboardGui");tag.Name="ParkBuddyName";tag.Size=UDim2.fromOffset(230,58)
 tag.StudsOffsetWorldSpace=Vector3.new(0,2.4,0);tag.MaxDistance=45;tag.AlwaysOnTop=false;tag.Parent=root
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1
 text.Font=Enum.Font.GothamBold;text.TextSize=14;text.TextWrapped=true;text.TextColor3=Color3.fromRGB(255,239,163)
 text.TextStrokeTransparency=.4;text.Text="PARK VISITOR\n"..(choice.info.DisplayName or choice.info.Name or choice.id);text.Parent=tag
 model.Parent=grass.Parent
 return model,pivot,center
end
function Buddy.Start(_inventory,context)
 local settings=require(RS.Shared.PetProgression).ParkPlay
 local service={Context=context,Settings=settings}
 function service:Ensure()
  local grass=self.Context.Park()
  if self.Model and self.Model.Parent and grass==self.Grass then return end
  if self.Model then self.Model:Destroy()end
  self.Model,self.Pivot,self.Center=nil,nil,nil;self.Grass=grass
  if not grass or settings.Enabled==false then return end
  self.Model,self.Pivot,self.Center=Buddy.Build(grass,settings)
 end
 function service:Update(now)
  if not self.Model or not self.Model.Parent or self.Model:GetAttribute("HeadbuttSparring")==true then return end
  local cf=CFrame.new(self.Center+Vector3.new(0,math.sin(now*2)*.04,0))*CFrame.Angles(0,math.sin(now*.35)*.18,0)
  self.Model:PivotTo(self.Model:GetPivot():Lerp(cf*self.Pivot,.25))
 end
 -- Compatibility guard: older callers cannot restart the removed play session or award XP.
 function service:Begin()return false end
 Buddy.Active=service
 local elapsed,scan=0,0
 service.Connection=RunService.Heartbeat:Connect(function(dt)
  elapsed+=dt;scan+=dt
  if scan>=1 then scan=0;service:Ensure()end
  if elapsed<.1 then return end;elapsed=0
  service:Update(workspace:GetServerTimeNow())
 end)
 return service
end
return Buddy
