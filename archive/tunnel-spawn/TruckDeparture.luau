-- Party readiness barrier. Loading feedback cannot select a map, teleport or award anything.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local Settings=require(RS.Shared.GameConfig).TruckDeparture
local Departure={};Departure.__index=Departure
function Departure.new(context,spawn)
 local self=setmetatable({context=context,spawn=spawn,last={}},Departure)
 local event=context.Remotes:FindFirstChild("TruckDeparture")or Instance.new("RemoteEvent");event.Name="TruckDeparture";event.Parent=context.Remotes;self.event=event
 local action=context.Remotes:FindFirstChild("TruckDepartureAction")or Instance.new("RemoteEvent");action.Name="TruckDepartureAction";action.Parent=context.Remotes
 self.actionConnection=action.OnServerEvent:Connect(function(p,verb,id)self:Action(p,verb,id)end)
 self.leavingConnection=Players.PlayerRemoving:Connect(function(p)self.last[p]=nil;local g=self.group;if g then g.members[p]=nil;g.ready[p]=nil;g.attempts[p]=nil end end)
 return self
end
function Departure:Has(p)return self.group and self.group.members[p]==true end
function Departure:Info(p)
 local g=self.group;if not g or not g.members[p]then return end
 local ready,total=0,0;for member in pairs(g.members)do if member.Parent==Players then total+=1;if g.ready[member]then ready+=1 end end end
 local crew={};for member in pairs(g.members)do if member.Parent==Players then table.insert(crew,member.UserId)end end;table.sort(crew)
 return {id=g.id,title=g.title,mode=g.mode,presentation=g.presentation,crew=crew,crewDetails=g.crewDetails,cinematicStart=g.cinematicStart,cinematicDuration=g.cinematicDuration,ready=ready,total=total,manifest=g.folder.Name,attempt=g.attempts[p]or 1,
  minimum=Settings.MinimumSeconds,timeout=Settings.LoadTimeout,canRetry=not g.buildFailed and(g.attempts[p]or 1)<Settings.MaxAttempts}
end
function Departure:Send(p,phase,message)local info=self:Info(p);if info then info.phase=phase;info.message=message;self.event:FireClient(p,info)end end
function Departure:Broadcast(phase)for p in pairs(self.group and self.group.members or{})do self:Send(p,phase)end end
function Departure:Protect(p)
 local c=p.Character;if not c then return end
 local f=c:FindFirstChild("DepartureProtection")
 if not f then f=Instance.new("ForceField");f.Name="DepartureProtection";f.Visible=false;f.Parent=c end
 p:SetAttribute("SpawnTransitionUntil",workspace:GetServerTimeNow()+180)
 local root=c:FindFirstChild("HumanoidRootPart");if root then root.Anchored=true;self.group.held[p]=root end
end
function Departure:Begin(members,title,mode,presentation)
 self:End(false)
 local folder=Instance.new("Folder");folder.Name="Departure_"..Http:GenerateGUID(false);folder:SetAttribute("Ready",false);folder.Parent=RS
 local g={id=folder.Name,title=title,mode=mode,presentation=presentation,folder=folder,members={},ready={},attempts={},held={},attemptAt={},prompted={},started=os.clock()};self.group=g
 for _,p in ipairs(members)do g.members[p]=true;g.attempts[p]=1;g.attemptAt[p]=os.clock();p:SetAttribute("DepartureId",g.id);p:SetAttribute("DepartureReady",false);self:Protect(p)end
 if presentation=="Underground" and self.context.EntryCrewCard then
  g.crewDetails={}
  for _,p in ipairs(members) do g.crewDetails[tostring(p.UserId)]=self.context.EntryCrewCard(p) end
 end
 self:Broadcast("Boarding")
end
function Departure:Prepare()
 local g=self.group;if not g then return end
 require(script.Parent.DepartureAssets).Build(g.folder,self.context.EntryAssets())
end
function Departure:OnRequest(p,job)
 if not self:Has(p)or self.context.Zone(p)~="Run"then return end
 local g=self.group;g.ready[p]=false;job.departureId=g.id;job.character=p.Character
 p:SetAttribute("DepartureReady",false);self:Protect(p);self:Broadcast("Travelling")
end
function Departure:StagedJob(player, group)
	local job = self.spawn.jobs[player]
	if job and job.departureId == group.id and job.zone == "Run"
		and job.character and job.character:GetAttribute("HazmatCharacter")
		and self.spawn:StagedRig(player, job) then
		return job
	end
end

