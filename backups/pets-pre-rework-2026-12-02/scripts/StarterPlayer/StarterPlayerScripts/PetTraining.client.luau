-- Compact earned-XP feedback. Saved progress and the full bar live at Pet Management.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local gui=Instance.new("ScreenGui")
gui.Name,gui.ResetOnSpawn,gui.DisplayOrder="PetTrainingFeedback",false,7
gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel")
label.Name,label.AnchorPoint="EarnedXP",Vector2.new(0.5,0)
label.Position,label.Size=UDim2.fromScale(0.5,0.16),UDim2.new(0.7,0,0,54)
label.BackgroundTransparency,label.TextWrapped,label.TextSize=1,true,15
label.Font,label.TextColor3=Enum.Font.GothamBold,Color3.fromRGB(177,247,213)
label.TextStrokeColor3,label.TextStrokeTransparency=Color3.fromRGB(16,25,27),0.25
label.Visible,label.Parent=false,gui
local cap=Instance.new("UISizeConstraint");cap.MaxSize=Vector2.new(520,64);cap.Parent=label
local function parkPopup(value)
 local folder=workspace:FindFirstChild("PetCompanions")
 local model
 if folder then
  for _,m in ipairs(folder:GetChildren())do
   if m:IsA("Model")and m:GetAttribute("OwnerUserId")==Players.LocalPlayer.UserId and m:GetAttribute("PetId")==value.petId then model=m;break end
  end
 end
 local part=model and(model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true))
 if not part then return false end
 local bounds,size=model:GetBoundingBox()
 local offset=Vector3.new(0,bounds.Position.Y+size.Y*.5-part.Position.Y+.8,0)
 local bubble=Instance.new("BillboardGui");bubble.Name="PetParkXPPopup";bubble.Adornee=part
 bubble.Size=UDim2.fromOffset(140,48);bubble.StudsOffsetWorldSpace=offset
 bubble.AlwaysOnTop=true;bubble.MaxDistance=70;bubble.Parent=Players.LocalPlayer.PlayerGui
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1
 text.Font=Enum.Font.GothamBold;text.TextSize=22;text.TextColor3=Color3.fromRGB(177,247,213)
 text.TextStrokeColor3=Color3.fromRGB(16,25,27);text.TextStrokeTransparency=.25
 text.Text=("+%d XP"):format(value.amount or 0);text.Parent=bubble
 local scale=Instance.new("UIScale");scale.Scale=.82;scale.Parent=text
 TweenService:Create(scale,TweenInfo.new(.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
 TweenService:Create(bubble,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{StudsOffsetWorldSpace=offset+Vector3.new(0,1.1,0)}):Play()
 task.delay(.7,function()
  if not bubble.Parent then return end
  local fade=TweenService:Create(text,TweenInfo.new(.9),{TextTransparency=1,TextStrokeTransparency=1})
  fade.Completed:Once(function()bubble:Destroy()end);fade:Play()
 end)
 return true
end

local generation,tween=0,nil
ReplicatedStorage:WaitForChild("GameRemotes"):WaitForChild("PetXPUpdate").OnClientEvent:Connect(function(value)
	if type(value)~="table" then return end
 if type(value.reason)=="string"and value.reason:sub(1,8)=="Pet park"then
  local shown=parkPopup(value)
  if shown and not value.levelUp and not value.tierUp then return end
 end
	generation+=1;local current=generation
	if tween then tween:Cancel() end
	label.TextTransparency,label.TextStrokeTransparency,label.Visible=0,0.25,true
	local title=value.tierUp and (value.evolution .. " REACHED!") or (value.levelUp and ("LEVEL " .. value.level .. "!") or value.reason or "Exploration")
	label.Text=("%s · +%d PET XP\n%s"):format(value.name or "Companion",value.amount or 0,title)
	task.delay(value.tierUp and 7 or 4,function()
		if generation~=current then return end
		tween=TweenService:Create(label,TweenInfo.new(0.4),{TextTransparency=1,TextStrokeTransparency=1})
		tween:Play()
	end)
end)
