-- Pet development is independent of egg/skin rarity. All pets use this curve.
local Progression = {}
Progression.MaxLevel = 100
Progression.SaveInterval = 120
Progression.ActiveXPPerMinute = {Casual=20, SCP=25}
-- Slow social-lobby progress; expedition XP stays the primary source.
Progression.ParkXP = {Enabled=true,IntervalSeconds=20,XPPerInterval=3}
Progression.ParkPlay={Enabled=true,SpeciesId="LightBunny",Duration=12,Cooldown=60,XP=3,MaxPlaymates=3,
 StartDistance=10,StayDistance=14,PlayRadius=4.6}

Progression.ParkHeadbutt={Enabled=true,Duration=8,Cooldown=60,XP=3,JoinDistance=16,StayDistance=21,QueueTimeout=60}

Progression.CompletionXP = {80,110,150,200,[5]=130,[7]=175}
Progression.CompletionMultiplier = {Casual=1, SCP=1.25}
Progression.CompletionXPPerActiveMinute = 8
Progression.MinimumCompletionActivity = 90
Progression.Tiers = {
	{Name="Tier 1",Level=1}, {Name="Tier 2",Level=10},
	{Name="Tier 3",Level=25}, {Name="Tier 4",Level=45},
	{Name="Tier 5",Level=70}, {Name="SCP MUTATION",Level=100},
}
local legacyTiers = {Common=1,Uncommon=2,Rare=3,Epic=4,Legendary=5,
	["SCP Mutation"]=6,["SCP MUTATION"]=6,SCP=6}
local function integer(value, fallback)
	if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then return fallback end
	return math.max(0,math.floor(value))
end
function Progression.TotalForLevel(level)
	local steps = math.clamp(integer(level,1),1,Progression.MaxLevel)-1
	return 120*steps + 6*steps*(steps-1)
end
function Progression.RequiredForLevel(level)
	if level >= Progression.MaxLevel then return 0 end
	return 120+12*(math.max(1,level)-1)
end
function Progression.Info(totalXP)
	totalXP = math.min(integer(totalXP,0),Progression.TotalForLevel(Progression.MaxLevel))
	local level = 1
	while level < Progression.MaxLevel and totalXP >= Progression.TotalForLevel(level+1) do level+=1 end
	local tier = 1
	for index,stage in ipairs(Progression.Tiers) do if level >= stage.Level then tier=index end end
	return {level=level,totalXP=totalXP,xp=totalXP-Progression.TotalForLevel(level),
		xpRequired=Progression.RequiredForLevel(level),evolution=Progression.Tiers[tier].Name,
		evolutionTier=tier,nextTier=Progression.Tiers[tier+1]}
end
function Progression.NormalizePet(pet)
	local result = table.clone(pet)
	local total = integer(pet.totalXP,-1)
	if total < 0 then
		total=Progression.TotalForLevel(integer(pet.level,1))+integer(pet.xp,0)
		local priorTier=legacyTiers[pet.evolution] or integer(pet.evolutionTier,1)
		priorTier=math.clamp(priorTier,1,#Progression.Tiers)
		total=math.max(total,Progression.TotalForLevel(Progression.Tiers[priorTier].Level))
		if legacyTiers[pet.evolution] then result.legacyEvolution=pet.evolution end
	end
	for key,value in pairs(Progression.Info(total)) do if key~="nextTier" then result[key]=value end end
	result.progressionVersion=1
	return result
end
function Progression.AddXP(pet, amount)
	local result=Progression.NormalizePet(pet)
	result.totalXP=math.min(result.totalXP+integer(amount,0),Progression.TotalForLevel(Progression.MaxLevel))
	return Progression.NormalizePet(result)
end
return Progression