function Departure:Ready(p, job, report)
	local group = self.group
	if not group or group.buildFailed or not group.members[p] or type(report) ~= "table"
		or report.id ~= group.id or report.attempt ~= group.attempts[p] then return false end
	if not report.ok then
		group.ready[p] = false
		self:Send(p, "Failed", "Some expedition content could not load. Retry, or return to the lobby.")
		return false
	end
	if self:StagedJob(p, group) ~= job then return false end
	group.ready[p] = true
	p:SetAttribute("DepartureReady", true)
	self:Broadcast("Waiting")
	return true
end
function Departure:Action(p,verb,id)
 local g=self.group;if not g or not g.members[p]or p.Parent~=Players then return end
 local now=os.clock();if now-(self.last[p]or -math.huge)<1 then return end;self.last[p]=now
 if verb=="Sync"then self:Send(p,"Boarding");return end
 if id~=g.id then return end
 if verb=="Retry"and not g.buildFailed and g.attempts[p]<Settings.MaxAttempts then
  g.attempts[p]+=1;g.attemptAt[p]=now;g.prompted[p]=nil;g.ready[p]=false;p:SetAttribute("DepartureReady",false)
  local job=self.spawn.jobs[p];if job then job.ready=false end
  self:Send(p,"Retry");self.context.RetryEntry(p)
 elseif verb=="Return"then
  local ok,message=self.context.ReturnEntry(p,g.id)
  if not ok and self.group==g then self:Send(p,"Failed",message or"Return could not be confirmed. Please retry returning.")end
 end
end
function Departure:Await()
	local group = self.group
	if not group then return false end
	while self.group == group do
		local now = os.clock()
		local allStaged, total = true, 0
		for player in pairs(group.members) do
			if player.Parent ~= Players then continue end
			total += 1
			local job = self:StagedJob(player, group)
			local attemptAt = math.max(group.attemptAt[player] or group.started, job and job.stagedAt or 0)
			local waited = now - attemptAt
			local ready = job and group.ready[player] and job.ready
			-- A missing client report must not keep a safely staged rig anchored indefinitely.
			if not job or group.buildFailed or (not ready and waited < Settings.LoadTimeout) then
				allStaged = false
				if waited > Settings.LoadTimeout + 2 and not group.prompted[player] then
					group.prompted[player] = true
					self:Send(player, "Failed", "The truck could not finish preparing. Retry, or return to the lobby.")
				end
			end
		end
		if total == 0 then self:End(false); return false end
		if allStaged and group.presentation == "Fixers" then
			if not group.cinematicStart then
				group.cinematicDuration = require(RS.Shared.FixersArrivalConfig).Duration
				group.cinematicStart = workspace:GetServerTimeNow()
				group.cinematicEnds = now + group.cinematicDuration
				self:Broadcast("FixersIntro")
			elseif now >= group.cinematicEnds and self:End(true) then return true end
		elseif allStaged and now - group.started >= Settings.MinimumSeconds and self:End(true) then return true end
		if now - group.started > Settings.MaxTotalWait and not group.abortAttempted then
			group.abortAttempted = true
			for player in pairs(group.members) do
				if player.Parent == Players then self.context.ReturnEntry(player, group.id); break end
			end
		end
		task.wait(.1)
	end
	return false
end
function Departure:End(success)
 local g = self.group
 if not g then return false end
 local packets = {}
 for p in pairs(g.members) do
  if p.Parent ~= Players then continue end
  local info = self:Info(p)
  if success then
   local job = self:StagedJob(p, g)
   if not job then return false end
   info.supportId = job.floor:GetAttribute("SpawnSupportId")
  end
  packets[p] = info
 end
 self.group = nil
 -- Release every placement before telling the clients to end the intro.
 for p in pairs(g.members) do
  p:SetAttribute("DepartureId", nil);p:SetAttribute("DepartureReady", nil)
  if success and packets[p] then
   local job = self.spawn.jobs[p]
   if not job.ready then warn("[TruckDeparture] Released a staged player after the readiness wait expired.") end
   self.spawn:Release(p, job)
  else
   self.spawn:Cancel(p)
  end
  local root=g.held[p]
  if root and root.Parent and not root:GetAttribute("SafeSpawnToken")and not p:GetAttribute("RescueState")and not p:GetAttribute("BossGrabbedBy")then root.Anchored=false end
  local c=p.Character;local f=c and c:FindFirstChild("DepartureProtection")
  if f then task.delay(success and .8 or 0,function()if f.Parent and not p:GetAttribute("DepartureId")then f:Destroy()end end)end
 end
 for p,info in pairs(packets)do info.phase=success and"Arrived"or"Cancelled";self.event:FireClient(p,info)end
 g.folder:Destroy()
 return true
end
function Departure:Destroy()self:End(false);self.actionConnection:Disconnect();self.leavingConnection:Disconnect()end
return Departure
