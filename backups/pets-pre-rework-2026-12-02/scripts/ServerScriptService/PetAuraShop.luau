-- Attach the aura terminal beside the tent entrance; LobbyBuilder owns the camp layout.
local Catalog=require(game.ReplicatedStorage.Shared.PetAuraCatalog)
local TopperCatalog=require(game.ReplicatedStorage.Shared.PetTopperCatalog)
local Shop={}
function Shop.Attach(tent,onOpen)
 local old=tent:FindFirstChild("AuraShopTerminal");if old then old:Destroy()end
 local floor=assert(tent:FindFirstChild("Floor"),"Store floor missing")
 local folder=tent
 local p=Instance.new("Part");p.Name="AuraShopTerminal";p.Size=Vector3.new(6,3.5,2);p.CFrame=floor.CFrame*CFrame.new(-8,2.4,9)
 p.Color=Color3.fromRGB(43,55,65);p.Anchored=true;p.CanTouch=false;p.Parent=folder
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Back;gui.LightInfluence=0;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=45;gui.Parent=p
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,.6);label.Position=UDim2.fromScale(0,.05);label.BackgroundTransparency=1
 label.Text=("PET COSMETICS\n%d AURAS + %d TOPPERS\nESSENCE"):format(#Catalog.Order,#TopperCatalog.Order);label.TextScaled=true;label.TextWrapped=true;label.Font=Enum.Font.GothamBold;label.TextColor3=Color3.fromRGB(174,239,255);label.Parent=gui
 for i,id in ipairs(Catalog.Order)do local dot=Instance.new("Frame");dot.Size=UDim2.fromScale(.075,.18);dot.Position=UDim2.fromScale(.04+(i-1)*.12,.74);dot.BackgroundColor3=Catalog.Items[id].Color;dot.BorderSizePixel=0;dot.Parent=gui;local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=dot end
 local prompt=Instance.new("ProximityPrompt");prompt.Name="OpenAuraShop";prompt.ActionText="Shop Pet Cosmetics";prompt.ObjectText="Auras & Toppers";prompt.HoldDuration=0;prompt.MaxActivationDistance=10;prompt.ClickablePrompt=true;prompt.Enabled=onOpen~=nil;prompt.Parent=p
 if onOpen then prompt.Triggered:Connect(onOpen);local click=Instance.new("ClickDetector");click.MaxActivationDistance=10;click.Parent=p;click.MouseClick:Connect(onOpen)end
 return p
end
return Shop
