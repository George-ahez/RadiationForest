-- Root-based placement, destination loading handshake and floor/void recovery.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Spawn = {}
Spawn.__index = Spawn

local function available(player, character)
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return player.Parent == Players and character ~= nil and player.Character == character and character:IsDescendantOf(workspace)
		and human and human.Health > 0 and root and not player:GetAttribute("RescueState")
		and not player:GetAttribute("BossGrabbedBy"), root, human
end

local function clearance(root, human, character)
	local height = root.Size.Y * .5 + math.max(0, human.HipHeight)
	if human.RigType == Enum.HumanoidRigType.R6 then
		local leg = character:FindFirstChild("Left Leg") or character:FindFirstChild("Right Leg")
		height += leg and leg.Size.Y or 2
	end
	return math.max(2.5, height) + .08
end

local function move(character, root, frame)
	-- R6's model pivot can be its Head. Preserve the root-to-pivot offset.
	character:PivotTo(frame * root.CFrame:ToObjectSpace(character:GetPivot()))
	root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
end

local function restoreMovement(player, character, root, human, frame)
	human.Sit, human.PlatformStand = false, false
	root.Anchored = false
	if root:CanSetNetworkOwnership() then
		root:SetNetworkOwner(nil)
	end
	move(character, root, frame)
	human:ChangeState(Enum.HumanoidStateType.Running)

	-- Let the server simulate the landing before giving physics back to the client.
	task.defer(function()
		RunService.Heartbeat:Wait()
		if available(player, character) and not root.Anchored and not root:GetAttribute("SafeSpawnToken")
			and not player:GetAttribute("TumblestoneStunToken") and root:CanSetNetworkOwnership() then
			root:SetNetworkOwner(player)
		end
	end)
end

function Spawn.new(context)
	local self = setmetatable({context = context, jobs = {}, serial = {}, lastRecovery = {}, lastEntry = {}}, Spawn)
	local remote = context.Remotes:FindFirstChild("SafeSpawnReady") or Instance.new("RemoteEvent")
	remote.Name, remote.Parent = "SafeSpawnReady", context.Remotes
	self.remote = remote
	remote.OnServerEvent:Connect(function(player, token, report)
		local job = self.jobs[player]
		if job and typeof(token)=="string"and job.token==token then
   if self.departure:Has(player)then job.ready=self.departure:Ready(player,job,report)or job.ready
   else job.ready=true;self:Release(player,job)end
  end
	end)
	self.departure=require(script.Parent.TruckDeparture).new(context,self)
	Players.PlayerRemoving:Connect(function(player)
		self:Cancel(player)
		self.serial[player], self.lastRecovery[player], self.lastEntry[player] = nil, nil, nil
	end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < .5 then return end
		elapsed = 0
		if context.IsBusy() then return end
		local floor = context.RecoveryFloor and context.RecoveryFloor() or context.Floor("Run")
		if not floor or not floor.CanCollide or not floor:IsDescendantOf(workspace) then return end
		for _, player in ipairs(Players:GetPlayers()) do
			if context.Zone(player) ~= "Run" or self.jobs[player] then continue end
			local character = player.Character
			local alive, root, human = available(player, character)
			if not alive or root:GetAttribute("SafeSpawnToken") or player:GetAttribute("TumblestoneStunToken") then continue end
			local point = floor.CFrame:PointToObjectSpace(root.Position)
			if point.Y >= floor.Size.Y * .5 + root.Size.Y * .5 - .15
				or os.clock() - (self.lastRecovery[player] or -math.huge) <= 3 then continue end
			local underDeck = math.abs(point.X) < floor.Size.X * .5 and math.abs(point.Z) < floor.Size.Z * .5
			local groundOrigin = floor.Parent:GetAttribute("GroundOrigin")
			local belowWorld = underDeck and typeof(groundOrigin) == "CFrame"
				and groundOrigin:PointToObjectSpace(root.Position).Y < -6
			local intersectingDeck = underDeck and point.Y + root.Size.Y * .5 > -floor.Size.Y * .5 + .05
			local undercarriage = floor.Parent:FindFirstChild("UndercarriageBlocker")
			local insideUndercarriage = false
			if undercarriage and undercarriage:IsA("BasePart") and undercarriage.CanCollide then
				local position = undercarriage.CFrame:PointToObjectSpace(root.Position)
				local half = undercarriage.Size * .5
				insideUndercarriage = math.abs(position.X) < half.X and math.abs(position.Y) < half.Y and math.abs(position.Z) < half.Z
			end
			if intersectingDeck or insideUndercarriage or belowWorld then
				self.lastRecovery[player] = os.clock()
				local frame = self:Frame(player, character, root, human, floor, "Run")
				restoreMovement(player, character, root, human, frame)
				context.Notify(player, "Moved you onto the truck floor after an unsafe position.", 4)
				warn(("[SafeSpawn] Recovered %s from underneath the truck."):format(player.Name))
			end
		end
	end)
	return self
