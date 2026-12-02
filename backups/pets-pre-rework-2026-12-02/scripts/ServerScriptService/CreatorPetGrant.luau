-- Private creator grant. Original pet records and receipts save atomically.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("GameConfig"))
local Progression = require(Shared:WaitForChild("PetProgression"))
local PetCatalog = require(Shared:WaitForChild("PetCatalog"))
local EggCatalog = require(Shared:WaitForChild("EggCatalog"))
local Pools = require(Shared:WaitForChild("EggHatchPools"))
assert(RunService:IsServer(), "CreatorPetGrant is server-only")

local Grant = {}
-- Preserve the previous Wolf/Bunny receipt; this version also covers Void Bear.
Grant.Id = "CreatorMaxAllPets_Oct25_v2"
local OWNER_USER_ID = 11107924559

local function allowed(settings, userId)
	return settings and settings.Enabled == true and settings.UserId == OWNER_USER_ID
		and userId == OWNER_USER_ID
end

function Grant.IsEligible(userId)
	return allowed(Config.CreatorMaxPets, userId) == true
end

function Grant.HasUnlimitedEggs(userId)
	return allowed(Config.CreatorInfiniteEggs, userId) == true
end

local function copy(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = copy(item) end
	return result
end

local function receipts(profile)
	if profile.creatorPetGrants ~= nil and type(profile.creatorPetGrants) ~= "table" then
		error("Invalid creator grant receipts; refusing to overwrite collection")
	end
	return profile.creatorPetGrants or {}
end

function Grant.NeedsGrant(userId, profile)
	if not Grant.IsEligible(userId) then return false end
	if type(profile.creatorPetGrants) ~= "table" or profile.creatorPetGrants[Grant.Id] == nil then return true end
	local owned = {}
	for _, pet in pairs(profile.pets) do
		owned[pet.speciesId] = true
		if Progression.NormalizePet(pet).level < Progression.MaxLevel then return true end
	end
	for _, eggId in ipairs(EggCatalog.Order) do
		local egg = EggCatalog.Items[eggId]
		for _,option in ipairs(Pools.Options(egg))do
			if not owned[option.PetSpeciesId]then return true end
		end
	end
	return false
end

function Grant.Apply(userId, profile, timestamp)
	if not Grant.IsEligible(userId) then return profile end
	local prior = receipts(profile)
	local saved = prior[Grant.Id]
	if saved ~= nil and (type(saved) ~= "table" or type(saved.originalPets) ~= "table"
		or type(saved.createdPetIds) ~= "table") then error("Invalid creator pet backup") end
	local receipt = saved and copy(saved) or {
		version=2, userId=userId, appliedAt=timestamp, originalPets={}, createdPetIds={},
		originalEquippedPetId=profile.equippedPetId, maxLevel=Progression.MaxLevel,
	}
	local created = {}; for _, id in ipairs(receipt.createdPetIds) do created[id] = true end
	local pets, owned = table.clone(profile.pets), {}
	for id, pet in pairs(pets) do
		owned[pet.speciesId] = id
		if Progression.NormalizePet(pet).level < Progression.MaxLevel then
			if not created[id] and receipt.originalPets[id] == nil then receipt.originalPets[id] = copy(pet) end
			local upgraded = table.clone(pet)
			upgraded.totalXP = Progression.TotalForLevel(Progression.MaxLevel)
			pets[id] = Progression.NormalizePet(upgraded)
		end
	end
	for _,eggId in ipairs(EggCatalog.Order)do
		local egg=EggCatalog.Items[eggId]
		for _,option in ipairs(Pools.Options(egg))do
			local speciesId=option.PetSpeciesId
			local species=PetCatalog[speciesId]
			if species and not owned[speciesId]then
				local id=Grant.Id.."_"..speciesId
				assert(pets[id]==nil,"Creator grant pet ID collision")
				pets[id]=Progression.NormalizePet({speciesId=speciesId,displayName=species.Name,
					family=species.Family,class=species.Class,variant=option.Variant,rarity=option.Tier,
					hatchedAt=timestamp,creatorGrantId=Grant.Id,totalXP=Progression.TotalForLevel(Progression.MaxLevel)})
				owned[speciesId]=id;table.insert(receipt.createdPetIds,id)
			end
		end
	end
	receipt.updatedAt = timestamp
	profile.pets = pets
	profile.creatorPetGrants = table.clone(prior)
	profile.creatorPetGrants[Grant.Id] = receipt
	return profile
end

return Grant
