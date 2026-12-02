-- Two consenting owners queue their equipped pets. All validation and XP stay on the server.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local Pose=require(RS.Shared:WaitForChild("PetHeadbuttPose"))
local Sparring={};Sparring.__index=Sparring
local function attr(p,k,v)if p.Parent==Players then p:SetAttribute(k,v)end end
local function clock()return workspace:GetServerTimeNow()end
function Sparring.new(settings,inventory,context,follower)
 return setmetatable({Settings=settings,Inventory=inventory,Context=context,Follower=follower,Queue={},Waiting={},ReadyAt={},LastRequest={}},Sparring)
end
function Sparring:Say(p,message)
 if self.Feedback and p.Parent==Players then self.Feedback:FireClient(p,message)end
end
function Sparring:Eligibility(p)
 if self.Settings.Enabled==false or p.Parent~=Players or not self.Context.CanUseLobby(p)or self.Inventory.IsBusy(p)then return end
 local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 or root.Anchored or h.PlatformStand
  or p:GetAttribute("RescueState")or p:GetAttribute("BossGrabbedBy")or p:GetAttribute("PetCarryingPlayerUserId")
  or(p:GetAttribute("SpawnTransitionUntil")or 0)>clock()or(p:GetAttribute("PettingUntil")or 0)>clock()then return end
 local grass=self.Context.Park();if not grass or not grass.Parent then return end
 local q=grass.CFrame:PointToObjectSpace(root.Position)
 if math.abs(q.X)>grass.Size.X*.5 or math.abs(q.Z)>grass.Size.Z*.5 or q.Y<.5 or q.Y>9 then return end
 local id=self.Inventory.EquippedPetId(p);local pet=self.Follower.GetVisual(p)
 if not id or not pet or pet:GetAttribute("PetId")~=id or pet:GetAttribute("OwnerUserId")~=p.UserId then return end
 return{id=id,character=c,root=root,model=pet,grass=grass}
end
function Sparring:Center(grass)
 return grass.CFrame:PointToWorldSpace(Vector3.new(0,grass.Size.Y*.5+2.3,10))
end
function Sparring:Visitor()
 local grass=self.Context.Park()
 local model=grass and grass.Parent and grass.Parent:FindFirstChild("ParkBuddy")
 if model and model:GetAttribute("ParkBuddyNPC")==true and model.PrimaryPart then return model,grass end
end
function Sparring:EntryValid(e,round)
 if e.npc then
  local visitor,grass=self:Visitor()
  return visitor==e.model and grass==round.grass
 end
 local valid=self:Eligibility(e.player)
 return valid~=nil and valid.id==e.id and valid.model==e.model and valid.character==e.character
  and valid.grass==round.grass and(valid.root.Position-round.center).Magnitude<=self.Settings.StayDistance
end
function Sparring:JoinVisitor(p,now)
 now=now or clock()
 if now-(self.LastRequest[p]or -math.huge)<.4 then return false end;self.LastRequest[p]=now
 if self.Round then self:Say(p,"The sparring area is busy. Try again when the pets finish.");return false end
 local e=self:Eligibility(p)
 if not e then self:Say(p,"Bring your equipped pet into the park to spar.");return false end
 if(self.ReadyAt[p]or 0)>now then
  self:Say(p,("Your pet can spar again in %ds."):format(math.ceil(self.ReadyAt[p]-now)));return false
 end
 local visitor,grass=self:Visitor()
 if not visitor or grass~=e.grass or visitor:GetAttribute("HeadbuttSparring")then return false end
 local box,size=visitor:GetBoundingBox()
 if(e.root.Position-box.Position).Magnitude>12 then self:Say(p,"Move closer to the park pet.");return false end
 local rays=RaycastParams.new();rays.FilterType=Enum.RaycastFilterType.Exclude
 rays.FilterDescendantsInstances={e.character,e.model,visitor};rays.RespectCanCollide=true
 if workspace:Raycast(e.root.Position,box.Position-e.root.Position,rays)then return false end
 if self.Waiting[p]then self:Leave(p)end
 e.player=p
 local center=self:Center(grass);local token={}
 local _,ownSize=e.model:GetBoundingBox()
 local npc={npc=true,model=visitor,grass=grass,returnPivot=visitor:GetPivot(),
  offset=self.Buddy and self.Buddy.Model==visitor and self.Buddy.Pivot or CFrame.new(box.Position):ToObjectSpace(visitor:GetPivot())}
 local round={entries={e,npc},token=token,center=center,elapsed=0,grass=grass,depthA=ownSize.Z,depthB=size.Z,visitor=true}
 local frame=Pose.Frame(center,1,0,round.depthA,round.depthB)
 if not self.Follower.BeginParkPlay(p,e.id,token,frame,now+self.Settings.Duration+4)then
  self:Say(p,"Your pet is busy. Try again shortly.");return false
 end
 npc.frame=visitor:GetPivot()*npc.offset:Inverse()
 visitor:SetAttribute("HeadbuttSparring",true)
 if self.VisitorPrompt then self.VisitorPrompt.Enabled=false end
 e.model:SetAttribute("HeadbuttSparring",true)
 attr(p,"PetSparringOpponentKind","Visitor");attr(p,"PetSparringUntil",now+self.Settings.Duration)
 self:Say(p,"Headbutting with the park pet! Finish the round to earn XP.")
 self.Round=round
 return true
