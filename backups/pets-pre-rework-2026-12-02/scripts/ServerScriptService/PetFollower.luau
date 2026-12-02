-- Server-created companions: every part moves together in a fixed floating pose.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Catalog = require(ReplicatedStorage.Shared:WaitForChild("PetCatalog"))
local Display = require(ReplicatedStorage.Shared:WaitForChild("CollectionDisplay"))
local Aura=require(ReplicatedStorage.Shared:WaitForChild("PetAuraVisual"))
local TopperVisual=require(ReplicatedStorage.Shared:WaitForChild("PetTopperVisual"))
local Follower = {}
local states, started, folder = {}, false, nil
local PET_HEIGHT, CLEARANCE = 2.5, 1.05
local FOLLOW_OFFSET = Vector3.new(2.8, 0, -5.5) -- In view at the player's front-right.

function Follower.Supports(speciesId)
	local info = Catalog[speciesId]
	local templates = ReplicatedStorage:FindFirstChild("CollectionPreviews")
	local template = info and templates and templates:FindFirstChild(info.PreviewKind or "")
	return info ~= nil and ((template ~= nil and template:IsA("Model")) or (info.PreviewKind == "MagmaWolf" or info.PreviewKind == "LightBunny"))
end
local function removeVisual(state)
	if state.model then state.model:Destroy() end
	state.model, state.root, state.center, state.character, state.pivotFromCenter = nil, nil, nil, nil, nil
	state.strike = nil
	state.petting = nil
 state.carrierTarget=nil
 state.parkPlay=nil
end
local function createVisual(player, state)
	local info = Catalog[state.speciesId]
	if not info then return false end
	local templates = ReplicatedStorage:FindFirstChild("CollectionPreviews")
	local template = templates and templates:FindFirstChild(info.PreviewKind or "")
	local model = template and template:IsA("Model") and template:Clone() or Display.Build(info.PreviewKind, nil)
	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("LuaSourceContainer") or object:IsA("Humanoid") or object:IsA("AnimationController")
			or object:IsA("Animator") or object:IsA("JointInstance") or object:IsA("Constraint") then object:Destroy() end
	end
	local parts = {}
	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("BasePart") then
			object.Anchored, object.CanCollide, object.CanTouch, object.CanQuery = true, false, false, false
			object.Massless, object.CastShadow = true, false
			table.insert(parts, object)
		end
	end
	if #parts == 0 then model:Destroy(); return false end
	local _, size = model:GetBoundingBox()
	model:ScaleTo(model:GetScale() * PET_HEIGHT / math.max(size.Y, 0.1))
	local bounds = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() - bounds.Position)
	local root = model:FindFirstChild("Body", true)
	if not root or not root:IsA("BasePart") then root = parts[1] end
	model.PrimaryPart = root
	-- Keep all visual parts anchored. This is a floating model, not a physics rig.
	-- PivotTo carries the complete silhouette, including ears, face, legs and lights,
	-- even on the first placement before the model enters Workspace.
	local pivotFromCenter = model:GetPivot()
	model.Name = "PetCompanion_" .. player.UserId
	model:SetAttribute("DisplayOnly", false)
	model:SetAttribute("PetCompanion", true)
	model:SetAttribute("OwnerUserId", player.UserId)
	model:SetAttribute("PetId", state.id)
	model:SetAttribute("SpeciesId", state.speciesId)
	model:SetAttribute("LookAtOwner", state.lookAtOwner == true)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	state.model, state.root, state.pivotFromCenter = model, root, pivotFromCenter
	state.height = PET_HEIGHT
 Aura.Apply(model,state.aura)
 TopperVisual.Apply(model,state.topper)
	-- Parent only after the first placement so it never flashes at the map origin.
	return true
end

function Follower.Sync(player, id, pet, aura, topper)
	if player.Parent ~= Players then return end
	local state = states[player]
	if not id or not pet or not Follower.Supports(pet.speciesId) then
		if state then removeVisual(state); states[player] = nil end
		return
	end
	if state and state.id == id and state.speciesId == pet.speciesId then
		if state.aura~=aura then state.aura=aura;if state.model then Aura.Apply(state.model,aura)end end
		if state.topper~=topper then state.topper=topper;if state.model then TopperVisual.Apply(state.model,topper)end end
		state.lookAtOwner = pet.lookAtOwner == true
		if state.model then state.model:SetAttribute("LookAtOwner", state.lookAtOwner) end
		return
	end
	if state then removeVisual(state) end
	states[player] = {id=id, speciesId=pet.speciesId, lookAtOwner=pet.lookAtOwner == true, aura=aura, topper=topper}
end

