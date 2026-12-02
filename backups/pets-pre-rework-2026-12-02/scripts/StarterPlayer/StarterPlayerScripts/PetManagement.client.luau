-- Private class-based pet management. The server still validates and saves every action.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local HttpService=game:GetService("HttpService")
local shared=ReplicatedStorage:WaitForChild("Shared")
local remotes=ReplicatedStorage:WaitForChild("GameRemotes")
local UI=require(shared:WaitForChild("CollectionStationUI"))
local View=require(shared:WaitForChild("PetManagementView"))
local window
local pending,retryFeed=false,nil
local function request(remoteName,args,requestId)
 if pending then return end
 pending=true;window:SetBusy(true,retryFeed and retryFeed.petId)
 local ok,result=pcall(function()return remotes:WaitForChild(remoteName):InvokeServer(table.unpack(args))end)
 pending=false
 if requestId then
  if not ok or type(result)~="table" or result.retryable then retryFeed={petId=args[1],id=requestId}else retryFeed=nil end
 end
 if ok and type(result)=="table" then
  if result.snapshot then window:Render(result.snapshot)end
  window:Notify(result.message or "Pet updated.")
 else
  window:Notify(requestId and "Feeding could not be confirmed. Retry checks the same feeding without spending twice." or "Could not save that change. Please try again.")
 end
 window:SetBusy(false,retryFeed and retryFeed.petId)
end
window=View.Build(Players.LocalPlayer:WaitForChild("PlayerGui"),{
 Equip=function(id)
  if pending or window.Snapshot.status~="ready" or not window.Snapshot.hasProfile then return end
  request("SetFollowingPet",{window.Snapshot.equippedPetId==id and "" or id})
 end,
 Facing=function(id,enabled)
  if pending or window.Snapshot.equippedPetId~=id then return end
  request("SetPetLookAtOwner",{id,enabled})
 end,
 Feed=function(id)
  if pending then return end
  local attempt=retryFeed or {petId=id,id=HttpService:GenerateGUID(false)}
  request("FeedPetBerry",{attempt.petId,attempt.id},attempt.id)
 end,
})
remotes:WaitForChild("PetInventoryUpdate").OnClientEvent:Connect(function(value)window:Render(value)end)
remotes:WaitForChild("OpenPetManagement").OnClientEvent:Connect(function(value)
 window:Render(value);window:SetVisible(true)
end)
remotes:WaitForChild("OpenEggManagement").OnClientEvent:Connect(function()window:SetVisible(false)end)
local openedFromLobby=false
UI.BindStation(window,"PetManagementTent","PetCollectionTerminal",function()return openedFromLobby end)

task.spawn(function()
 local shortcuts=Players.LocalPlayer.PlayerGui:WaitForChild("LobbyCompanionHUD")
 local function syncShortcut()
  if shortcuts:GetAttribute("OpenSection")~="Pets" or not shortcuts.Enabled then
   if openedFromLobby then
    openedFromLobby=false
    window:SetVisible(false)
   end
   return
  end
  openedFromLobby=true
  window:SetVisible(true)
  local ok,value=pcall(function()return remotes:GetPetInventoryBag():InvokeServer()end)
  if ok and openedFromLobby and shortcuts:GetAttribute("OpenSection")=="Pets" then window:Render(value) end
 end
 shortcuts:GetAttributeChangedSignal("OpenSection"):Connect(syncShortcut)
 shortcuts:GetPropertyChangedSignal("Enabled"):Connect(syncShortcut)
 window.Panel:GetPropertyChangedSignal("Visible"):Connect(function()
  if openedFromLobby and not window.Panel.Visible then
   openedFromLobby=false
   if shortcuts:GetAttribute("OpenSection")=="Pets" then shortcuts:SetAttribute("OpenSection",nil) end
  end
 end)
 syncShortcut()
end)
