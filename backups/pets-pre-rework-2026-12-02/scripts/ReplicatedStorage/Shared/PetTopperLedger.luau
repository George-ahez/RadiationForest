-- Pure permanent-topper profile operations; call inside the existing atomic inventory write.
local Catalog=require(script.Parent.PetTopperCatalog)
local Ledger={}
function Ledger.Normalize(profile)
	assert(profile.petToppers==nil or type(profile.petToppers)=="table","Invalid saved pet toppers")
	profile.petToppers=table.clone(profile.petToppers or {})
	for id,owned in pairs(profile.petToppers)do
		assert(type(id)=="string"and #id<=50 and owned==true,"Invalid saved topper ownership")
	end
	local selected=profile.equippedPetTopper
	assert(selected==nil or(type(selected)=="string"and profile.petToppers[selected]==true),"Invalid equipped pet topper")
	return profile
end
function Ledger.Purchase(profile,id)
	local item=Catalog.Items[id]
	if not item then return false,"Unknown topper."end
	if profile.petToppers[id]then return true,"You already own this topper. Equip it whenever you like."end
	assert(type(profile.essence)=="number"and profile.essence==profile.essence and profile.essence>=0 and profile.essence<math.huge,"Invalid Essence balance")
	if profile.essence<item.Price then return false,("You need %d Essence for this topper."):format(item.Price)end
	profile.essence-=item.Price
	profile.petToppers[id]=true
	profile.equippedPetTopper=id
	return true,item.Name.." purchased and equipped!"
end
function Ledger.Equip(profile,id)
	if id==""then profile.equippedPetTopper=nil;return true,"Topper removed. Your owned cosmetics are kept."end
	if not Catalog.Items[id]or not profile.petToppers[id]then return false,"Purchase this topper first."end
	profile.equippedPetTopper=id
	return true,Catalog.Items[id].Name.." equipped."
end
return Ledger