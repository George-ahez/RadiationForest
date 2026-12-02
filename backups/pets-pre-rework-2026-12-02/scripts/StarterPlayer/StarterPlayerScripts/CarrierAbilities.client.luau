local Players=game:GetService('Players')
local RS=game:GetService('ReplicatedStorage')
local Run=game:GetService('RunService')
local Input=game:GetService('UserInputService')
local Tags=game:GetService('CollectionService')
local p=Players.LocalPlayer
local request=RS:WaitForChild('GameRemotes'):WaitForChild('CarrierRequest')
local Rules=require(RS.Shared:WaitForChild('CarrierRules'))
local selected
local function send(action,arg)
 if action=='Fetch'then arg=selected end
 if action=='Rescue'and p:GetAttribute('PetCarryingPlayerUserId')then action='DropRescue'end
 request:FireServer(action,arg)
end
local view=require(RS.Shared:WaitForChild('CarrierView')).Build(p:WaitForChild('PlayerGui'),send)
local marker=Instance.new('Highlight');marker.Name='CarrierFetchTarget';marker.DepthMode=Enum.HighlightDepthMode.Occluded
marker.FillTransparency=.9;marker.OutlineColor=Color3.fromRGB(90,229,220);marker.Enabled=false;marker.Parent=workspace
local function target(root)
 local camera=workspace.CurrentCamera;if not camera or not root then return nil end
 local best,score=nil,math.huge
 for _,model in ipairs(Tags:GetTagged('CarrierSupplyDrop'))do
  if not model:IsA('Model')or not model:IsDescendantOf(workspace)or not model.PrimaryPart then continue end
  local point=model.PrimaryPart.Position;local delta=point-root.Position
  if delta.Magnitude>Rules.FetchRange then continue end
  local screen,on=camera:WorldToViewportPoint(point);if not on then continue end
  local aim=(Vector2.new(screen.X,screen.Y)-camera.ViewportSize*.5).Magnitude/math.max(1,camera.ViewportSize.Y)
  if aim>.45 then continue end
  local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.RespectCanCollide=true
  ray.FilterDescendantsInstances={p.Character,model,workspace:FindFirstChild('PetCompanions')or model}
  if workspace:Raycast(root.Position,point-root.Position,ray)then continue end
  local s=aim+delta.Magnitude/Rules.FetchRange*.15
  if s<score then best,score=model,s end
 end
 return best
end
Input.InputBegan:Connect(function(key,processed)
 if processed or Input:GetFocusedTextBox()or not view.Root.Visible then return end
 if key.KeyCode==Enum.KeyCode.K then view:Open(not view.Panel.Visible)
 elseif key.KeyCode==Enum.KeyCode.Q then send('Fetch')
 elseif key.KeyCode==Enum.KeyCode.R then send('Rescue')end
end)
local elapsed=0
Run.RenderStepped:Connect(function(dt)
 elapsed+=dt;if elapsed<.1 then return end;elapsed=0
 local c=p.Character;local h=c and c:FindFirstChildOfClass('Humanoid');local root=c and c:FindFirstChild('HumanoidRootPart')
 local visible=p:GetAttribute('CarrierInMission')==true and h~=nil and h.Health>0
 local capacity=p:GetAttribute('CarrierCapacity')or 0
 local pockets={p:GetAttribute('CarrierPocket1'),p:GetAttribute('CarrierPocket2')}
 selected=visible and p:GetAttribute('CarrierFetchUnlocked')and not p:GetAttribute('CarrierFetching')
  and not p:GetAttribute('PetCarryingPlayerUserId')and #pockets<capacity and target(root)or nil
 marker.Adornee=selected;marker.Enabled=selected~=nil
 local camera=workspace.CurrentCamera
 view:Update({visible=visible,capacity=capacity,pockets=pockets,fetchUnlocked=p:GetAttribute('CarrierFetchUnlocked'),
 rescueUnlocked=p:GetAttribute('CarrierRescueUnlocked'),fetching=p:GetAttribute('CarrierFetching'),
 carrying=p:GetAttribute('PetCarryingPlayerUserId'),cooldown=math.max(0,(p:GetAttribute('CarrierFetchReadyAt')or 0)-workspace:GetServerTimeNow()),
 hint=selected and'Aim at highlighted supply · FETCH retrieves it.'or nil},Input.TouchEnabled,camera and camera.ViewportSize or Vector2.new(1280,720))
end)
