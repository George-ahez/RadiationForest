
-- A small status strip for the shared park pet. XP popups use the existing PetTraining UI.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="PetParkPlayHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=6
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.Parent=player:WaitForChild("PlayerGui")
local text=Instance.new("TextLabel");text.Name="PlayStatus";text.AnchorPoint=Vector2.new(.5,.5)
text.Position=UDim2.fromScale(.5,.68);text.Size=UDim2.new(.9,0,0,52)
text.BackgroundColor3=Color3.fromRGB(28,53,47);text.BackgroundTransparency=.1
text.Font=Enum.Font.GothamBold;text.TextSize=14;text.TextColor3=Color3.fromRGB(235,247,219)
text.TextWrapped=true;text.Visible=false;text.Parent=gui
local cap=Instance.new("UISizeConstraint");cap.MaxSize=Vector2.new(380,52);cap.Parent=text
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=text
local message,deadline="",0
RS:WaitForChild("GameRemotes"):WaitForChild("PetParkPlayFeedback").OnClientEvent:Connect(function(value)
 if type(value)~="string"then return end
 message=value;deadline=workspace:GetServerTimeNow()+3
end)
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
 elapsed+=dt;if elapsed<.1 then return end;elapsed=0
 local now=workspace:GetServerTimeNow()
 local playing=player:GetAttribute("PetParkPlayingUntil")or 0
 if playing>now then
  text.Text=("PLAYING WITH PARK BUDDY • %ds\nStay nearby with your pet."):format(math.ceil(playing-now));text.Visible=true
 elseif deadline>now then text.Text=message;text.Visible=true
 else text.Visible=false end
end)
