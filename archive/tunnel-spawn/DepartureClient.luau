-- Asset requests and the floor handshake share a cancellable generation, including retries.
local RS=game:GetService("ReplicatedStorage")
local CP=game:GetService("ContentProvider")
local Run=game:GetService("RunService")
local Settings=require(script.Parent.GameConfig).TruckDeparture
local Loader={};Loader.__index=Loader

local function findSupport(zone, supportId)
	if type(supportId) ~= "string" then return end
	local world = workspace:FindFirstChild(zone == "Run" and "ForestFoundationWorld" or "ForestGameHub")
	if zone=="Run"then
		local marketFloor = world and world:FindFirstChild("MarketArrivalFloor")
		if marketFloor and marketFloor:IsA("BasePart") and marketFloor.CanCollide
			and marketFloor:GetAttribute("SpawnSupportId") == supportId then return marketFloor end
		local arrival=world and world:FindFirstChild("FixersArrivalSupport")
		local deck=arrival and arrival:FindFirstChild("ArrivalFloor")
		if deck and deck:IsA("BasePart")and deck.CanCollide and deck:GetAttribute("SpawnSupportId")==supportId then return deck end
	end
	local base = world and world:FindFirstChild(zone == "Run" and "SafeCabin" or "HubSpawnSupport")
	local floor = base and base:FindFirstChild(zone == "Run" and "Floor" or "HubArrivalPlatform")
	if floor and floor:IsA("BasePart") and floor.CanCollide and floor:GetAttribute("SpawnSupportId") == supportId then
		return floor
	end
end

local function supportPosition(floor, root)
	local offset = floor.CFrame:PointToObjectSpace(root.Position)
	local withinDeck = math.abs(offset.X) < floor.Size.X * .5 and math.abs(offset.Z) < floor.Size.Z * .5
	return withinDeck, offset.Y > floor.Size.Y * .5
end

local function needsToStand(human)
	local state = human:GetState()
	return human.Sit or human.PlatformStand or state == Enum.HumanoidStateType.FallingDown
		or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.GettingUp
		or state == Enum.HumanoidStateType.Seated or state == Enum.HumanoidStateType.PlatformStanding
		or state == Enum.HumanoidStateType.Physics
end

function Loader:FinishArrival(info)
	local arrival = {}
	self.arrival = arrival
	self.screen:Set(info, "ARRIVING AT YOUR DESTINATION", false)
	task.spawn(function()
		local deadline = os.clock() + Settings.LoadTimeout
		while self.arrival == arrival do
			local player = self.player
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local human = character and character:FindFirstChildOfClass("Humanoid")
			local floor = findSupport("Run", info.supportId)
			if player:GetAttribute("RescueState") or player:GetAttribute("BossGrabbedBy")
				or player:GetAttribute("TumblestoneStunToken") then
				self.arrival, self.info = nil, nil
				self.screen:Hide()
				return
			end
			-- The event can arrive before the released rig and its floor replicate.
			if root and human and human.Health > 0 and floor and root.AssemblyRootPart
				and not root.Anchored and not root.AssemblyRootPart.Anchored
				and root:GetAttribute("SafeSpawnToken") == nil and root:GetAttribute("ArrivedDepartureId") == info.id then
				local withinDeck, aboveDeck = supportPosition(floor, root)
				if withinDeck and aboveDeck and needsToStand(human) then
					-- The owning client can still have the old fall state after the server release.
					human.Sit, human.PlatformStand = false, false
					human:ChangeState(Enum.HumanoidStateType.Running)
				end
				local supported = (withinDeck and aboveDeck) or (not withinDeck and human.FloorMaterial ~= Enum.Material.Air)
				local camera = workspace.CurrentCamera
				if supported and not needsToStand(human) and human.WalkSpeed > 0 and camera and camera.CameraSubject == human then
					self.arrival, self.info = nil, nil
					self.screen:Hide(true)
					return
				end
			end
			if os.clock() >= deadline then
				warn("[TruckDeparture] Arrival could not be confirmed on this client.")
				self.arrival, self.info = nil, nil
				self.screen:Hide()
				return
			end
			Run.Heartbeat:Wait()
		end
	end)
end
function Loader.new(player,readyRemote)
 local self=setmetatable({player=player,ready=readyRemote,closed={}},Loader)
 local remotes=RS:WaitForChild("GameRemotes");self.action=remotes:WaitForChild("TruckDepartureAction")
 self.onAction=function(verb)
  if self.info then self.action:FireServer(verb,self.info.id);self.screen:Set(self.info,verb=="Retry"and"RETRYING THE JOURNEY"or"RETURNING TO LOBBY",false)end
 end
 self.standardScreen=require(script.Parent.DepartureScreen).Create(player:WaitForChild("PlayerGui"),self.onAction)
 self.screen=self.standardScreen
 remotes:WaitForChild("TruckDeparture").OnClientEvent:Connect(function(info)self:Event(info)end)
 self.action:FireServer("Sync");return self