end
function Sparring:EnsureVisitorPrompt()
 local visitor=self:Visitor()
 if visitor==self.VisitorModel and self.VisitorPrompt and self.VisitorPrompt.Parent then return end
 if self.VisitorPrompt then self.VisitorPrompt:Destroy()end
 self.VisitorModel=visitor;self.VisitorPrompt=nil
 if not visitor then return end
 local prompt=Instance.new("ProximityPrompt");prompt.Name="SparWithParkPet"
 prompt.ActionText="Headbutt with park pet";prompt.ObjectText="Solo sparring • +3 XP for your pet"
 prompt.HoldDuration=.3;prompt.MaxActivationDistance=10;prompt.RequiresLineOfSight=false
 prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
 prompt.Enabled=not(visitor:GetAttribute("HeadbuttSparring")==true);prompt.Parent=visitor.PrimaryPart
 prompt.Triggered:Connect(function(p)self:JoinVisitor(p)end)
 self.VisitorPrompt=prompt
end
function Sparring:Leave(p,message)
 if self.Round then
  for _,entry in self.Round.entries do if entry.player==p then self:Finish(false,message or "Sparring ended early.");return end end
 end
 local wasWaiting=self.Waiting[p]~=nil
 self.Waiting[p]=nil
 for i=#self.Queue,1,-1 do if self.Queue[i]==p then table.remove(self.Queue,i)end end
 if wasWaiting then attr(p,"PetSparringQueued",nil);self:Say(p,message or "You left the sparring queue.")end
end
function Sparring:Join(p,now)
 now=now or clock()
 if now-(self.LastRequest[p]or -math.huge)<.4 then return false end;self.LastRequest[p]=now
 if self.Waiting[p]then self:Leave(p);return false end
 if self.Round then for _,e in self.Round.entries do if e.player==p then self:Leave(p);return false end end end
 local e=self:Eligibility(p)
 if not e then self:Say(p,"Bring an equipped pet into the park to spar.");return false end
 if(self.ReadyAt[p]or 0)>now then self:Say(p,("Your pet can spar again in %ds."):format(math.ceil(self.ReadyAt[p]-now)));return false end
 local center=self:Center(e.grass)
 if(e.root.Position-center).Magnitude>self.Settings.JoinDistance then self:Say(p,"Move closer to the sparring pads.");return false end
 local rays=RaycastParams.new();rays.FilterType=Enum.RaycastFilterType.Exclude
 rays.FilterDescendantsInstances={e.character,e.model};rays.RespectCanCollide=true
 if workspace:Raycast(e.root.Position,center-e.root.Position,rays)then return false end
 e.player=p;e.queuedAt=now
 self.Waiting[p]=e;table.insert(self.Queue,p);attr(p,"PetSparringQueued",true)
 self:Say(p,"Waiting for another player's pet. Both pets earn XP when the headbutts finish.")
 self:Match(now)
 return true