end

function Spawn:Cancel(player)
	local loading=self.departure and self.departure:Has(player)
 player:SetAttribute("SpawnTransitionUntil",loading and workspace:GetServerTimeNow()+180 or nil)
	local job = self.jobs[player]
	self.jobs[player] = nil
	self.serial[player] = (self.serial[player] or 0) + 1
	if job and job.root and job.root.Parent and job.root:GetAttribute("SafeSpawnToken") == job.token then
		job.root:SetAttribute("SafeSpawnToken", nil)
		if not player:GetAttribute("RescueState") and not player:GetAttribute("BossGrabbedBy") then
			job.root.Anchored = loading or job.wasAnchored
   if job.departureId and not loading then player:SetAttribute("SpawnTransitionUntil",workspace:GetServerTimeNow()+.8)end
		end
	end
end

function Spawn:StagedRig(player, job)
	if not job or self.jobs[player] ~= job or not job.frame then return end
	local alive, root, human = available(player, job.character)
	local floor = job.floor
	if not alive or root ~= job.root or root:GetAttribute("SafeSpawnToken") ~= job.token
		or self.context.Zone(player) ~= job.zone or self.context.Floor(job.zone) ~= floor
		or not floor or not floor.CanCollide or not floor:IsDescendantOf(workspace) then return end
	return root, human
end

function Spawn:Release(player, job)
	if self.departure:Has(player) then return false end
	local root, human = self:StagedRig(player, job)
	if not root then return false end

	local floor, frame = job.floor, job.frame
	local slot = floor.CFrame:PointToObjectSpace(frame.Position)
	local offset = Vector3.new(slot.X, floor.Size.Y * .5 + clearance(root, human, job.character), slot.Z)
	local landing = CFrame.new(floor.CFrame:PointToWorldSpace(offset)) * frame.Rotation

	if job.departureId then self.lastEntry[player] = job end
	self:Cancel(player)
	restoreMovement(player, job.character, root, human, landing)
	root:SetAttribute("ArrivedDepartureId", job.departureId)
	return true
end

