-- Server-measured exploration only. No XP remote accepts client amounts or positions.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Progression=require(ReplicatedStorage.Shared:WaitForChild("PetProgression"))
local Inventory=require(script.Parent:WaitForChild("OverallInventory"))
local Training={}
function Training.new(context)
	local states={}
	local service={}
	local function stateFor(player,area)
		local state=states[player]
		if not state or state.mapId~=area.MapId then
			state={mapId=area.MapId,activeSeconds=0,minuteSeconds=0,completed=false}
			states[player]=state
		end
		return state
	end
	local elapsed=0
	RunService.Heartbeat:Connect(function(dt)
		elapsed+=dt
		if elapsed<5 then return end
		local step=math.min(elapsed,5);elapsed=0
		for _,player in ipairs(Players:GetPlayers()) do
			local area=context(player)
			if not area then states[player]=nil;continue end
			local state=stateFor(player,area)
			local character=player.Character
			local root=character and character:FindFirstChild("HumanoidRootPart")
			local human=character and character:FindFirstChildOfClass("Humanoid")
			local position=root and root.Position
			local distance=position and state.position and (position-state.position).Magnitude or 0
			local sameCharacter=character==state.character
			state.position,state.character=position,character
			local moving=sameCharacter and distance>=2 and distance<=math.max(80,(human and human.WalkSpeed or 16)*step*1.8)
			if not area.Eligible or not human or human.Health<=0 or not moving or not Inventory.EquippedPetId(player) then continue end
			state.activeSeconds+=step
			state.lastActiveAt=os.clock()
			state.minuteSeconds+=step
			if state.minuteSeconds>=60 then
				local granted=Inventory.RecordPetXP(player,Progression.ActiveXPPerMinute[area.Mode] or 20,"Exploration")
				if granted then state.minuteSeconds-=60 end
			end
		end
	end)
	function service:Complete(player)
		local area=context(player)
		local state=area and states[player]
		if not state or state.mapId~=area.MapId or not area.Alive or state.completed
			or state.activeSeconds<Progression.MinimumCompletionActivity
			or os.clock()-(state.lastActiveAt or -math.huge)>120 then return 0 end
		local base=math.min(Progression.CompletionXP[area.Level] or 0,
			state.activeSeconds/60*Progression.CompletionXPPerActiveMinute)
		local amount=math.floor(base*(Progression.CompletionMultiplier[area.Mode] or 1))
		if amount<=0 then return 0 end
		local granted=Inventory.RecordPetXP(player,amount,"Map extraction")
		if granted then state.completed=true;return amount end
		return 0
	end
	Players.PlayerRemoving:Connect(function(player) states[player]=nil end)
	return service
end
return Training
