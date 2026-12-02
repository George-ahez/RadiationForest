-- Toasty targeted punch: server validates all hits; shares stagger registration and immunity with Wolf.
local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local RunService=game:GetService('RunService')
local TweenService=game:GetService('TweenService')
local Debris=game:GetService('Debris')
local Inventory=require(script.Parent:WaitForChild('OverallInventory'))
local Follower=require(script.Parent:WaitForChild('PetFollower'))
local Settings=require(ReplicatedStorage.Shared:WaitForChild('GameConfig')).ToastyPunchAbility
local Abilities={}

function Abilities.new(context,enemies)
	local service={}
	assert(type(enemies)=="table","Shared enemy registry required")
	local nextReady,lastRequest={},{}
	local remotes=ReplicatedStorage:WaitForChild('GameRemotes')
	local function remote(name)
		local event=remotes:FindFirstChild(name) or Instance.new('RemoteEvent')
		event.Name,event.Parent=name,remotes
		return event
	end
	local request,feedback=remote('ToastyStrike'),remote('ToastyFeedback')
	local function clock() return workspace:GetServerTimeNow() end
	local function setAttribute(object,key,value)
		if object:GetAttribute(key)~=value then object:SetAttribute(key,value) end
	end
	local function petState(player)
		local pet=Inventory.EquippedPet(player)
		local equipped=pet~=nil and pet.speciesId=='Toasty'
		local preview=RunService:IsStudio() and Settings.StudioTierBypass==true
			and player.UserId==Settings.StudioTierBypassUserId
		local unlocked=equipped and (preview or pet.evolutionTier>=Settings.UnlockTier)
		return pet,equipped,unlocked,preview
	end
	local function sync(player)
		local _,equipped,unlocked,preview=petState(player)
		setAttribute(player,'ToastyEquipped',equipped)
		setAttribute(player,'ToastyUnlocked',unlocked)
		setAttribute(player,'ToastyStudioPreview',preview)
		setAttribute(player,'ToastyInMission',Settings.Enabled and context.IsActive(player)==true)
		setAttribute(player,'ToastyReadyAt',nextReady[player] or 0)
	end
	local function reply(player,message,kind)
		if player.Parent==Players then feedback:FireClient(player,{message=message,kind=kind,readyAt=nextReady[player] or 0}) end
	end
	local function alive(player)
		local character=player.Character
		local root=character and character:FindFirstChild('HumanoidRootPart')
		local human=character and character:FindFirstChildOfClass('Humanoid')
		if not root or not human or human.Health<=0 or player:GetAttribute('RescueState') or player:GetAttribute('BossGrabbedBy')
			or (tonumber(player:GetAttribute('SpawnTransitionUntil')) or 0)>clock() then return nil end
		return root
	end
	local function visible(origin,target,point)
		local ignored={target}
		local companions=workspace:FindFirstChild('PetCompanions')
		if companions then table.insert(ignored,companions) end
		for _,player in ipairs(Players:GetPlayers()) do if player.Character then table.insert(ignored,player.Character) end end
		local rays=RaycastParams.new()
		rays.FilterType=Enum.RaycastFilterType.Exclude;rays.FilterDescendantsInstances=ignored;rays.IgnoreWater=true
		return workspace:Raycast(origin,point-origin,rays)==nil
	end
	local function targetValid(player,target,checkRecovery)
		if typeof(target)~='Instance' or not target:IsA('Model') or not enemies[target]
			or not target:IsDescendantOf(context.World) or target:GetAttribute('PetStaggerImmune')==true then return nil,'Aim at a creature in front of you.' end
		local human=target:FindFirstChildOfClass('Humanoid')
		if human and human.Health<=0 then return nil,'That creature is no longer active.' end
		local root=alive(player)
		if not root then return nil,'You must be alive to command Toasty.' end
		local point=target:GetBoundingBox().Position
		local delta=point-root.Position
		if delta.Magnitude>Settings.Range or context.IsSafe(root.Position) or context.IsSafe(point) then
			return nil,'Move outside the truck and closer to the creature.'
		end
		local flat=Vector3.new(delta.X,0,delta.Z)
		local forward=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
		if flat.Magnitude>3 and (forward.Magnitude<.01 or forward.Unit:Dot(flat.Unit)<Settings.AimDot) then
			return nil,'Face the creature to target it.'
		end
		if not visible(root.Position+Vector3.new(0,1.5,0),target,point) then return nil,'The creature is behind cover.' end
		local visual=Follower.GetVisual(player)
		if not visual or not visible(visual:GetBoundingBox().Position,target,point) then return nil,'Toasty needs a clear path.' end
		if checkRecovery and math.max(target:GetAttribute('PetStaggerImmuneUntil') or 0,target:GetAttribute('PetStrikeReservedUntil') or 0)>clock() then
			return nil,'That creature is recovering. Choose another target.'
		end
		return point
	end
	local function impact(target,point,player)
		local root=alive(player);if not root then return end
		local direction=point-root.Position
		direction=direction.Magnitude>.01 and direction.Unit or root.CFrame.LookVector
		local frame=CFrame.lookAt(point-direction*.5,point+direction)
		-- A red glove jabs into the target, then a small circular hit burst expands and fades.
		local function piece(name,size,offset,color,shape)
			local p=Instance.new('Part');p.Name=name;p.Size=size;p.Shape=shape or Enum.PartType.Block
			p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
			p.Color=color;p.Material=Enum.Material.SmoothPlastic
			p.CFrame=frame*CFrame.new(0,0,1.2)*offset;p.Parent=context.World
			TweenService:Create(p,TweenInfo.new(.1),{CFrame=frame*offset}):Play()
			task.delay(.13,function()if p.Parent then TweenService:Create(p,TweenInfo.new(.22),{Transparency=1}):Play() end end)
			Debris:AddItem(p,.45);return p
		end
		piece('ToastyPunchGlove',Vector3.new(.85,.8,1),CFrame.identity,Color3.fromRGB(219,43,48),Enum.PartType.Ball)
		piece('ToastyPunchThumb',Vector3.new(.38,.42,.52),CFrame.new(.42,-.15,.1),Color3.fromRGB(237,57,62),Enum.PartType.Ball)
		piece('ToastyPunchCuff',Vector3.new(.6,.5,.35),CFrame.new(0,0,.52),Color3.fromRGB(167,29,37))
		for i=1,12 do
			local angle=i*math.pi/6
			local radial=Vector3.new(math.cos(angle),math.sin(angle),0)
			local p=Instance.new('Part');p.Name='ToastyPunchRing';p.Size=Vector3.new(.32,.1,.08)
			p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
			p.Material=Enum.Material.Neon;p.Color=Color3.fromRGB(255,211,146)
			p.CFrame=frame*CFrame.new(radial*.55)*CFrame.Angles(0,0,angle+math.pi*.5);p.Parent=context.World
			TweenService:Create(p,TweenInfo.new(.3),{CFrame=frame*CFrame.new(radial*1.45)*CFrame.Angles(0,0,angle+math.pi*.5),Transparency=1,Size=Vector3.new(.4,.07,.05)}):Play()
			Debris:AddItem(p,.4)
		end
	end
	request.OnServerEvent:Connect(function(player,target)
		local now=clock()
		if now-(lastRequest[player] or -math.huge)<.2 then return end
		lastRequest[player]=now
		sync(player)
		if not Settings.Enabled or not context.IsActive(player) then reply(player,'Use Toasty Punch during an expedition.','blocked');return end
		local pet,equipped,unlocked=petState(player)
		if not equipped then reply(player,'Equip Toasty at Pet Management.','blocked');return end
		if not unlocked then reply(player,'Toasty Punch unlocks at Tier 3.','blocked');return end
		if (nextReady[player] or 0)>now then return end
		local point,reason=targetValid(player,target,true)
		if not point then reply(player,reason,'blocked');return end
		if not Follower.Strike(player,target,Settings.Windup) then reply(player,'Toasty is still catching up.','blocked');return end
		local character,runId=player.Character,context.RunId()
		local entry=enemies[target]
		local token={};entry.cast=token
		target:SetAttribute('PetStrikeReservedUntil',now+Settings.Windup+.15)
		nextReady[player]=now+Settings.Cooldown;sync(player)
		reply(player,'Toasty Punch!','cast')
		task.delay(Settings.Windup,function()
			local currentPet=Inventory.EquippedPet(player)
			if player.Parent~=Players or player.Character~=character or not context.IsActive(player)
				or context.RunId()~=runId or not currentPet or currentPet.id~=pet.id
				or enemies[target]~=entry or entry.cast~=token then return end
			local hitPoint=targetValid(player,target,false)
			if not hitPoint then reply(player,'Strike missed: target moved or reached cover.','miss');return end
			local hitAt=clock()
			target:SetAttribute('PetStaggerUntil',hitAt+Settings.StaggerSeconds)
			target:SetAttribute('PetStaggerImmuneUntil',hitAt+Settings.StaggerSeconds+Settings.RecoverySeconds)
			target:SetAttribute('HuntState','Staggered')
			impact(target,hitPoint,player)
			reply(player,'Toasty landed a punch!','hit')
		end)
	end)
	local elapsed=0
	RunService.Heartbeat:Connect(function(dt)
		elapsed+=dt;if elapsed<.5 then return end;elapsed=0
		for _,player in ipairs(Players:GetPlayers()) do sync(player) end
	end)
	Players.PlayerRemoving:Connect(function(player) nextReady[player]=nil;lastRequest[player]=nil end)
	return service
end
return Abilities
