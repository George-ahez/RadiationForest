-- Magma Wolf prototype: server owns selection checks, hits, cooldown and AI pause.
local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local RunService=game:GetService('RunService')
local CollectionService=game:GetService('CollectionService')
local TweenService=game:GetService('TweenService')
local Debris=game:GetService('Debris')
local Inventory=require(script.Parent:WaitForChild('OverallInventory'))
local Follower=require(script.Parent:WaitForChild('PetFollower'))
local Settings=require(ReplicatedStorage.Shared:WaitForChild('GameConfig')).MagmaWolfAbility
local Abilities={}

function Abilities.new(context)
	local service={}
	local bunny=require(script.Parent:WaitForChild('LightningBunnyAbilities')).new(context)
	function service:BunnyMovement(player,crouching)
		return bunny:MovementModifiers(player,crouching)
	end
	local enemies=setmetatable({},{__mode='k'})
	require(script.Parent:WaitForChild("ToastyPunchAbilities")).new(context,enemies)
	local nextReady,lastRequest={},{}
	local remotes=ReplicatedStorage:WaitForChild('GameRemotes')
	local function remote(name)
		local event=remotes:FindFirstChild(name) or Instance.new('RemoteEvent')
		event.Name,event.Parent=name,remotes
		return event
	end
	local request,feedback=remote('MagmaWolfStrike'),remote('MagmaWolfFeedback')
	local function clock() return workspace:GetServerTimeNow() end
	local function setAttribute(object,key,value)
		if object:GetAttribute(key)~=value then object:SetAttribute(key,value) end
	end
	local function petState(player)
		local pet=Inventory.EquippedPet(player)
		local equipped=pet~=nil and pet.speciesId=='MagmaWolf'
		local preview=RunService:IsStudio() and Settings.StudioTierBypass==true
			and player.UserId==Settings.StudioTierBypassUserId
		local unlocked=equipped and (preview or pet.evolutionTier>=Settings.UnlockTier)
		return pet,equipped,unlocked,preview
	end
	local function sync(player)
		local _,equipped,unlocked,preview=petState(player)
		setAttribute(player,'MagmaWolfEquipped',equipped)
		setAttribute(player,'MagmaWolfUnlocked',unlocked)
		setAttribute(player,'MagmaWolfStudioPreview',preview)
		setAttribute(player,'MagmaWolfInMission',Settings.Enabled and context.IsActive(player)==true)
		setAttribute(player,'MagmaWolfReadyAt',nextReady[player] or 0)
	end
	local function reply(player,message,kind)
		if player.Parent==Players then feedback:FireClient(player,{message=message,kind=kind,readyAt=nextReady[player] or 0}) end
	end
	function service:Register(model)
		if enemies[model] then return end
		enemies[model]={}
		model:SetAttribute('PetStaggerUntil',0)
		model:SetAttribute('PetStaggerImmuneUntil',0)
		model:SetAttribute('PetStrikeReservedUntil',0)
		CollectionService:AddTag(model,'PetStaggerable')
		model.Destroying:Once(function() enemies[model]=nil end)
	end
	function service:IsStaggered(model)
		return enemies[model]~=nil and (model:GetAttribute('PetStaggerUntil') or 0)>clock()
	end
	local function alive(player)
		local character=player.Character
		local root=character and character:FindFirstChild('HumanoidRootPart')
		local human=character and character:FindFirstChildOfClass('Humanoid')
		if not root or not human or human.Health<=0 then return nil end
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
		if not root then return nil,'You must be alive to command your wolf.' end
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
		if not visual or not visible(visual:GetBoundingBox().Position,target,point) then return nil,'Your wolf needs a clear path.' end
		if checkRecovery and math.max(target:GetAttribute('PetStaggerImmuneUntil') or 0,target:GetAttribute('PetStrikeReservedUntil') or 0)>clock() then
			return nil,'That creature is recovering. Choose another target.'
		end
		return point
	end
	local function impact(target,point)
		local highlight=Instance.new('Highlight')
		highlight.Name='MagmaStaggerFlash';highlight.Adornee=target
		highlight.DepthMode=Enum.HighlightDepthMode.Occluded
		highlight.FillColor=Color3.fromRGB(255,115,30);highlight.OutlineColor=Color3.fromRGB(255,205,97)
		highlight.FillTransparency=.45;highlight.OutlineTransparency=.15;highlight.Parent=target
		TweenService:Create(highlight,TweenInfo.new(.65),{FillTransparency=1,OutlineTransparency=1}):Play()
		Debris:AddItem(highlight,.75)
		local pulse=Instance.new('Part')
		pulse.Name='MagmaStrikePulse';pulse.Shape=Enum.PartType.Ball;pulse.Size=Vector3.one*.5
		pulse.Position=point;pulse.Anchored=true;pulse.CanCollide=false;pulse.CanTouch=false;pulse.CanQuery=false
		pulse.CastShadow=false;pulse.Material=Enum.Material.Neon;pulse.Color=Color3.fromRGB(255,128,36)
		pulse.Transparency=.35;pulse.Parent=context.World
		TweenService:Create(pulse,TweenInfo.new(.4),{Size=Vector3.one*3,Transparency=1}):Play()
		Debris:AddItem(pulse,.5)
	end
	request.OnServerEvent:Connect(function(player,target)
		local now=clock()
		if now-(lastRequest[player] or -math.huge)<.2 then return end
		lastRequest[player]=now
		sync(player)
		if not Settings.Enabled or not context.IsActive(player) then reply(player,'Use Ember Strike during an expedition.','blocked');return end
		local pet,equipped,unlocked=petState(player)
		if not equipped then reply(player,'Equip your Magma Wolf at Pet Management.','blocked');return end
		if not unlocked then reply(player,'Ember Strike unlocks at Tier 3.','blocked');return end
		if (nextReady[player] or 0)>now then return end
		local point,reason=targetValid(player,target,true)
		if not point then reply(player,reason,'blocked');return end
		if not Follower.Strike(player,target,Settings.Windup) then reply(player,'Your wolf is still catching up.','blocked');return end
		local character,runId=player.Character,context.RunId()
		local entry=enemies[target]
		local token={};entry.cast=token
		target:SetAttribute('PetStrikeReservedUntil',now+Settings.Windup+.15)
		nextReady[player]=now+Settings.Cooldown;sync(player)
		reply(player,'Ember Strike!','cast')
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
			impact(target,hitPoint)
			reply(player,'Creature staggered!','hit')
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