function Follower.Start()
	if started then return end
	started = true
	folder = workspace:FindFirstChild("PetCompanions") or Instance.new("Folder")
	folder.Name, folder.Parent = "PetCompanions", workspace
	Players.PlayerRemoving:Connect(function(player)
		local state = states[player]
		if state then removeVisual(state) end
		states[player] = nil
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.05 then return end
		local step = math.min(elapsed, 0.25); elapsed = 0
		local exclusions = {folder}
		for _, owner in ipairs(Players:GetPlayers()) do
			if owner.Character then table.insert(exclusions, owner.Character) end
		end
		local rays = RaycastParams.new()
		rays.FilterType, rays.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, exclusions
		rays.RespectCanCollide = true
		for player, state in pairs(states) do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local human = character and character:FindFirstChildOfClass("Humanoid")
			if player.Parent ~= Players or not root or not human or human.Health <= 0 then
				removeVisual(state)
			else
				if state.character and state.character ~= character then removeVisual(state) end
				if state.model and (not state.model.Parent or not state.root or not state.root.Parent) then removeVisual(state) end
				if not state.model or not state.root or not state.model.Parent then
					if not state.model and os.clock() >= (state.retryAt or 0) then
						if not createVisual(player, state) then state.retryAt = os.clock() + 2 end
					end
				end
				if state.root and state.model then
					state.character = character
					local forward = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
					forward = forward.Magnitude > 0.01 and forward.Unit or Vector3.new(0,0,-1)
					local frame = CFrame.lookAt(root.Position, root.Position + forward)
					if state.petting and os.clock() >= state.petting then state.petting = nil end
					local offset = player:GetAttribute("PetCarryingPlayerUserId") and Vector3.new(3.6,0,-3) or state.petting and Vector3.new(1.45,0,-1.8) or FOLLOW_OFFSET
					local desired = frame:PointToWorldSpace(offset)
					local direction = desired - root.Position
					local obstruction = workspace:Raycast(root.Position, direction, rays)
					if obstruction then desired = root.Position + direction.Unit * math.max(0, obstruction.Distance - 1.5) end
					local ground = workspace:Raycast(Vector3.new(desired.X, root.Position.Y + 1, desired.Z), Vector3.new(0,-80,0), rays)
					local floorY = ground and ground.Position.Y or (root.Position.Y - human.HipHeight - root.Size.Y * 0.5)
					local bob = math.sin(os.clock() * 2.2 + player.UserId % 17) * 0.12
					local position = Vector3.new(desired.X, floorY + CLEARANCE + state.height * 0.5 + bob
						+ (state.petting and .2 or 0) - (player:GetAttribute("PetCarryingPlayerUserId") and .25 or 0), desired.Z)
					local facing = forward
					if state.lookAtOwner then
						local toOwner = Vector3.new(root.Position.X-position.X, 0, root.Position.Z-position.Z)
						facing = toOwner.Magnitude > 0.1 and toOwner.Unit or -forward
					end
					local play=state.parkPlay
     if play and(workspace:GetServerTimeNow()>=play.endsAt or(root.Position-play.frame.Position).Magnitude>25)then
      Follower.EndParkPlay(player,play.token);play=nil
     end
     local target = CFrame.lookAt(position, position + facing)

					local strike=state.strike
					if strike then
						if os.clock()>=strike.endsAt or not strike.target:IsDescendantOf(workspace) then
							state.strike=nil
						else
							local enemyCenter=strike.target:GetBoundingBox().Position
							local direction=enemyCenter-strike.from.Position
							local destination=enemyCenter-(direction.Magnitude>.01 and direction.Unit*1.2 or Vector3.zero)
							local alpha=math.clamp((os.clock()-strike.startedAt)/strike.duration,0,1)
							local attackPosition=strike.from.Position:Lerp(destination,math.sin(alpha*math.pi*.5))
							state.center=CFrame.lookAt(attackPosition,attackPosition+(direction.Magnitude>.01 and direction.Unit or forward))
						end
					end
					if state.carrierTarget then
      local current=state.center or target;local delta=state.carrierTarget.Position-current.Position
      local pos=current.Position+(delta.Magnitude>.01 and delta.Unit*math.min(delta.Magnitude,step*(state.carrierSpeed or 18)) or Vector3.zero)
      state.center=CFrame.new(pos)*state.carrierTarget.Rotation
     elseif state.strike then -- Strike owns the whole-model pose until impact.
     elseif play then
      state.center=(state.center or target):Lerp(play.frame,1-math.exp(-step*18))

					elseif not state.center or (state.center.Position - position).Magnitude > 45 then state.center = target
					else state.center = state.center:Lerp(target, 1 - math.exp(-step * (player:GetAttribute("PetCarryingPlayerUserId") and 6 or 9))) end
					state.model:PivotTo(state.center * state.pivotFromCenter)
					if not state.model.Parent then state.model.Parent = folder end
				end
			end
		end
	end)
end

function Follower.GetVisual(player)
	local state=states[player]
	return state and state.model and state.model.Parent and state.model or nil
end

function Follower.Strike(player,target,duration)
	local state=states[player]
	if not state or not state.center or not Follower.GetVisual(player) then return false end
	local now=os.clock()
	state.strike={target=target,from=state.center,startedAt=now,endsAt=now+duration+.1,duration=duration}
	return true
end

function Follower.BeginPetting(player,duration)
	local state=states[player]
	if not state or not state.lookAtOwner or state.strike or state.parkPlay or not Follower.GetVisual(player) then return false end
	state.petting=os.clock()+duration
	return true
end

function Follower.EndPetting(player)
	local state=states[player]
	if state then state.petting=nil end
end

function Follower.Center(player)
 local s=states[player];return s and s.model and s.model.Parent and s.center or nil
end
function Follower.CarrierTarget(player,frame,speed)
 local s=states[player];if s then s.carrierTarget=frame;s.carrierSpeed=speed end
end

function Follower.BeginParkPlay(player,petId,token,frame,endsAt)
 local s=states[player]
 if not s or s.id~=petId or s.strike or s.petting or s.carrierTarget or s.parkPlay or not Follower.GetVisual(player)then return false end
 s.parkPlay={token=token,frame=frame,endsAt=endsAt}
 s.model:SetAttribute("ParkPlaying",true)
 return true
end
function Follower.UpdateParkPlay(player,token,frame)
 local s=states[player]
 if not s or not s.parkPlay or s.parkPlay.token~=token or s.strike or s.petting or s.carrierTarget or not Follower.GetVisual(player)then return false end
 s.parkPlay.frame=frame
 return true
end
function Follower.EndParkPlay(player,token)
 local s=states[player]
 if not s or not s.parkPlay or(token and s.parkPlay.token~=token)then return end
 s.parkPlay=nil
 if s.model then s.model:SetAttribute("ParkPlaying",nil)end
end

return Follower
