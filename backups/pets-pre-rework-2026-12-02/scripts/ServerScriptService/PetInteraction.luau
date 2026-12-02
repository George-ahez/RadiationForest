-- Authorizes a cosmetic head-pat interaction. No rewards or collection writes.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local Settings=require(ReplicatedStorage.Shared:WaitForChild("GameConfig")).PetPetting
local Inventory=require(script.Parent:WaitForChild("OverallInventory"))
local Follower=require(script.Parent:WaitForChild("PetFollower"))
local Interaction={}

function Interaction.Start(context)
	local states={}
	local remotes=ReplicatedStorage:WaitForChild("GameRemotes")
	local request=Instance.new("RemoteEvent")
	request.Name,request.Parent="PetCompanionInteraction",remotes
	local function set(player,key,value)
		if player.Parent==Players and player:GetAttribute(key)~=value then player:SetAttribute(key,value) end
	end
	local function now() return workspace:GetServerTimeNow() end
	local function stateFor(player)
		if not states[player] then states[player]={idleSince=now(),readyAt=0,lastRequest=-math.huge} end
		return states[player]
	end
	local function eligible(player)
		if not Settings.Enabled or not context.CanUseLobby(player) or Inventory.IsBusy(player) then return end
		local character=player.Character
		local root=character and character:FindFirstChild("HumanoidRootPart")
		local human=character and character:FindFirstChildOfClass("Humanoid")
		if not root or not human or human.Health<=0 or human.Sit or human.PlatformStand
			or human.FloorMaterial==Enum.Material.Air or player:GetAttribute("IsCrouching")
			or character:FindFirstChildOfClass("Tool") then return end
		if human.MoveDirection.Magnitude>.05 or root.AssemblyLinearVelocity.Magnitude>.8 then return end
		local r15=character:FindFirstChild("RightUpperArm") and character:FindFirstChild("RightHand")
		local torso=character:FindFirstChild("Torso")
		local r6=character:FindFirstChild("Right Arm") and torso and torso:FindFirstChild("Right Shoulder")
		if not r15 and not r6 then return end
		local pet=Inventory.EquippedPet(player)
		local model=pet and Follower.GetVisual(player)
		if not model or model:GetAttribute("PetId")~=pet.id or model:GetAttribute("OwnerUserId")~=player.UserId
			or model:GetAttribute("LookAtOwner")~=true or model:GetAttribute("ParkPlaying")==true then return end
		if (model:GetBoundingBox().Position-root.Position).Magnitude>9 then return end
		return root,character,pet,model
	end
	local function stop(player,state)
		Follower.EndPetting(player)
		state.active,state.origin,state.petId=nil,nil,nil
		state.readyAt,state.idleSince=now()+Settings.RepeatDelay,now()
		set(player,"PettingUntil",0)
		set(player,"PettingPetId",nil)
		set(player,"PetInteractionAvailable",false)
	end
	request.OnServerEvent:Connect(function(player,action)
		local state=stateFor(player)
		if action=="cancel" then
			if state.active then stop(player,state) end
			return
		end
		if action~="start" or now()-state.lastRequest<.25 then return end
		state.lastRequest=now()
		local root,character,pet,model=eligible(player)
		if state.active or not root or character~=state.character or not state.position
			or (root.Position-state.position).Magnitude>.12
			or now()-state.idleSince<Settings.IdleSeconds or now()<state.readyAt then return end
		-- Reject a pet on the other side of a wall, even if the request is forged.
		local rays=RaycastParams.new()
		rays.FilterType=Enum.RaycastFilterType.Exclude
		rays.FilterDescendantsInstances={character,workspace:FindFirstChild("PetCompanions") or model}
		rays.RespectCanCollide=true
		local direction=model:GetBoundingBox().Position-root.Position
		if workspace:Raycast(root.Position,direction,rays) then return end
		if not Follower.BeginPetting(player,Settings.Duration) then return end
		state.active,state.origin,state.petId=now()+Settings.Duration,root.Position,pet.id
		set(player,"PetInteractionAvailable",false)
		set(player,"PettingPetId",pet.id)
		set(player,"PettingUntil",state.active)
	end)
	local elapsed=0
	RunService.Heartbeat:Connect(function(dt)
		elapsed+=dt; if elapsed<.1 then return end; elapsed=0
		for _,player in ipairs(Players:GetPlayers()) do
			local state=stateFor(player)
			local root,character,pet=eligible(player)
			local moved=not root or state.character~=character or not state.position
				or (root.Position-state.position).Magnitude>.12
			if moved then state.idleSince=now() end
			state.position,state.character=root and root.Position,character
			if state.active then
				if moved or not root or pet.id~=state.petId or (root.Position-state.origin).Magnitude>.35 or now()>=state.active then
					stop(player,state)
				end
			else
				set(player,"PetInteractionAvailable",root~=nil and not moved and now()>=state.readyAt
					and now()-state.idleSince>=Settings.IdleSeconds)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		Follower.EndPetting(player)
		states[player]=nil
	end)
end

return Interaction
