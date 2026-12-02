-- A floating, non-colliding hat centered over the pet's upper silhouette.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Catalog=require(script.Parent.PetTopperCatalog)
local Visual={}
local GAP=0.08
local function getPetBounds(model)
	local pivot=model:GetPivot()
	local inverse=pivot:Inverse()
	local minimum=Vector3.new(math.huge,math.huge,math.huge)
	local maximum=Vector3.new(-math.huge,-math.huge,-math.huge)
	local effects=model:FindFirstChild("PetAuraEffects")
	local partCount=0
	for _,part in ipairs(model:GetDescendants())do
		if part:IsA("BasePart")and not(part==effects or(effects and part:IsDescendantOf(effects)))then
			partCount+=1
			local localFrame=inverse*part.CFrame
			local half=part.Size*0.5
			for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
				local corner=localFrame:PointToWorldSpace(Vector3.new(half.X*x,half.Y*y,half.Z*z))
				minimum=Vector3.new(math.min(minimum.X,corner.X),math.min(minimum.Y,corner.Y),math.min(minimum.Z,corner.Z))
				maximum=Vector3.new(math.max(maximum.X,corner.X),math.max(maximum.Y,corner.Y),math.max(maximum.Z,corner.Z))
			end end end
		end
	end
	if partCount==0 then return model:GetBoundingBox()end
	local center=(minimum+maximum)*0.5
	return pivot*CFrame.new(center),maximum-minimum
end
local function assetFolder()
	return ReplicatedStorage:FindFirstChild("PetTopperAssets")
end
function Visual.Apply(model,id)
	if not model or not model:IsA("Model")then return end
	local old=model:FindFirstChild("PetTopper")
	if old then old:Destroy()end
	model:SetAttribute("PetTopper",Catalog.Items[id]and id or nil)
	local item=Catalog.Items[id]
	local assets=assetFolder()
	local template=item and assets and assets:FindFirstChild(item.AssetName)
	if not item or not template or not template:IsA("Model")then return end
	local bodyFrame,bodySize=getPetBounds(model)
	local topper=template:Clone()
	topper.Name="PetTopper"
	local _,originalSize=topper:GetBoundingBox()
	local originalDiameter=math.max(originalSize.X,originalSize.Z,0.1)
	local targetWidth=math.clamp(math.min(bodySize.X,bodySize.Z)*0.95,1.05,1.55)*(item.WidthMultiplier or 1)
	topper:ScaleTo(topper:GetScale()*targetWidth/originalDiameter)
	local topperBox,topperSize=topper:GetBoundingBox()
	local targetBoxCenter=Vector3.new(
		bodyFrame.Position.X,
		bodyFrame.Position.Y+bodySize.Y*0.5+GAP+topperSize.Y*0.5,
		bodyFrame.Position.Z
	)
	local pivot=topper:GetPivot()
	local localCenter=pivot:PointToObjectSpace(topperBox.Position)
	local rotation=bodyFrame.Rotation
	local pivotPosition=targetBoxCenter-rotation:VectorToWorldSpace(localCenter)
	topper:PivotTo(CFrame.new(pivotPosition)*rotation)
	for _,part in ipairs(topper:GetDescendants())do
		if part:IsA("BasePart")then
			part.Anchored=true
			part.CanCollide=false
			part.CanTouch=false
			part.CanQuery=false
			part.Massless=true
			part.CastShadow=false
		end
	end
	topper.Parent=model
	return topper
end
return Visual