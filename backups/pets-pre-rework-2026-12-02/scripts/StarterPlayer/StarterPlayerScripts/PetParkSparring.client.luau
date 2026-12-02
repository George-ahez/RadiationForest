local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local p=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="PetHeadbuttHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=6;gui.Parent=p:WaitForChild("PlayerGui")
local frame=Instance.new("Frame");frame.AnchorPoint=Vector2.new(.5,1);frame.Position=UDim2.fromScale(.5,.8);frame.Size=UDim2.new(.8,0,0,83);frame.BackgroundColor3=Color3.fromRGB(28,53,47);frame.Visible=false;frame.Parent=gui
local cap=Instance.new("UISizeConstraint");cap.MaxSize=Vector2.new(390,83);cap.Parent=frame
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=frame
local label=Instance.new("TextLabel");label.Size=UDim2.new(1,-12,0,47);label.Position=UDim2.fromOffset(6,3);label.BackgroundTransparency=1;label.TextWrapped=true;label.Font=Enum.Font.GothamBold;label.TextSize=14;label.TextColor3=Color3.fromRGB(235,247,219);label.Parent=frame
local button=Instance.new("TextButton");button.Size=UDim2.new(.65,0,0,25);button.Position=UDim2.fromScale(.175,.64);button.Text="Leave sparring";button.Font=Enum.Font.GothamBold;button.TextSize=13;button.TextColor3=Color3.new(1,1,1);button.BackgroundColor3=Color3.fromRGB(92,115,104);button.Parent=frame
local remotes=RS:WaitForChild("GameRemotes");local cancel=remotes:WaitForChild("PetSparringCancel")
button.Activated:Connect(function()cancel:FireServer()end)
local message,untilAt="",0
remotes:WaitForChild("PetSparringFeedback").OnClientEvent:Connect(function(text)if type(text)=="string"then message=text;untilAt=workspace:GetServerTimeNow()+4 end end)
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.1 then return end;elapsed=0
 local now=workspace:GetServerTimeNow();local finish=p:GetAttribute("PetSparringUntil")or 0
 local active=finish>now or p:GetAttribute("PetSparringQueued")==true
 if finish>now then
  label.Text=(p:GetAttribute("PetSparringOpponentKind")=="Visitor"
   and ("PARK PET SPARRING • %ds\nFinish the round: +3 XP for your pet."):format(math.ceil(finish-now))
   or ("HEADBUTT SPARRING • %ds\nFinish together: +3 XP for each pet."):format(math.ceil(finish-now)))
 elseif p:GetAttribute("PetSparringQueued")then label.Text="WAITING FOR ANOTHER PET\nStay in the park with your pet."
 else label.Text=message end
 button.Visible=active;frame.Visible=active or untilAt>now
end)