function Spawn:Frame(player, character, root, human, floor, zone)
	local slots = zone == "Run" and {Vector2.new(-5,-10),Vector2.new(5,-10),Vector2.new(-5,-3),Vector2.new(5,-3)}
		or {Vector2.new(-5,-3),Vector2.new(5,-3),Vector2.new(-5,3),Vector2.new(5,3)}
	-- Smaller arrival platforms need all four slots inside the actual floor.
	local xScale = math.clamp((floor.Size.X*.5-1.5)/5,0,1)
	local zScale = math.clamp((floor.Size.Z*.5-1.5)/(zone == "Run" and 10 or 3),0,1)
	local members = self.context.Members(player)
	table.sort(members, function(a,b) return a.UserId < b.UserId end)
	local first = table.find(members, player) or 1
	local best, score
	for i = 1, #slots do
		local slot = slots[(first + i - 2) % #slots + 1]
		local position = floor.CFrame:PointToWorldSpace(Vector3.new(slot.X*xScale, floor.Size.Y*.5 + clearance(root,human,character), slot.Y*zScale))
		local nearest = math.huge
		for _, other in ipairs(Players:GetPlayers()) do
			local part = other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
			if part then nearest = math.min(nearest, (part.Position-position).Magnitude) end
		end
		if not score or nearest > score then best, score = position, nearest end
		if nearest >= 5 then break end
	end
	local facing = floor:GetAttribute("SpawnFacing")
	return CFrame.lookAt(best, best + (typeof(facing) == "Vector3" and facing or floor.CFrame.LookVector))
end

function Spawn:Request(player, character, force)
 character=character or player.Character
 local zone=self.context.Zone(player)
 local existing=self.jobs[player]
 local floor = self.context.Floor(zone)
 if not force and existing and existing.character==character and existing.zone==zone
  and(not existing.floor or existing.floor==floor)then return existing.token end
 local entry = self.lastEntry[player]
 if not force and not self.departure:Has(player) and entry
  and entry.character==character and entry.zone==zone and entry.floor==floor then return entry.token end
 self.lastEntry[player] = nil
 self:Cancel(player)
	player:SetAttribute("SpawnTransitionUntil", workspace:GetServerTimeNow()+30)
	character = character or player.Character
	local serial = self.serial[player]
	local job = {token = HttpService:GenerateGUID(false), character=character, zone=zone}
	self.jobs[player] = job
 self.departure:OnRequest(player,job)
	task.spawn(function()
		local ok, message = xpcall(function()
			local started = os.clock()
			local floor, root, human, alive
			repeat
				if self.serial[player] ~= serial or player.Parent ~= Players or player.Character ~= character or self.context.Zone(player) ~= zone then return end
				alive, root, human = available(player, character)
				floor = self.context.Floor(zone)
				if alive and floor then break end
				task.wait(.1)
			until os.clock() - started > 10
			if not alive or not floor then return end
			-- Rescue and boss holds are excluded above; living spawn occupants must regain movement.
			job.root, job.wasAnchored, job.floor = root, false, floor
			root.Anchored = true
			root:SetAttribute("SafeSpawnToken", job.token)
			local frame = self:Frame(player, character, root, human, floor, zone)
			job.frame = frame
			move(character, root, frame)
			job.stagedAt = os.clock()
			local at, lastSend = job.stagedAt, -math.huge
			while self.jobs[player]==job and(self.departure:Has(player)or os.clock()-at<10)do
				if not available(player, character) or self.context.Zone(player) ~= zone or self.context.Floor(zone) ~= floor then return end
				if os.clock() - lastSend >= 1 then
					lastSend = os.clock()
					self.remote:FireClient(player, job.token, zone, frame.Position, floor:GetAttribute("SpawnSupportId"),self.departure:Info(player))
				end
				if job.ready and not self.departure:Has(player) then break end
				task.wait(.1)
			end
			if self.jobs[player] ~= job or not available(player, character) or self.context.Floor(zone) ~= floor then return end
   if not job.ready then warn("[SafeSpawn] Destination readiness timed out for " .. player.Name .. "; recovery guard remains active.")end
   self:Release(player,job)
		end, debug.traceback)
		if self.jobs[player] == job then self:Cancel(player) end
		if not ok then warn("[SafeSpawn] Placement failed: " .. tostring(message)) end
	end)
 return job.token
end

function Spawn:BeginDeparture(members,title,mode,presentation)return self.departure:Begin(members,title,mode,presentation)end
function Spawn:PrepareDeparture()
 local ok,message=pcall(function()self.departure:Prepare()end)
 if not ok then warn("[TruckDeparture] Asset manifest preparation failed: "..tostring(message));self.departure:Broadcast("Failed")end
 return ok
end
function Spawn:AwaitDeparture()return self.departure:Await()end
function Spawn:EndDeparture(success)return self.departure:End(success)end
return Spawn
