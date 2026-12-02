-- Temporary expedition consumable; grants and speed changes are server-owned.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local ServerStorage=game:GetService("ServerStorage")
local Shots={};Shots.__index=Shots
local function toolId(t)return t:IsA("Tool")and t:GetAttribute("EnergyShotId")end
function Shots:ClearEffect(player)
 player:SetAttribute("EnergyShotUntil",nil)
end
function Shots:Valid(player)
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 return player.Parent==Players and self.Context.IsActive(player)and not self.Context.IsBusy()and h and h.Health>0 and r
  and not player:GetAttribute("RescueState")and not player:GetAttribute("BossGrabbedBy")
  and not player:GetAttribute("CarryingPlayerUserId")and(player:GetAttribute("SpawnTransitionUntil")or 0)<=workspace:GetServerTimeNow()
end
function Shots:MakeTool(id)
 local template=ServerStorage:FindFirstChild("EnergyShotTemplate");if not template then return end
 local tool=Instance.new("Tool");tool.Name="Energy Shot";tool.ToolTip="Use: +40% speed for 10 seconds. Single use; does not stack."
 tool.CanBeDropped=false;tool:SetAttribute("EnergyShotId",id)
 local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(.3,.3,.3);handle.Transparency=1;handle.CanCollide=false;handle.CanTouch=false;handle.CanQuery=false;handle.Massless=true;handle.Parent=tool
 local visual=template:Clone();visual.Name="Syringe";visual:PivotTo(CFrame.identity);visual.Parent=tool
 for _,p in ipairs(visual:GetDescendants())do if p:IsA("BasePart")then
  p.Anchored=false;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true
  local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=p;weld.Parent=p
 end end
 tool.Grip=CFrame.new(0,-.15,0)
 tool.Activated:Connect(function()local p=Players:GetPlayerFromCharacter(tool.Parent);if p then self:Use(p,tool)end end)
 return tool
end
function Shots:SyncTools(player)
 local d=self.Context.GetData(player);local bag=player:FindFirstChildOfClass("Backpack");if not d or not bag then return end
 local wanted={};for _,id in ipairs(d.energyShots or{})do wanted[id]=true end
 local seen={}
 for _,container in pairs({player.Character,bag,player:FindFirstChild("StarterGear")})do
  for _,t in ipairs(container:GetChildren())do local id=toolId(t);if id then
   if container.Name=="StarterGear"or not wanted[id]or seen[id]then t:Destroy()else seen[id]=true end
  end end
 end
 for id in pairs(wanted)do if not seen[id]then local t=self:MakeTool(id);if t then t.Parent=bag end end end
end
function Shots:Purchase(player)
 if not self:Valid(player)or not self.Context.InTruck(player)then return false end
 local d=self.Context.GetData(player);local bag=player:FindFirstChildOfClass("Backpack")
 if not d or not bag or self.Context.InventoryCount(d)>=self.Config.MaxInventoryItems or(d.banked or 0)<self.Settings.Price then return false end
 local id=Http:GenerateGUID(false);local tool=self:MakeTool(id);if not tool then return false end
 d.energyShots=d.energyShots or{};table.insert(d.energyShots,id);d.banked-=self.Settings.Price;tool.Parent=bag
 self.Context.Notify(player,"Energy Shot purchased for this expedition.");return true
end
function Shots:Use(player,tool)
 if not self:Valid(player)or tool.Parent~=player.Character then return false end
 local d=self.Context.GetData(player);local id=toolId(tool);if not d or not id then return false end
 local now=workspace:GetServerTimeNow()
 if(player:GetAttribute("EnergyShotUntil")or 0)>now then self.Context.Notify(player,"Energy Shot is already active. This shot was not consumed.");return false end
 local index=table.find(d.energyShots or{},id);if not index then return false end
 table.remove(d.energyShots,index)
 player:SetAttribute("EnergyShotUntil",now+self.Settings.Duration)
 tool:Destroy();self:SyncTools(player)
 self.Context.Notify(player,"Energy Shot! +40% speed for 10 seconds.")
 return true
end
function Shots:MovementMultiplier(player,now)
 local deadline=player:GetAttribute("EnergyShotUntil")
 if not deadline then return 1 end
 if not self.Context.IsActive(player)or deadline<=now then self:ClearEffect(player);return 1 end
 return self.Settings.SpeedMultiplier
end
function Shots:Reset(player)
 local d=self.Context.GetData(player);if d then d.energyShots={}end
 self:ClearEffect(player);self:SyncTools(player)
end
function Shots:DropEquipped(player, knockedLoose)
 if not self:Valid(player)then return false end
 local d=self.Context.GetData(player);local c=player.Character;local t=c:FindFirstChildOfClass("Tool");local id=t and toolId(t)
 local index=id and table.find(d.energyShots or{},id);if not index then return false end
 local now=os.clock();if not knockedLoose and now-(self.LastDrop[player]or-math.huge)<.4 then return false end
 local world=self.Context.World();local root=c.HumanoidRootPart
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances={c};ray.RespectCanCollide=true
 local forward=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z);if forward.Magnitude<.01 then return false end
 local point=root.Position+forward.Unit*3;local wall=workspace:Raycast(root.Position,point-root.Position,ray)
 if wall then point=root.Position+forward.Unit*math.max(0,wall.Distance-.8)end
 if knockedLoose then point = root.Position end
 local ground=workspace:Raycast(point+Vector3.new(0,1,0),Vector3.new(0,-12,0),ray);if not ground or ground.Normal.Y<.5 then return false end
 local visual=ServerStorage.EnergyShotTemplate:Clone();visual.Name="DroppedEnergyShot"
 local box,size=visual:GetBoundingBox();local target=ground.Position+Vector3.new(0,size.Y/2+.03,0)
 visual:PivotTo(visual:GetPivot()+target-box.Position)
 local anchor=visual:FindFirstChildWhichIsA("BasePart",true);local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Take Energy Shot";prompt.ObjectText="+40% speed / 10 seconds";prompt.HoldDuration=.2;prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=false;prompt.Parent=anchor
 local taken=false
 prompt.Triggered:Connect(function(p)
  local rd=self.Context.GetData(p);local pr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if taken or not visual.Parent or self.Context.World()~=world or not self:Valid(p)or not rd or not pr or(pr.Position-target).Magnitude>10 then return end
  if self.Context.InventoryCount(rd)>=self.Config.MaxInventoryItems then self.Context.Notify(p,"Your bag is full.");return end
  taken=true;rd.energyShots=rd.energyShots or{};table.insert(rd.energyShots,id);visual:Destroy();self:SyncTools(p);self.Context.Notify(p,"Energy Shot collected.")
 end)
 self.LastDrop[player]=now;table.remove(d.energyShots,index);t:Destroy();visual.Parent=world;self:SyncTools(player);self.Context.Notify(player,"Energy Shot dropped.");return true
end
function Shots.new(config,context)
 local self=setmetatable({Config=config,Settings=config.EnergyShot,Context=context,LastDrop={}},Shots)
 local function connect(p)p.CharacterRemoving:Connect(function()self:ClearEffect(p)end)end
 for _,p in ipairs(Players:GetPlayers())do connect(p)end
 Players.PlayerAdded:Connect(connect);Players.PlayerRemoving:Connect(function(p)self.LastDrop[p]=nil end)
 return self
end
return Shots