end
function Sparring:Match(now)
 if self.Round then return end
 while #self.Queue>=2 do
  local first=self.Queue[1];local second=self.Queue[2]
  local a,b=self.Waiting[first],self.Waiting[second]
  local va,vb=self:Eligibility(first),self:Eligibility(second)
  if not a or not va or a.id~=va.id or a.model~=va.model then self:Leave(first);continue end
  if not b or not vb or b.id~=vb.id or b.model~=vb.model then self:Leave(second);continue end
  if a.grass~=b.grass then self:Leave(second);continue end
  local center=self:Center(a.grass);local token={}
  local _,sa=a.model:GetBoundingBox();local _,sb=b.model:GetBoundingBox()
  local round={entries={a,b},token=token,center=center,elapsed=0,grass=a.grass,depthA=sa.Z,depthB=sb.Z}
  local accepted={}
  for slot,e in round.entries do
   local frame=Pose.Frame(center,slot,0,round.depthA,round.depthB)
   if not self.Follower.BeginParkPlay(e.player,e.id,token,frame,now+self.Settings.Duration+4)then break end
   table.insert(accepted,e)
  end
  if #accepted~=2 then
   for _,e in accepted do self.Follower.EndParkPlay(e.player,token)end
   self:Leave(first,"A pet became busy. Join sparring again.");self:Leave(second,"A pet became busy. Join sparring again.");return
  end
  table.remove(self.Queue,1);table.remove(self.Queue,1)
  for _,e in round.entries do
   self.Waiting[e.player]=nil;attr(e.player,"PetSparringQueued",nil)
   attr(e.player,"PetSparringOpponentKind","Player")
   attr(e.player,"PetSparringUntil",now+self.Settings.Duration)
   e.model:SetAttribute("HeadbuttSparring",true)
   self:Say(e.player,"Headbutt sparring! Stay in the park until both pets finish.")
  end
  self.Round=round;return
 end
end
function Sparring:Finish(completed,message)
 local round=self.Round;if not round then return false end
 -- Consume the round before publishing rewards: duplicate completion cannot award twice.
 self.Round=nil
 local now=clock()
 completed=completed and round.elapsed>=self.Settings.Duration
 if completed then
  for _,e in round.entries do
   if not self:EntryValid(e,round)then completed=false;break end
  end
 end
 for _,e in round.entries do
  e.model:SetAttribute("HeadbuttSparring",nil)
  if e.npc then
   if e.model.Parent and not(self.Buddy and self.Buddy.Model==e.model)then e.model:PivotTo(e.returnPivot)end
  else
   self.Follower.EndParkPlay(e.player,round.token)
   attr(e.player,"PetSparringUntil",nil);attr(e.player,"PetSparringOpponentKind",nil)
   self.ReadyAt[e.player]=now+(completed and self.Settings.Cooldown or 3)
   attr(e.player,"PetSparringReadyAt",self.ReadyAt[e.player])
  end
 end
 if self.VisitorPrompt and self.VisitorPrompt.Parent then self.VisitorPrompt.Enabled=true end
 for _,e in round.entries do
  if e.npc then continue end
  if completed then
   local granted=self.Inventory.RecordPetXP(e.player,self.Settings.XP,"Pet park headbutts")
   self:Say(e.player,granted and "Headbutts complete! Your pet earned XP."or "Headbutts complete! Your pet is already at its XP limit.")
  else self:Say(e.player,message or "Sparring ended early. Finish the round together to earn XP.")end
 end
 return completed
end
function Sparring:Update(now,dt)
 for i=#self.Queue,1,-1 do
  local p=self.Queue[i];local e=self.Waiting[p];local v=self:Eligibility(p)
  if not e or not v or v.id~=e.id or v.model~=e.model or v.character~=e.character
   or now-e.queuedAt>self.Settings.QueueTimeout then self:Leave(p,"Sparring queue ended. You can join again.")end
 end
 local round=self.Round
 if round then
  for _,e in round.entries do
   if not self:EntryValid(e,round)then self:Finish(false);return end
  end
  -- Use sampled server time; a stall does not instantly finish a round.
  round.elapsed+=math.clamp(dt,0,.15)
  for slot,e in round.entries do
   local frame=Pose.Frame(round.center,slot,round.elapsed,round.depthA,round.depthB)
   if e.npc then
    e.frame=e.frame:Lerp(frame,1-math.exp(-math.min(dt,.15)*(round.elapsed<1 and 4 or 18)))
    e.model:PivotTo(e.frame*e.offset)
   elseif not self.Follower.UpdateParkPlay(e.player,round.token,frame)then self:Finish(false);return end
  end
  if round.elapsed>=self.Settings.Duration then self:Finish(true)end
 else self:Match(now)end
 if self.Label then
  local text=self.Round and(self.Round.visitor and "PARK PET SPARRING\nYour pet earns +3 XP on completion"or "HEADBUTT SPARRING\nBoth pets earn +3 XP on completion")
   or #self.Queue>0 and "HEADBUTT SPARRING\nA pet is waiting for a partner"or "HEADBUTT SPARRING\nJoin with your equipped pet • +3 XP each"
  if self.Label.Text~=text then self.Label.Text=text end
 end
