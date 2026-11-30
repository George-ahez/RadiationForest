local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ContextActionService=game:GetService("ContextActionService")
local Screen={}
local CrewID=require(script.Parent.CrewID)
local RelicArt=require(script.Parent.RelicArt)
local palette={Base=Color3.fromRGB(19,25,21),Card=Color3.fromRGB(39,49,40),Text=Color3.fromRGB(235,236,216),Muted=Color3.fromRGB(168,195,173)}
local function label(parent,text,pos,size,font)
	local o=Instance.new("TextLabel")
	o.BackgroundTransparency,o.Position,o.Size=1,pos,size
	o.Font,o.Text,o.TextColor3=font or Enum.Font.Gotham,text,palette.Text
	o.TextScaled,o.TextWrapped,o.Parent=true,true,parent
	local limit=Instance.new("UITextSizeConstraint")
	limit.MaxTextSize=27
	limit.Parent=o
	return o
end
function Screen.Create(parent,onAction)
	local self={}
	local gui=Instance.new("ScreenGui")
	gui.Name,gui.DisplayOrder,gui.ResetOnSpawn,gui.Enabled="UndergroundArrival",90,false,false
	gui.ScreenInsets=Enum.ScreenInsets.None
	gui.ClipToDeviceSafeArea=false
	gui.Parent=parent
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if gui.Enabled then
			ContextActionService:BindActionAtPriority("TunnelsDepartureInput",function()
				return Enum.ContextActionResult.Sink
			end,false,Enum.ContextActionPriority.High.Value+10,Enum.PlayerActions.CharacterForward,Enum.PlayerActions.CharacterBackward,Enum.PlayerActions.CharacterLeft,Enum.PlayerActions.CharacterRight,Enum.PlayerActions.CharacterJump)
			RunService:BindToRenderStep("TunnelsDepartureMovement",Enum.RenderPriority.Input.Value+1,function()
				local player=Players.LocalPlayer
				player:Move(Vector3.zero,false)
				local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				if humanoid then humanoid.Jump=false end
			end)
		else
			ContextActionService:UnbindAction("TunnelsDepartureInput")
			RunService:UnbindFromRenderStep("TunnelsDepartureMovement")
		end
	end)
	self.Gui=gui
	local root=Instance.new("Frame")
	root.Size,root.BackgroundColor3,root.Parent=UDim2.fromScale(1,1),palette.Base,gui
	root.Name="FullScreenBackdrop"
	root.BackgroundTransparency=0
	root.Active=true
	local destination=label(root,"",UDim2.fromScale(.12,.13),UDim2.fromScale(.76,.09),Enum.Font.GothamBold)
	local subtitle=label(root,"YOUR CREW",UDim2.fromScale(.18,.24),UDim2.fromScale(.64,.046))
	subtitle.TextColor3=palette.Muted
	local crew=Instance.new("Frame")
	crew.BackgroundTransparency,crew.Position,crew.Size,crew.Parent=1,UDim2.fromScale(.10,.31),UDim2.fromScale(.8,.40),root
	self.Team=label(root,"",UDim2.fromScale(.18,.72),UDim2.fromScale(.64,.04))
	local status=label(root,"",UDim2.fromScale(.1,.78),UDim2.fromScale(.8,.05))
	local controls={}
	for i,text in {"Retry","Return"} do
		local button=Instance.new("TextButton")
		button.Position,button.Size=UDim2.fromScale(.23+(i-1)*.28,.86),UDim2.fromScale(.26,.065)
		button.Text,button.TextColor3,button.TextScaled=string.upper(text),palette.Text,true
		button.BackgroundColor3,button.Visible,button.Parent=palette.Card,false,root
		button.Activated:Connect(function()onAction(text)end)
		table.insert(controls,button)
	end
	function self:Show(info)
		gui.Enabled=true
		destination.Text=string.upper(info.title or "Underground")
		if self.last==info.id then return end
		self.last=info.id
		crew:ClearAllChildren()
		local ids=info.crew or {}
		for i,id in ipairs(ids) do
			local card=Instance.new("Frame")
			local alone=#ids==1
			card.Position=alone and UDim2.fromScale(.22,0) or UDim2.fromScale((i-1)%2*.51,math.floor((i-1)/2)*.51)
			card.Size=alone and UDim2.fromScale(.56,.96) or UDim2.fromScale(.49,.46)
			card.BackgroundColor3,card.Parent=palette.Card,crew
			local icon=Instance.new("ImageLabel")
			icon.Position,icon.Size,icon.BackgroundTransparency=UDim2.fromScale(.02,.06),UDim2.fromScale(.35,.87),1
			icon.ScaleType,icon.Image,icon.Parent=Enum.ScaleType.Fit,("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(id),card
			local player=Players:GetPlayerByUserId(id)
			local details=info.crewDetails and info.crewDetails[tostring(id)]
			label(card,player and player.DisplayName or "Explorer",UDim2.fromScale(.37,.13),UDim2.fromScale(.60,.28),Enum.Font.GothamBold)
			local extra=""
			if details then
				local banner = CrewID.Banners[details.Banner]
				card.BackgroundColor3 = banner and banner.Color or palette.Card
				local title = CrewID.Titles[details.Title]
				local lines = {("Lv. %d"):format(details.Level or 1)}
				if title then table.insert(lines,string.upper(title)) end
				for _, detail in ipairs(details.Details or details) do table.insert(lines,detail) end
				extra = table.concat(lines,"\n")
			end
			local line=label(card,extra,UDim2.fromScale(.37,.42),UDim2.fromScale(.60,.50))
			line:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 18
			if details and details.Keychain then
				line.Size = UDim2.fromScale(.43,.50)
				RelicArt.Add(card,details.Keychain,UDim2.fromScale(.80,.34),UDim2.fromScale(.18,.55),true)
			end
			line.TextColor3=palette.Muted
		end
	end
	function self:Set(info,text,failed)
		self:Show(info)
		self.Team.Text=("TEAM READY · %d / %d"):format(info.ready or 0,info.total or 1)
		status.Text=if text=="WAITING FOR YOUR TEAM" and (info.ready or 0)>=(info.total or 1) then "FINALIZING ARRIVAL" else text or "LOADING THE DESCENT"
		controls[1].Visible=failed==true and info.canRetry~=false
		controls[2].Visible=failed==true
	end
	function self:Hide()gui.Enabled=false end
	return self
end
return Screen