end
function Loader:Event(info)
 if type(info)~="table"or type(info.id)~="string"then return end
 if info.phase=="Arrived"or info.phase=="Cancelled"then
  self.closed[info.id]=true
  if self.info and self.info.id==info.id then
   self.active=nil
   if info.phase == "Cancelled" then
    self.arrival, self.info = nil, nil
    self.screen:Hide()
   else
    self:FinishArrival(info)
   end
  end;return
 end
 if self.closed[info.id]then return end
 if info.presentation=="Fixers"and not self.fixersScreen then
  self.fixersScreen=require(script.Parent.FixersArrivalScreen).Create(self.player:WaitForChild("PlayerGui"),self.onAction)
 end
 if info.presentation=="Underground" and not self.undergroundScreen then
  self.undergroundScreen=require(script.Parent.UndergroundArrival).Create(self.player:WaitForChild("PlayerGui"),self.onAction)
 end
 local selected=info.presentation=="Underground" and self.undergroundScreen
  or info.presentation=="Fixers"and self.fixersScreen or self.standardScreen
 if selected~=self.screen then
  self.screen:Hide()
  self.screen.Gui.Enabled=false
  self.screen=selected
 end
 if self.info and self.info.id==info.id and(info.attempt or 1)<(self.info.attempt or 1)then return end
 if self.active and self.active.failed and self.info and self.info.id==info.id and info.phase~="Retry"then
  self.info=info;self.screen.Team.Text=("TEAM READY  %d / %d"):format(info.ready or 0,info.total or 1)
  if info.phase=="Failed"then self.screen:Set(info,info.message or"LOADING NEEDS ANOTHER TRY",true)end;return
 end
 self.arrival=nil;self.info=info;self.screen:Show(info)
 if info.phase=="Failed"then if self.active then self.active.failed=true end;self.screen:Set(info,info.message or"LOADING NEEDS ANOTHER TRY",true)
 elseif info.phase=="Retry"then self.active=nil;self.screen:Set(info,"RETRYING THE JOURNEY",false)
 else self.screen:Set(info,info.phase=="Waiting"and"WAITING FOR YOUR TEAM"or(info.phase=="Boarding"and"BOARDING THE TRUCK"or"TRAVELLING THROUGH THE FOREST"),false)end
end
function Loader:Prepare(token,zone,position,supportId,info)
 if info and(self.closed[info.id]or(self.info and self.info.id==info.id and(info.attempt or 1)<(self.info.attempt or 1)))then return end
 local key=token..":"..tostring(info and info.attempt or 0)
 if self.active and self.active.key==key then return end
 if zone=="Lobby"and self.info and self.player:GetAttribute("DepartureId")==self.info.id then return end
 local op={key=key,token=token,started=os.clock()};self.active=op
 if info then
  if not self.info or self.info.id~=info.id then self:Event(info)else self.info=info end
  self.screen:Set(info,"PREPARING YOUR EXPEDITION",false)
 end
 local function current()return self.active==op and not op.failed end
 local function fail(message)
  if not current()then return end;op.failed=true
  if info then self.screen:Set(self.info or info,message,true);self.ready:FireServer(token,{id=info.id,attempt=info.attempt,ok=false})end
 end
 task.spawn(function()pcall(function()self.player:RequestStreamAroundAsync(position,6)end)end)
 task.spawn(function()
  -- The manifest is a visual preload hint. Only the replicated rig and solid floor gate movement.
  if info then task.spawn(function()
   while current()and os.clock()-op.started<info.timeout do
    local folder=RS:FindFirstChild(info.manifest)
    if folder and folder:GetAttribute("Ready")==true and #folder:GetChildren()>=(folder:GetAttribute("Expected")or math.huge)then
     pcall(function()CP:PreloadAsync(folder:GetChildren())end)
     return
    end
    task.wait(.1)
   end
  end)end
  local function stagedSpawn()
   local character = self.player.Character
   local human = character and character:FindFirstChildOfClass("Humanoid")
   local root = character and character:FindFirstChild("HumanoidRootPart")
   local floor = findSupport(zone, supportId)
   if not human or human.Health <= 0 or not root or not root.Anchored
    or root:GetAttribute("SafeSpawnToken") ~= token or (info and not character:GetAttribute("HazmatCharacter")) or not floor then return end

   -- The token and floor can replicate before the held root's position.
   local withinDeck, aboveDeck = supportPosition(floor, root)
   if (root.Position - position).Magnitude > 1.25 or not withinDeck or not aboveDeck then return end
   return root, floor
  end
  while current()and os.clock()-op.started<(info and info.timeout or 8)do
   local root, floor = stagedSpawn()
   if root then
    Run.Heartbeat:Wait()
    Run.Heartbeat:Wait()
    local currentRoot, currentFloor = stagedSpawn()
    if current() and root == currentRoot and floor == currentFloor then
     self.ready:FireServer(token,info and{id=info.id,attempt=info.attempt,ok=true}or nil)
     if info then self.screen:Set(self.info or info,"WAITING FOR YOUR TEAM",false)end
     return
    end
   end
   task.wait(.1)
  end
  if current()then fail("THE TRUCK IS STILL PREPARING. PLEASE RETRY.")end
 end)
end
return Loader
