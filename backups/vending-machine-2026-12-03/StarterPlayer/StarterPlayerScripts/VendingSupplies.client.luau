-- Opens automatically only beside the vending machine in an active expedition truck.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local GuiService=game:GetService("GuiService")
local player=Players.LocalPlayer
local remotes=RS:WaitForChild("GameRemotes")
local UI=require(RS.Shared.CollectionStationUI)
local window=UI.Create("VendingMachineHUD","TRUCK SUPPLIES")
window.Gui.DisplayOrder=10
window.Status.Text="Spend Blops earned from fuel deposits. All purchased gear is removed before returning to the lobby."
local cards=require(RS.Shared:WaitForChild("VendingSuppliesUI")).Attach(window)
local dock=require(RS.Shared.CleanHUD).Get(player:WaitForChild("PlayerGui"))
local inMission,near,dismissed=false,false,false
local contextKey
local function close()
 near=false;dismissed=false;window.Panel.Visible=false
end
local function eligible()
 if not inMission or GuiService.MenuIsOpen then return false end
 local c=player.Character;local root=c and c:FindFirstChild("HumanoidRootPart");local human=c and c:FindFirstChildOfClass("Humanoid")
 if not root or not human or human.Health<=0 or player:GetAttribute("RescueState")or player:GetAttribute("BossGrabbedBy")
  or(player:GetAttribute("SpawnTransitionUntil")or 0)>workspace:GetServerTimeNow()then return false end
 local world=workspace:FindFirstChild("ForestFoundationWorld");local truck=world and world:FindFirstChild("SafeCabin")
 local floor=truck and truck:FindFirstChild("Floor");local machine=truck and truck:FindFirstChild("PurchaseFlareButton")
 if not floor or not machine then return false end
 local p=floor.CFrame:PointToObjectSpace(root.Position)
 if math.abs(p.X)>floor.Size.X*.5-.5 or math.abs(p.Z)>floor.Size.Z*.5-.25 or p.Y<.5 or p.Y>16 then return false end
 if(root.Position-machine.Position).Magnitude>(near and 10 or 8)or math.abs(root.Position.Y-machine.Position.Y)>4.5 then return false end
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances={c,machine};ray.RespectCanCollide=true
 return not workspace:Raycast(root.Position,machine.Position-root.Position,ray)
end
local function open()
 if not eligible()then return end
 dismissed=false;window.Body.CanvasPosition=Vector2.zero;window.Panel.Visible=true
end
window.Panel:GetPropertyChangedSignal("Visible"):Connect(function()
 if not window.Panel.Visible and near then dismissed=true end
end)

remotes.StateUpdate.OnClientEvent:Connect(function(state)
 local key=tostring(state.level)..":"..tostring(state.seed)
 inMission=state.inMission==true or(state.inMission==nil and(state.level or 0)>0)
 if contextKey~=key then contextKey=key;close()end
 if not inMission then close()end
end)
player.CharacterRemoving:Connect(close)
task.spawn(function()
 local ok,snapshot=pcall(function()return remotes:WaitForChild("GetExpeditionSupplyShop"):InvokeServer()end)
 if ok and type(snapshot)=="table"then inMission=snapshot.active==true end
 while window.Gui.Parent do
  local current=eligible()
  if not current then close()
  else
   near=true
   if not window.Panel.Visible and not dismissed and not dock:IsBlocked()then open()end
  end
  task.wait(.15)
 end
end)

