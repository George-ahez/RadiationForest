-- Private owned-pet browser. Presentation only; all ownership and actions stay server-authoritative.
local UI=require(script.Parent:WaitForChild("CollectionStationUI"))
local Catalog=require(script.Parent:WaitForChild("PetCatalog"))
local Progression=require(script.Parent:WaitForChild("PetProgression"))
local Eggs=require(script.Parent:WaitForChild("EggCatalog"))
local Food=require(script.Parent:WaitForChild("PetFood"))
local Config=require(script.Parent:WaitForChild("GameConfig"))
local View={}
local C={Panel=Color3.fromRGB(20,21,19),Card=Color3.fromRGB(33,37,30),Border=Color3.fromRGB(77,82,68),
 Cyan=Color3.fromRGB(157,180,104),White=Color3.fromRGB(247,236,214),Muted=Color3.fromRGB(190,194,170)}
local classes={"Attack","Mobility","Carrier"}
local function frame(parent,name,position,size,color)
 local x=Instance.new("Frame");x.Name=name;x.Position=position;x.Size=size;x.BackgroundColor3=color or C.Card
 x.BorderSizePixel=0;x.Parent=parent;return x
end
local function stroke(x,color,width)
 local s=Instance.new("UIStroke");s.Color=color or C.Border;s.Thickness=width or 1;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=x;return s
end
local function text(parent,name,value,position,size,fontSize,color)
 local t=UI.Text(parent,name,value,position,size,fontSize,color or C.White);t.Font=Enum.Font.GothamMedium;return t
end
local function button(parent,name,value,position,size,primary)
 local b=UI.Button(parent,name,value,position,size,primary and C.Cyan or C.Card)
 b.TextColor3=primary and C.Panel or C.White;b.BorderSizePixel=0;stroke(b,primary and C.Cyan or C.Border);return b