end
function Sparring:EnsureStation()
 self:EnsureVisitorPrompt()
 local grass=self.Context.Park()
 if grass==self.Grass and self.Station and self.Station.Parent then return end
 if self.Round then self:Finish(false)end
 for i=#self.Queue,1,-1 do self:Leave(self.Queue[i])end
 if self.Station then self.Station:Destroy()end
 self.Grass=grass;self.Station=nil;self.Label=nil
 if not grass then return end
 local model=Instance.new("Model");model.Name="PetHeadbuttStation"
 local post=Instance.new("Part");post.Name="SparringSign";post.Size=Vector3.new(7,2,.25)
 post.CFrame=grass.CFrame*CFrame.new(0,2.6,19.5);post.Anchored=true;post.CanCollide=false;post.CanTouch=false;post.CanQuery=false
 post.Color=Color3.fromRGB(48,68,62);post.Material=Enum.Material.Wood;post.Parent=model
 local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(300,55);gui.StudsOffsetWorldSpace=Vector3.new(0,1,0);gui.MaxDistance=36;gui.Parent=post
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.TextWrapped=true
 label.Font=Enum.Font.GothamBold;label.TextSize=14;label.TextColor3=Color3.fromRGB(242,233,204);label.TextStrokeTransparency=.3;label.Parent=gui
 local prompt=Instance.new("ProximityPrompt");prompt.Name="JoinPetHeadbutts";prompt.ActionText="Join / leave sparring"
 prompt.ObjectText="Two pets • 3 headbutts • +3 XP each";prompt.HoldDuration=.3;prompt.MaxActivationDistance=10
 prompt.RequiresLineOfSight=false;prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonX;prompt.Parent=post
 prompt.Triggered:Connect(function(p)self:Join(p)end)
 for _,sign in {-1,1}do
  local pad=Instance.new("Part");pad.Name="SparringPawPad";pad.Shape=Enum.PartType.Cylinder
  pad.Size=Vector3.new(.04,3,3);pad.CFrame=grass.CFrame*CFrame.new(sign*4,.13,10)*CFrame.Angles(0,0,math.pi/2)
  pad.Anchored=true;pad.CanCollide=false;pad.CanTouch=false;pad.CanQuery=false;pad.Color=Color3.fromRGB(62,116,103);pad.Parent=model
 end
 model.Parent=grass.Parent;self.Station=model;self.Label=label
end
function Sparring.Start(inventory,context,buddy)
 local settings=require(RS.Shared.PetProgression).ParkHeadbutt
 local self=Sparring.new(settings,inventory,context,require(script.Parent.PetFollower))
 self.Buddy=buddy
 local remotes=RS:WaitForChild("GameRemotes")
 local feedback=Instance.new("RemoteEvent");feedback.Name="PetSparringFeedback";feedback.Parent=remotes;self.Feedback=feedback
 local cancel=Instance.new("RemoteEvent");cancel.Name="PetSparringCancel";cancel.Parent=remotes
 cancel.OnServerEvent:Connect(function(p)self:Leave(p)end)
 self.Connection=RunService.Heartbeat:Connect(function(dt)
  self:EnsureStation();self:Update(clock(),dt)
 end)
 self.Leaving=Players.PlayerRemoving:Connect(function(p)
  self:Leave(p);self.ReadyAt[p]=nil;self.LastRequest[p]=nil
 end)
 return self
end
return Sparring
