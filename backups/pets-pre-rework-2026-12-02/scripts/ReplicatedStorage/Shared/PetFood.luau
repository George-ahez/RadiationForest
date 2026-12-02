-- Per-pet food timers affect earned XP only. One active effect; no refresh/stack.
local Food={}
Food.RedBerry={Name='Forest Berry',Bonus=.20,Duration=15*60}
Food.SCPFruit={Name='SCP Fruit',Bonus=.50,Duration=30*60}
function Food.IsItem(id)return id=='RedBerry'or id=='SCPFruit'end
function Food.Active(pet,now)
 local boost=pet and pet.foodBoost
 if boost and boost.expiresAt>(now or os.time())then return boost end
end
function Food.XP(pet,amount,now)
 local boost=Food.Active(pet,now);local definition=boost and Food[boost.itemId]
 return math.floor(amount*(1+(type(definition)=='table'and definition.Bonus or 0))+.000001)
end
-- Pure transaction helper; caller rechecks server lobby eligibility inside UpdateAsync.
function Food.ApplyFeed(profile,petId,itemId,requestId,now,maxLevel)
 if not Food.IsItem(itemId)then return false end
 profile.petFoodReceipts=profile.petFoodReceipts or {}
 local receipt=profile.petFoodReceipts[requestId]
 if receipt then return receipt.petId==petId and receipt.itemId==itemId end
 local pet=profile.pets[petId];local count=profile.lootBag[itemId]or 0
 if not pet or Food.Active(pet,now)or pet.level>=maxLevel or count<1 then return false end
 profile.lootBag[itemId]=count-1
 pet.foodBoost={itemId=itemId,startedAt=now,expiresAt=now+Food[itemId].Duration}
 profile.petFoodReceipts[requestId]={petId=petId,itemId=itemId,at=now}
 local receipts={}
 for id,r in pairs(profile.petFoodReceipts)do if id~=requestId then table.insert(receipts,{id=id,at=r.at})end end
 table.sort(receipts,function(a,b)if a.at==b.at then return a.id<b.id end;return a.at>b.at end)
 for i=128,#receipts do profile.petFoodReceipts[receipts[i].id]=nil end
 profile.updatedAt=now
 return true
end
return Food
