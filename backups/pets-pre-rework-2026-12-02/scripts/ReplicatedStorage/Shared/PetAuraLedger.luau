-- Pure profile operations, called inside the existing atomic inventory write.
local Catalog=require(script.Parent.PetAuraCatalog)
local Ledger={}
function Ledger.Normalize(profile)
 assert(profile.petAuras==nil or type(profile.petAuras)=="table","Invalid saved pet auras")
 profile.petAuras=table.clone(profile.petAuras or{})
 for id,owned in pairs(profile.petAuras)do assert(type(id)=="string"and #id<=50 and owned==true,"Invalid saved aura ownership")end
 local selected=profile.equippedPetAura
 assert(selected==nil or(type(selected)=="string"and profile.petAuras[selected]==true),"Invalid equipped pet aura")
 return profile
end
function Ledger.Purchase(profile,id)
 local item=Catalog.Items[id];if not item then return false,"Unknown aura."end
 if profile.petAuras[id]then return true,"You already own this aura. Equip it whenever you like."end
 assert(type(profile.essence)=="number"and profile.essence==profile.essence and profile.essence>=0 and profile.essence<math.huge,"Invalid Essence balance")
 if profile.essence<item.Price then return false,("You need %d Essence for this aura."):format(item.Price)end
 profile.essence-=item.Price;profile.petAuras[id]=true;profile.equippedPetAura=id
 return true,item.Name.." purchased and equipped!"
end
function Ledger.Equip(profile,id)
 if id==""then profile.equippedPetAura=nil;return true,"Aura removed. Your owned colours are kept."end
 if not Catalog.Items[id]or not profile.petAuras[id]then return false,"Purchase this aura first."end
 profile.equippedPetAura=id;return true,Catalog.Items[id].Name.." equipped."
end
return Ledger