end
-- Code-native silhouette of reference B, with a four-point negative-space center.
-- Horizontal polygon strips avoid an uploaded image dependency or moderation delay.
local function emblem(parent,position,size)
 local icon=frame(parent,"PetSymbolB",position,size);icon.BackgroundTransparency=1
 local outline={{.50,.02},{.43,.05},{.31,.19},{.29,.40},{.13,.50},{.07,.62},{.03,.84},{.07,.91},
 {.29,.96},{.39,.94},{.48,.86},{.52,.86},{.61,.94},{.71,.96},{.93,.91},{.97,.84},{.93,.62},{.87,.50},{.71,.40},{.69,.19},{.57,.05}}
 local hole={{.50,.29},{.42,.48},{.30,.60},{.43,.68},{.50,.85},{.57,.68},{.70,.60},{.58,.48}}
 local function hits(poly,y)
  local xs={};for i,a in ipairs(poly)do local b=poly[i%#poly+1]
   if (a[2]<=y and b[2]>y) or (b[2]<=y and a[2]>y)then table.insert(xs,a[1]+(y-a[2])*(b[1]-a[1])/(b[2]-a[2]))end
  end;table.sort(xs);return xs
 end
 for row=0,55 do
  local y=(row+.5)/56;local a,b=hits(outline,y),hits(hole,y)
  if #a>=2 then
   local spans=#b>=2 and {{a[1],b[1]},{b[2],a[#a]}} or {{a[1],a[#a]}}
   for _,span in ipairs(spans)do local strip=frame(icon,"Ink",UDim2.fromScale(span[1],row/56),UDim2.fromScale(span[2]-span[1],1/56+.001),C.Cyan);strip.Active=false end
  end
 end
 return icon
end
local function info(pet)
 return Progression.Info(pet.totalXP or (Progression.TotalForLevel(pet.level or 1)+(pet.xp or 0)))
end
local function classOf(pet)return pet.class or (Catalog[pet.speciesId] or {}).Class or "Attack" end
local function nameOf(pet)return pet.displayName or (Catalog[pet.speciesId] or {}).Name or pet.speciesId end
local function rarityOf(pet)return pet.rarity or (Catalog[pet.speciesId] or {}).Rarity or (pet.speciesId=="LightBunny" and "Rare" or "Epic")end

function View.Build(parent,callbacks)
 callbacks=callbacks or {}
 local gui=Instance.new("ScreenGui");gui.Name="PetManagementHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=8
 gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=parent
 local panel=frame(gui,"Station",UDim2.fromScale(.5,.5),UDim2.fromScale(.94,.91),C.Panel)
 panel.AnchorPoint=Vector2.new(.5,.5);panel.Visible=false;UI.Corner(panel,18);stroke(panel,C.Border,2)
 local cap=Instance.new("UISizeConstraint");cap.MaxSize=Vector2.new(1120,720);cap.Parent=panel
 local grad=Instance.new("UIGradient");grad.Rotation=30;grad.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(178,194,214));grad.Parent=panel
 local icon=emblem(panel,UDim2.fromOffset(22,18),UDim2.fromOffset(44,44))
 local heading=text(panel,"Heading","PETS",UDim2.fromOffset(80,20),UDim2.new(1,-150,0,44),34);heading.Font=Enum.Font.GothamBold
 local close=button(panel,"CloseStation","×",UDim2.new(1,-64,0,16),UDim2.fromOffset(46,46));close.TextSize=32;close.Modal=true
 local status=text(panel,"Status","",UDim2.new(0,22,1,-28),UDim2.new(1,-44,0,22),11,C.Muted)
 local body=frame(panel,"Contents",UDim2.fromOffset(20,82),UDim2.new(1,-40,1,-118));body.BackgroundTransparency=1
 local left=frame(body,"Collection",UDim2.new(),UDim2.fromScale(.48,1));left.BackgroundTransparency=1
 local divider=frame(body,"Divider",UDim2.new(.5,-1,0,6),UDim2.new(0,1,1,-12),C.Border)
 local right=frame(body,"SelectedPet",UDim2.new(.52,0,0,0),UDim2.fromScale(.48,1));right.BackgroundTransparency=1
 local tabs={}
 for i,class in ipairs(classes)do
  local tab=button(left,class.."Tab",string.upper(class),UDim2.new((i-1)/3,0,0,0),UDim2.new(1/3,-5,0,46))
  local bar=frame(tab,"ActiveUnderline",UDim2.new(0,8,1,-4),UDim2.new(1,-16,0,3),C.Cyan);bar.Visible=false
  tabs[class]={Button=tab,Bar=bar}
 end
 local rows=Instance.new("ScrollingFrame");rows.Name="OwnedPetCards";rows.Position=UDim2.fromOffset(0,62);rows.Size=UDim2.new(1,0,1,-102)
 rows.BackgroundTransparency=1;rows.BorderSizePixel=0;rows.ScrollBarThickness=4;rows.ScrollBarImageColor3=C.Cyan
 rows.CanvasSize=UDim2.new();rows.AutomaticCanvasSize=Enum.AutomaticSize.Y;rows.ScrollingDirection=Enum.ScrollingDirection.Y;rows.Parent=left
 local grid=Instance.new("UIGridLayout");grid.CellSize=UDim2.new(.5,-10,0,238);grid.CellPadding=UDim2.fromOffset(12,14);grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=rows
 local pad=Instance.new("UIPadding");pad.PaddingTop=UDim.new(0,3);pad.PaddingLeft=UDim.new(0,3);pad.PaddingRight=UDim.new(0,3);pad.PaddingBottom=UDim.new(0,6);pad.Parent=rows
 local empty=text(left,"EmptyClass","",UDim2.fromOffset(10,100),UDim2.new(1,-20,0,90),16,C.Muted)
 local count=text(left,"OwnedCount","0 PETS",UDim2.new(0,4,1,-29),UDim2.new(1,-8,0,28),17,C.Muted);count.Font=Enum.Font.GothamBold
 local scroll=Instance.new("ScrollingFrame");scroll.Name="PetDetails";scroll.Size=UDim2.new(1,0,1,-113);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0
 scroll.ScrollBarThickness=3;scroll.ScrollBarImageColor3=C.Border;scroll.CanvasSize=UDim2.new(0,0,0,500);scroll.ScrollingDirection=Enum.ScrollingDirection.Y;scroll.Parent=right
 local preview=UI.Preview(scroll,nil,UDim2.new(),UDim2.new(1,-6,0,242));preview.View.BackgroundTransparency=1;preview.View.CurrentCamera.FieldOfView=28
 local hint=text(scroll,"RotateHint","Drag to rotate",UDim2.fromOffset(0,224),UDim2.new(1,-8,0,18),11,C.Muted);hint.TextXAlignment=Enum.TextXAlignment.Center
 local petName=text(scroll,"PetName","CHOOSE A PET",UDim2.fromOffset(0,253),UDim2.new(1,-8,0,44),25);petName.Font=Enum.Font.GothamBold
 local badges=text(scroll,"PetStats","",UDim2.fromOffset(0,304),UDim2.new(1,-8,0,28),13,C.Cyan)
 local track=frame(scroll,"XPTrack",UDim2.fromOffset(0,342),UDim2.new(1,-10,0,9),C.Card);UI.Corner(track,5);stroke(track,C.Border)
 local fill=frame(track,"XPFill",UDim2.new(),UDim2.fromScale(0,1),C.Cyan);UI.Corner(fill,5)
 local xpText=text(scroll,"XPProgress","",UDim2.fromOffset(0,360),UDim2.new(1,-8,0,21),12,C.Muted)
 local nextTier=text(scroll,"NextTier","",UDim2.fromOffset(0,384),UDim2.new(1,-8,0,20),12,C.Muted)
 local summary=text(scroll,"Summary","",UDim2.fromOffset(0,413),UDim2.new(1,-8,0,76),13,C.Muted)
 local footer=frame(right,"Actions",UDim2.new(0,0,1,-101),UDim2.new(1,-4,0,101));footer.BackgroundTransparency=1
 local equip=button(footer,"FollowPet","EQUIP",UDim2.new(),UDim2.new(.44,-8,0,46),true)
 local feed=button(footer,"FeedBerry","FEED",UDim2.new(.44,0,0,0),UDim2.new(.27,-6,0,46))
 local abilities=button(footer,"ExpandAbilities","ABILITIES",UDim2.new(.71,0,0,0),UDim2.new(.29,0,0,46));abilities.TextSize=12
 local facing=button(footer,"LookAtOwner","LOOK AT OWNER: OFF",UDim2.fromOffset(0,56),UDim2.new(1,0,0,40));facing.TextSize=12
 local overlay=frame(panel,"DetailOverlay",UDim2.fromOffset(16,76),UDim2.new(1,-32,1,-112),C.Panel);overlay.Visible=false;overlay.ZIndex=10;UI.Corner(overlay,12);stroke(overlay)
 local overlayTitle=text(overlay,"Title","ABILITIES & GROWTH",UDim2.fromOffset(18,16),UDim2.new(1,-90,0,32),21)
 local back=button(overlay,"Back","BACK",UDim2.new(1,-82,0,12),UDim2.fromOffset(68,44));back.ZIndex=11
 local overlayScroll=Instance.new("ScrollingFrame");overlayScroll.Name="Details";overlayScroll.Position=UDim2.fromOffset(18,63);overlayScroll.Size=UDim2.new(1,-36,1,-79)
 overlayScroll.BackgroundTransparency=1;overlayScroll.BorderSizePixel=0;overlayScroll.ScrollBarThickness=4;overlayScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;overlayScroll.CanvasSize=UDim2.new();overlayScroll.Parent=overlay
 local overlayLayout=Instance.new("UIListLayout");overlayLayout.Padding=UDim.new(0,12);overlayLayout.SortOrder=Enum.SortOrder.LayoutOrder;overlayLayout.Parent=overlayScroll
 local self={Gui=gui,Panel=panel,Body=scroll,Status=status,SelectedClass="Attack",SelectedId=nil,Snapshot={},Busy=false,RetryPetId=nil}
 local cards,owned,current,previewSpecies={}, {}, nil,nil
 local function notify(message)status.Text=message end
 function self:Notify(message)notify(message)end
 local function clearCards()
  for _,card in pairs(cards)do card.Button:Destroy()end;cards={}
 end
 local function overlayClear()
  for _,x in ipairs(overlayScroll:GetChildren())do if x~=overlayLayout then x:Destroy()end end
  overlayScroll.CanvasPosition=Vector2.zero
 end
 local function overlayEntry(title,bodyText,order)
  local box=frame(overlayScroll,"Entry"..order,UDim2.new(),UDim2.new(1,-8,0,126),C.Card);box.LayoutOrder=order;UI.Corner(box,9);box.AutomaticSize=Enum.AutomaticSize.Y
  text(box,"Title",title,UDim2.fromOffset(14,12),UDim2.new(1,-28,0,25),16,C.Cyan)
  local description=text(box,"Description",bodyText,UDim2.fromOffset(14,43),UDim2.new(1,-28,0,0),13,C.Muted);description.AutomaticSize=Enum.AutomaticSize.Y
  local padding=Instance.new("UIPadding");padding.PaddingBottom=UDim.new(0,14);padding.Parent=box
 end
 function self:ShowAbilities()
  if not current then return end
  overlayClear();overlay:SetAttribute("Mode","Abilities");overlayTitle.Text="ABILITIES & GROWTH";overlay.Visible=true
  local p=info(current);local n=0
  local function add(title,tier,bodyText)
   n+=1;local milestone=Progression.Tiers[tier]
   overlayEntry(title,(p.level>=milestone.Level and "UNLOCKED" or "LOCKED").." · "..milestone.Name.." / Level "..milestone.Level.."\n"..bodyText,n)
  end
  add("Floating companion",1,"Equip to follow you. Explore actively and finish expeditions to earn pet XP.")
  add("Pet Repel",Config.Grasslurkers.RepelUnlockTier,("Remove an attached grasslurker. V on PC / tap Repel on mobile. Cooldown: %s seconds."):format(Config.Grasslurkers.RepelCooldown))
  if current.speciesId=="MagmaWolf" or current.speciesId=="Toasty"then
   local s=current.speciesId=="Toasty" and Config.ToastyPunchAbility or Config.MagmaWolfAbility
   add(current.speciesId=="Toasty" and "Toasty Punch" or "Ember Strike",s.UnlockTier,("Target a visible creature within %d studs. Stagger: %s seconds. Cooldown: %s seconds. Some bosses resist stagger."):format(s.Range,s.StaggerSeconds,s.Cooldown))
  elseif current.speciesId=="LightBunny"then
   local s=Config.LightningBunnyAbility
   add("Lightning Rush",s.UnlockTier,("Run %d%% faster for %s seconds. Cooldown: %s seconds."):format(math.floor((s.SpeedMultiplier-1)*100+.5),s.Duration,s.Cooldown))
   add("Light Step",s.PassiveUnlockTier,("Passive: use %d%% less stamina while sprinting with this pet equipped."):format(math.floor((1-s.SprintDrainMultiplier)*100+.5)))
  elseif classOf(current)=="Carrier"then
   add("Equipment pocket",2,"Store one equipped glowstick, flare gun or baseball bat. Carrier storage is separate from your bag; no fuel, eggs or loot. Use Carrier Bag during an expedition.")
   add("Supply Fetch",3,"Q / tap FETCH: retrieve a visible dropped supply within 24 studs into an empty pocket. Clear path required. Cooldown: 8 seconds.")
   add("Second equipment pocket",4,"Carry two supply items. Flare guns keep their remaining ammunition. Take equipment back into your bag when needed.")
   add("Rescue Carry",5,"R / tap RESCUE beside a downed teammate. Your pet carries one teammate while you escort it into the truck, then hold Revive. G / Drop teammate sets them down. No solo auto-revival.")
   n+=1;overlayEntry("SCP MUTATION","Keeps all Carrier abilities. A further rescue upgrade is still being designed.",n)
  end
  n+=1;overlayEntry("Growth milestones","Tier 1 · Lv 1   /   Tier 2 · Lv 10   /   Tier 3 · Lv 25\nTier 4 · Lv 45   /   Tier 5 · Lv 70   /   SCP MUTATION · Lv 100",n)
  n+=1;overlayEntry("How XP works","Equipped pets earn XP through active expedition movement and extraction. Forest Berries boost earned XP by 20% for 15 minutes; SCP Fruit boosts it by 50% for 30 minutes. Feed SCP Fruit from the lobby Loot Bag. No instant XP.",n)
 end
 function self:UpdateActions()
  local ready=current~=nil and self.Snapshot.hasProfile==true and self.Snapshot.status=="ready" and not self.Busy
  local equipped=current and self.Snapshot.equippedPetId==current.id
  equip.Active=ready;equip.AutoButtonColor=ready;equip.BackgroundColor3=ready and C.Cyan or C.Card;equip.TextColor3=ready and C.Panel or C.Muted
  equip.Text=self.Busy and "SAVING..." or (equipped and "UNEQUIP" or "EQUIP")
  facing.Active=ready and equipped==true;facing.AutoButtonColor=facing.Active
  facing.Text=equipped and (current.lookAtOwner and "LOOK AT OWNER: ON" or "LOOK AT OWNER: OFF") or "EQUIP TO CHANGE FACING"
  facing.TextColor3=facing.Active and C.White or C.Muted
  abilities.Active=current~=nil;abilities.AutoButtonColor=abilities.Active
  local boost=current and Food.Active(current,workspace:GetServerTimeNow())
  local berries=self.Snapshot.lootBag and self.Snapshot.lootBag.RedBerry or 0
  feed.Active=ready and self.Snapshot.canFeed==true and berries>0 and not boost and info(current).level<Progression.MaxLevel
  if self.RetryPetId then feed.Active=not self.Busy and self.Snapshot.canFeed==true end
  feed.AutoButtonColor=feed.Active;feed.TextColor3=feed.Active and C.White or C.Muted
  feed.Text=self.RetryPetId and "RETRY FEED" or boost and "BOOSTED" or "FEED"
  for id,card in pairs(cards)do card.Border.Color=id==self.SelectedId and C.Cyan or C.Border;card.Border.Thickness=id==self.SelectedId and 2.5 or 1 end
 end
 function self:SetBusy(busy,retryPetId)self.Busy=busy;self.RetryPetId=retryPetId;self:UpdateActions()end
 local function show(pet)
  current=pet;self.SelectedId=pet and pet.id or nil
  local kind=pet and (Catalog[pet.speciesId] or {}).PreviewKind
  if kind~=previewSpecies then preview:SetKind(kind);previewSpecies=kind end
  hint.Visible=pet~=nil;track.Visible=pet~=nil
  if pet then
   local p=info(pet);petName.Text=nameOf(pet)
   badges.Text=string.upper(classOf(pet)).."   •   "..string.upper(rarityOf(pet)).."   •   Lv. "..p.level
   fill.Size=UDim2.fromScale(p.xpRequired>0 and math.clamp(p.xp/p.xpRequired,0,1) or 1,1)
   xpText.Text=p.level>=Progression.MaxLevel and "MAX LEVEL · SCP MUTATION" or ("%d / %d XP to Level %d"):format(p.xp,p.xpRequired,p.level+1)
   if (self.Snapshot.pendingXP or 0)>0 then xpText.Text..=" · save pending"end
   nextTier.Text=p.nextTier and (p.evolution.."  →  "..p.nextTier.Name.." at Lv. "..p.nextTier.Level) or "Final development tier reached."
   summary.Text=pet.description or (Catalog[pet.speciesId] or {}).Summary or "Your floating forest companion."
  else
   petName.Text="NO "..string.upper(self.SelectedClass).." PETS";badges.Text="";xpText.Text="";nextTier.Text=""
   summary.Text="Hatch a saved egg at Egg Management to grow your collection. Only pets you own appear here."
  end
  self:UpdateActions()
 end
 function self:Select(id)
  for _,pet in ipairs(owned)do if pet.id==id and classOf(pet)==self.SelectedClass then overlay.Visible=false;show(pet);scroll.CanvasPosition=Vector2.zero;return true end end
  return false
 end
 local function drawCards()
  clearCards();local filtered={}
  for _,pet in ipairs(owned)do if classOf(pet)==self.SelectedClass then table.insert(filtered,pet)end end
  table.sort(filtered,function(a,b)return nameOf(a)<nameOf(b)end)
  local chosen
  for index,pet in ipairs(filtered)do
   local card=button(rows,"OwnedPet_"..pet.id,"",UDim2.new(),UDim2.fromOffset(200,238));card.LayoutOrder=index
   local border=card:FindFirstChildOfClass("UIStroke")
   local portrait=UI.Preview(card,(Catalog[pet.speciesId] or {}).PreviewKind,UDim2.fromOffset(7,6),UDim2.new(1,-14,1,-82));portrait.View.BackgroundTransparency=1;portrait.View.CurrentCamera.FieldOfView=29
   -- Let the card handle taps; only the main portrait rotates.
   portrait.View.Active=false
   local selectTap=Instance.new("TextButton");selectTap.Name="SelectPet";selectTap.Size=UDim2.fromScale(1,1);selectTap.BackgroundTransparency=1;selectTap.Text="";selectTap.ZIndex=3;selectTap.Parent=card
   selectTap.Activated:Connect(function()self:Select(pet.id)end)
   local label=text(card,"Name",nameOf(pet),UDim2.new(0,10,1,-73),UDim2.new(1,-20,0,36),14);label.Font=Enum.Font.GothamBold
   local rarity=rarityOf(pet);local badge=frame(card,"Rarity",UDim2.new(0,9,1,-30),UDim2.new(.59,0,0,22),Eggs.TierColors[rarity] or C.Muted);UI.Corner(badge,10)
   local rarityText=text(badge,"Label",string.upper(rarity),UDim2.fromOffset(3,2),UDim2.new(1,-6,1,-4),10,C.Panel);rarityText.TextXAlignment=Enum.TextXAlignment.Center
   local level=text(card,"Level","Lv. "..info(pet).level,UDim2.new(.64,0,1,-28),UDim2.new(.36,-6,0,20),12,C.Muted);level.TextXAlignment=Enum.TextXAlignment.Right
   if pet.id==self.Snapshot.equippedPetId then local following=text(card,"Equipped","EQUIPPED",UDim2.fromOffset(10,10),UDim2.new(1,-20,0,16),10,C.Cyan);following.ZIndex=2 end
   cards[pet.id]={Button=card,Border=border}
   if pet.id==self.SelectedId then chosen=pet end
  end
  empty.Visible=#filtered==0;empty.Text=#owned==0 and "No pets collected yet.\nHatch a saved egg to begin." or "No "..string.lower(self.SelectedClass).." pets owned yet."
  count.Text=("%d PET%s  ·  %d %s"):format(#owned,#owned==1 and "" or "S",#filtered,string.upper(self.SelectedClass))
  show(chosen or filtered[1]);rows.CanvasPosition=Vector2.zero
 end
 function self:SetClass(class)
  if not tabs[class]then return false end
  self.SelectedClass=class;overlay.Visible=false
  for key,tab in pairs(tabs)do tab.Button.TextColor3=key==class and C.Cyan or C.Muted;tab.Bar.Visible=key==class end
  if panel.Visible then drawCards()end
  return true
 end
 function self:Render(snapshot,opening)
  if type(snapshot)~="table"then return end
  self.Snapshot=snapshot;owned={};local ids={}
  -- Never enumerate the species catalog to create cards or fill empty slots.
  for _,pet in ipairs(snapshot.pets or {})do if type(pet.id)=="string" and pet.id~="" and not ids[pet.id]then ids[pet.id]=true;table.insert(owned,pet)end end
  if opening then
   local preferred
   for _,pet in ipairs(owned)do if pet.id==self.SelectedId then preferred=pet end end
   if not preferred then for _,pet in ipairs(owned)do if pet.id==snapshot.equippedPetId then preferred=pet end end end
   preferred=preferred or owned[1];if preferred then self.SelectedId=preferred.id;self.SelectedClass=classOf(preferred)end
  end
  notify(UI.LoadStatus(snapshot,"Only your owned pets appear here."))
  if panel.Visible then
   local oldScroll=scroll.CanvasPosition;local oldRows=rows.CanvasPosition;local wasOpen=overlay.Visible and overlay:GetAttribute("Mode")=="Abilities"
   self:SetClass(self.SelectedClass)
   scroll.CanvasPosition=oldScroll;rows.CanvasPosition=oldRows
   if wasOpen then self:ShowAbilities()end
  end
 end
 function self:SetVisible(visible)
  panel.Visible=visible;overlay.Visible=false
  if visible then self:Render(self.Snapshot,true)else clearCards();preview:SetKind(nil);previewSpecies=nil end
 end
 function self:Equip()
  if not equip.Active or not current or not callbacks.Equip then return false end
  callbacks.Equip(current.id);return true
 end
 function self:Facing()
  if not facing.Active or not current or not callbacks.Facing then return false end
  callbacks.Facing(current.id,not current.lookAtOwner);return true
 end
 function self:ConfirmFeed(id)
  if self.Busy or not feed.Active or not current or current.id~=id or not callbacks.Feed then return false end
  overlay.Visible=false;callbacks.Feed(id);return true
 end
 function self:ShowFeed()
  if not current or not feed.Active then return end
  if self.RetryPetId then if callbacks.Feed then callbacks.Feed(self.RetryPetId)end;return end
  overlayClear();overlay:SetAttribute("Mode","Feed");overlayTitle.Text="FEED YOUR PET";overlay.Visible=true
  overlayEntry("1 Forest Berry",("Saved berries: %d\n+20%% earned pet XP for 15 minutes. No instant XP. Boosts do not stack or refresh."):format(self.Snapshot.lootBag.RedBerry or 0),1)
  local confirm=button(overlayScroll,"ConfirmFeed","FEED 1 BERRY",UDim2.new(),UDim2.new(1,-8,0,46),true);confirm.LayoutOrder=2
  local id=current.id
  confirm.Activated:Connect(function()self:ConfirmFeed(id) end)
 end
 back.Activated:Connect(function()overlay.Visible=false end)
 close.Activated:Connect(function()self:SetVisible(false)end)
 equip.Activated:Connect(function()self:Equip() end)
 facing.Activated:Connect(function()self:Facing() end)
 feed.Activated:Connect(function()self:ShowFeed()end)
 abilities.Activated:Connect(function()self:ShowAbilities()end)
 for class,tab in pairs(tabs)do tab.Button.Activated:Connect(function()self:SetClass(class)end)end
 local function resize()
  local short=panel.AbsoluteSize.Y<450
  body.Position=UDim2.fromOffset(20,short and 64 or 82)
  body.Size=UDim2.new(1,-40,1,short and -98 or -118)
  local size=body.AbsoluteSize;local portrait=panel.AbsoluteSize.X<590
  local compact=panel.AbsoluteSize.X<850
  if portrait then
   local collectionHeight=math.min(math.max(244,math.floor(size.Y*.44)),math.max(190,size.Y-230))
   left.Position=UDim2.new();left.Size=UDim2.new(1,0,0,collectionHeight)
   right.Position=UDim2.fromOffset(0,collectionHeight+14);right.Size=UDim2.new(1,0,1,-collectionHeight-14);divider.Visible=false
   rows.Size=UDim2.new(1,0,1,-90);rows.Position=UDim2.fromOffset(0,54)
   grid.CellSize=UDim2.new(.5,-10,0,math.max(100,collectionHeight-98))
  else
   left.Position=UDim2.new();left.Size=UDim2.fromScale(.48,1);right.Position=UDim2.new(.52,0,0,0);right.Size=UDim2.fromScale(.48,1);divider.Visible=true
   rows.Position=UDim2.fromOffset(0,short and 54 or 62);rows.Size=UDim2.new(1,0,1,short and -90 or -102)
   grid.CellSize=UDim2.new(.5,-10,0,short and math.max(100,size.Y-98) or math.clamp(size.Y*.49,195,260))
  end
  for _,tab in pairs(tabs)do tab.Button.TextSize=compact and 11 or 16 end
  heading.TextSize=compact and 27 or 34
  if short then
   icon.Position=UDim2.fromOffset(22,12);icon.Size=UDim2.fromOffset(36,36);heading.Position=UDim2.fromOffset(72,14)
  else icon.Position=UDim2.fromOffset(22,18);icon.Size=UDim2.fromOffset(44,44);heading.Position=UDim2.fromOffset(80,20)end
  local height=short and 70 or portrait and 112 or compact and 182 or 242
  preview.View.Size=UDim2.new(1,-6,0,height)
  hint.Position=UDim2.fromOffset(0,height-18);hint.TextSize=short and 9 or 11
  petName.Position=UDim2.fromOffset(0,height+11);petName.Size=UDim2.new(1,-8,0,short and 32 or 44)
  petName.TextSize=short and 16 or compact and 20 or 25
  badges.Position=UDim2.fromOffset(0,height+(short and 47 or 62));badges.TextSize=short and 10 or 13
  local statsY=height+(short and 80 or 100)
  track.Position=UDim2.fromOffset(0,statsY);xpText.Position=UDim2.fromOffset(0,statsY+18)
  nextTier.Position=UDim2.fromOffset(0,statsY+42);summary.Position=UDim2.fromOffset(0,statsY+71)
  scroll.CanvasSize=UDim2.fromOffset(0,statsY+158)
  footer.Position=UDim2.new(0,0,1,short and -93 or -101);footer.Size=UDim2.new(1,-4,0,short and 93 or 101)
  scroll.Size=UDim2.new(1,0,1,short and -99 or -113)
  facing.Position=UDim2.fromOffset(0,short and 53 or 56);facing.Size=UDim2.new(1,0,0,short and 36 or 40)
  -- Keep touch actions visible; independently scroll cards and pet information.
 end
 body:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 panel:GetPropertyChangedSignal("Visible"):Connect(function()if not panel.Visible then clearCards();preview:SetKind(nil);previewSpecies=nil;overlay.Visible=false end end)
 resize();self:SetClass("Attack");show(nil)
 return self
end
return View
