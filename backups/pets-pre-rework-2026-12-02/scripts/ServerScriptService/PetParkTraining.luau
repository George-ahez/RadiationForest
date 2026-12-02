-- Server-sampled park time. Reuses the existing per-pet XP queue and save receipts.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Progression=require(game.ReplicatedStorage.Shared.PetProgression)
local Park={};Park.__index=Park
function Park:Eligibility(player)
 if self.Settings.Enabled==false or player.Parent~=Players or not self.Context.CanUseLobby(player)then return end
 local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart");local h=char and char:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 or root.Anchored or h.PlatformStand or player:GetAttribute("RescueState")or player:GetAttribute("BossGrabbedBy")
  or(player:GetAttribute("SpawnTransitionUntil")or 0)>workspace:GetServerTimeNow()then return end
 local grass=self.Context.Park();if not grass or not grass.Parent then return end
 local p=grass.CFrame:PointToObjectSpace(root.Position)
 if math.abs(p.X)>grass.Size.X*.5 or math.abs(p.Z)>grass.Size.Z*.5 or p.Y<.5 or p.Y>9 then return end
 local petId=self.Inventory.EquippedPetId(player);if not petId then return end
 return petId,char,grass
end
function Park:Sample(player,now)
 local id,char,grass=self:Eligibility(player)
 if not id then self.States[player]=nil;return false end
 local state=self.States[player]
 if not state or state.petId~=id or state.character~=char or state.grass~=grass then
  self.States[player]={petId=id,character=char,grass=grass,elapsed=0,lastAt=now};return false
 end
 local step=math.clamp(now-state.lastAt,0,1.5);state.lastAt=now;state.elapsed+=step
 if state.elapsed<self.Settings.IntervalSeconds then return false end
 -- At most one award per sample; server stalls cannot produce catch-up rewards.
 state.elapsed-=self.Settings.IntervalSeconds
 local granted=self.Inventory.RecordPetXP(player,self.Settings.XPPerInterval,"Pet park")
 if not granted then state.elapsed=0 end
 return granted==true
end
function Park.new(settings,inventory,context)
 return setmetatable({Settings=settings,Inventory=inventory,Context=context,States={}},Park)
end
function Park.Start(inventory,context)
 local self=Park.new(Progression.ParkXP,inventory,context)
 self.Buddy=require(script.Parent.PetParkBuddy).Start(inventory,context)
 self.Sparring=require(script.Parent.PetParkSparring).Start(inventory,context,self.Buddy)
 local elapsed=0
 self.Connection=RunService.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<1 then return end;elapsed=0
  local now=workspace:GetServerTimeNow()
  for _,player in ipairs(Players:GetPlayers())do self:Sample(player,now)end
 end)
 self.Leaving=Players.PlayerRemoving:Connect(function(player)self.States[player]=nil end)
 return self
end
return Park

