-- Place in StarterPlayer > StarterPlayerScripts as a LocalScript.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
-- Show a useful error if the server script did not start, rather than waiting
-- forever on an invisible interface. The notice disappears if it recovers.
local function waitForRequired(parent,name,description)
 local result=parent:WaitForChild(name,10)
 if result then return result end
 local notice=Instance.new("ScreenGui"); notice.Name="PotionShopLoadingNotice"; notice.ResetOnSpawn=false; notice.Parent=playerGui
 local text=Instance.new("TextLabel"); text.Size=UDim2.new(.9,0,0,90); text.Position=UDim2.new(.05,0,.15,0); text.BackgroundColor3=Color3.fromRGB(70,43,43); text.TextColor3=Color3.new(1,1,1); text.Font=Enum.Font.GothamBold; text.TextSize=16; text.TextWrapped=true; text.Text="Potion Shop is waiting for "..description..". Check that PotionShop is a Script in ServerScriptService, then check View > Output for errors."; text.Parent=notice
 warn("Potion Shop: missing "..description.." ("..name.."). Check ServerScriptService and Output.")
 result=parent:WaitForChild(name); notice:Destroy(); return result
end
local remote=waitForRequired(ReplicatedStorage,"PotionShopEvent","the server")
local gui=Instance.new("ScreenGui"); gui.Name="PotionShopUI"; gui.ResetOnSpawn=false; gui.Parent=playerGui
local function corner(parent, radius) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,radius or 12); c.Parent=parent end
local function label(parent,text,size,pos,dim,color)
 local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Text=text; l.TextColor3=color or Color3.fromRGB(246,237,218); l.Font=Enum.Font.Gotham; l.TextSize=size; l.TextWrapped=true; l.Size=dim; l.Position=pos; l.Parent=parent; return l
end
local function button(parent,text,pos,dim,color)
 local b=Instance.new("TextButton"); b.Text=text; b.Size=dim; b.Position=pos; b.BackgroundColor3=color or Color3.fromRGB(75,105,79); b.TextColor3=Color3.fromRGB(255,248,231); b.Font=Enum.Font.GothamBold; b.TextSize=15; b.TextWrapped=true; b.Parent=parent; corner(b,8); return b
end
local score=label(gui,"0 coins",15,UDim2.new(0,15,0,60),UDim2.fromOffset(180,36)); score.BackgroundColor3=Color3.fromRGB(32,43,38); score.BackgroundTransparency=.1; corner(score,8)
local clearButton=button(gui,"Clear ingredients",UDim2.new(1,-165,0,110),UDim2.fromOffset(150,40),Color3.fromRGB(75,83,75)); clearButton.TextSize=14; clearButton.Visible=false
clearButton.Activated:Connect(function() remote:FireServer("clear") end)
local message=label(gui,"",14,UDim2.new(.5,-220,1,-65),UDim2.fromOffset(440,45),Color3.fromRGB(236,218,170)); message.BackgroundColor3=Color3.fromRGB(32,43,38); message.BackgroundTransparency=.1; corner(message,8); message.Visible=false
local messageVersion=0
-- A client-local customer lets each player see their own order without crowding
-- other players' counters. The server remains responsible for orders and coins.
local timer=label(gui,"",16,UDim2.new(0,15,0,15),UDim2.fromOffset(180,40),Color3.fromRGB(255,225,165)); timer.BackgroundColor3=Color3.fromRGB(32,43,38); timer.BackgroundTransparency=.1; corner(timer,8)
local timerEnd=0
task.spawn(function()
 while gui.Parent do
  local remaining=math.max(0,math.ceil(timerEnd-os.clock()))
  timer.Text="Customer waits: "..remaining.."s"
  timer.TextColor3=remaining<=15 and Color3.fromRGB(255,135,120) or Color3.fromRGB(255,225,165)
  task.wait(.2)
 end
end)
-- The recipe book is available both in the shop and while exploring. Its
-- contents come from the same server-side recipes used to validate brewing.
local bookButton=button(gui,"Recipe book",UDim2.new(1,-150,0,62),UDim2.fromOffset(135,40),Color3.fromRGB(104,83,115))
local book=Instance.new("Frame"); book.Name="RecipeBook"; book.AnchorPoint=Vector2.new(.5,.5); book.Position=UDim2.fromScale(.5,.5); book.Size=UDim2.fromScale(.9,.75); book.BackgroundColor3=Color3.fromRGB(41,48,42); book.Visible=false; book.ZIndex=5; book.Parent=gui; corner(book,14)
local bookLimit=Instance.new("UISizeConstraint"); bookLimit.MaxSize=Vector2.new(520,520); bookLimit.Parent=book
local bookTitle=label(book,"Potion recipe book",23,UDim2.new(.06,0,.03,0),UDim2.new(.7,0,.1,0)); bookTitle.Font=Enum.Font.GothamBold; bookTitle.TextXAlignment=Enum.TextXAlignment.Left; bookTitle.TextScaled=true; bookTitle.ZIndex=6
local closeBook=button(book,"Close",UDim2.new(.78,0,.03,0),UDim2.new(.17,0,.1,0),Color3.fromRGB(95,102,86)); closeBook.ZIndex=6; closeBook.TextScaled=true
local bookList=Instance.new("ScrollingFrame"); bookList.Position=UDim2.new(.06,0,.17,0); bookList.Size=UDim2.new(.88,0,.77,0); bookList.BackgroundTransparency=1; bookList.BorderSizePixel=0; bookList.ScrollBarThickness=6; bookList.AutomaticCanvasSize=Enum.AutomaticSize.Y; bookList.CanvasSize=UDim2.new(); bookList.ZIndex=6; bookList.Parent=book
local bookLayout=Instance.new("UIListLayout"); bookLayout.Padding=UDim.new(0,8); bookLayout.SortOrder=Enum.SortOrder.LayoutOrder; bookLayout.Parent=bookList
local function setBookVisible(visible)
 book.Visible=visible
end
bookButton.Activated:Connect(function() setBookVisible(not book.Visible) end)
closeBook.Activated:Connect(function() setBookVisible(false) end)
local function updateBook(recipes)
 for _,child in ipairs(bookList:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
 for index,recipe in ipairs(recipes) do
  local row=Instance.new("Frame"); row.Size=UDim2.new(1,-8,0,76); row.BackgroundColor3=Color3.fromRGB(57,70,57); row.LayoutOrder=index; row.ZIndex=6; row.Parent=bookList; corner(row,8)
  local title=label(row,recipe.name,17,UDim2.new(.04,0,.08,0),UDim2.new(.9,0,.4,0)); title.TextXAlignment=Enum.TextXAlignment.Left; title.Font=Enum.Font.GothamBold; title.TextScaled=true; title.ZIndex=7
  local details=label(row,table.concat(recipe.ingredients,"  +  ").."   •   "..recipe.reward.." coins",14,UDim2.new(.04,0,.53,0),UDim2.new(.9,0,.34,0),Color3.fromRGB(223,210,166)); details.TextXAlignment=Enum.TextXAlignment.Left; details.TextScaled=true; details.ZIndex=7
 end
end
-- Each player sees their own cauldron contents without changing the shop panel.
local world=waitForRequired(workspace,"MoonlitValley","the shop map")
local upgradeShop=waitForRequired(world,"UpgradeShop","the upgrade shop")
local shopkeeper=waitForRequired(upgradeShop,"Shopkeeper","the upgrade shopkeeper")
local shopkeeperTorso=waitForRequired(shopkeeper,"Torso","the shopkeeper")
local upgradePrompt=waitForRequired(shopkeeperTorso,"BuyUpgrade","the shopkeeper interaction")
upgradePrompt.Triggered:Connect(function() remote:FireServer("upgrade") end)
local cauldron=waitForRequired(world,"Cauldron","the cauldron")
local brewingPrompt=waitForRequired(cauldron,"BrewPotion","the cauldron interaction")
local contentsBillboard=Instance.new("BillboardGui"); contentsBillboard.Name="MyCauldronContents"; contentsBillboard.Adornee=cauldron; contentsBillboard.Size=UDim2.fromOffset(230,70); contentsBillboard.StudsOffset=Vector3.new(0,4,0); contentsBillboard.AlwaysOnTop=true; contentsBillboard.MaxDistance=35; contentsBillboard.Parent=gui
local contentsText=Instance.new("TextLabel"); contentsText.Size=UDim2.fromScale(1,1); contentsText.BackgroundColor3=Color3.fromRGB(32,43,38); contentsText.BackgroundTransparency=.1; contentsText.TextColor3=Color3.fromRGB(255,244,219); contentsText.Font=Enum.Font.GothamBold; contentsText.TextSize=14; contentsText.TextWrapped=true; contentsText.Text="Cauldron: empty\nEquip an ingredient and hold E"; contentsText.Parent=contentsBillboard; corner(contentsText,8)
local brewEndsAt=nil
task.spawn(function()
 while gui.Parent do
  if brewEndsAt then contentsText.Text="Brewing potion...\n"..math.max(0,math.ceil(brewEndsAt-os.clock())).." seconds remaining" end
  task.wait(.1)
 end
end)
local npc, lastCustomerId
local customerModels={}
local npcFolder=Instance.new("Folder"); npcFolder.Name="MyPotionCustomers"; npcFolder.Parent=workspace
local function makePart(model,name,size,offset,color)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color; p.Material=Enum.Material.SmoothPlastic
 p.Anchored=true; p.CanCollide=false; p.CFrame=offset; p.Parent=model; return p
end
local function makeCustomer(name,order,customerId)
 local model=Instance.new("Model"); model.Name=name
 local skinColors={Color3.fromRGB(235,190,155),Color3.fromRGB(193,137,102),Color3.fromRGB(125,83,66),Color3.fromRGB(245,210,180)}
 local skin=skinColors[math.random(1,#skinColors)]
 local colors={Color3.fromRGB(125,87,145),Color3.fromRGB(87,137,112),Color3.fromRGB(160,100,82),Color3.fromRGB(88,116,161)}
 local shirt=colors[math.random(1,#colors)]
 local torso=makePart(model,"Torso",Vector3.new(2,2,1),CFrame.new(0,3,0),shirt); model.PrimaryPart=torso
 local head=makePart(model,"Head",Vector3.new(1.8,1.2,1),CFrame.new(0,4.65,0),skin)
 local round=Instance.new("SpecialMesh"); round.MeshType=Enum.MeshType.Head; round.Parent=head
 local face=Instance.new("Decal"); face.Face=Enum.NormalId.Front; face.Texture="rbxasset://textures/face.png"; face.Parent=head
 local hairColors={Color3.fromRGB(66,44,38),Color3.fromRGB(126,76,48),Color3.fromRGB(224,188,111),Color3.fromRGB(48,40,51)}
 makePart(model,"Hair",Vector3.new(1.85,.35,1.05),CFrame.new(0,5.28,0),hairColors[math.random(1,#hairColors)])
 makePart(model,"LeftArm",Vector3.new(.7,2,.8),CFrame.new(-1.4,3,0),skin)
 makePart(model,"RightArm",Vector3.new(.7,2,.8),CFrame.new(1.4,3,0),skin)
 makePart(model,"LeftLeg",Vector3.new(.8,2,.9),CFrame.new(-.5,1,0),Color3.fromRGB(62,56,66))
 makePart(model,"RightLeg",Vector3.new(.8,2,.9),CFrame.new(.5,1,0),Color3.fromRGB(62,56,66))
 local sign=Instance.new("BillboardGui"); sign.Size=UDim2.fromOffset(230,64); sign.StudsOffset=Vector3.new(0,2,0); sign.AlwaysOnTop=true; sign.Adornee=head; sign.Parent=head
 local text=Instance.new("TextLabel"); text.Name="CustomerLabel"; text.Size=UDim2.fromScale(1,1); text.BackgroundColor3=Color3.fromRGB(33,45,38); text.BackgroundTransparency=.15; text.TextColor3=Color3.fromRGB(255,244,219); text.Text=name..(order and "\nWould like: "..order or ""); text.TextWrapped=true; text.Font=Enum.Font.GothamBold; text.TextSize=14; text.Parent=sign; corner(text,8)
 local prompt=Instance.new("ProximityPrompt"); prompt.Name="ServePotion"; prompt.ActionText="Serve potion"; prompt.ObjectText=name; prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.HoldDuration=1.5; prompt.MaxActivationDistance=8; prompt.RequiresLineOfSight=false; prompt.Enabled=false; prompt.Parent=torso
 prompt.Triggered:Connect(function() remote:FireServer("serve",customerId) end)
 model.Parent=npcFolder
 return model
end
local function moveCustomer(model,startPos,endPos,duration,onDone)
 if not model or not model.Parent then return end
 local value=Instance.new("CFrameValue"); value.Value=startPos; model:PivotTo(startPos)
 local conn=value:GetPropertyChangedSignal("Value"):Connect(function() if model.Parent then model:PivotTo(value.Value) end end)
 local tween=TweenService:Create(value,TweenInfo.new(duration,Enum.EasingStyle.Linear),{Value=endPos})
 tween.Completed:Connect(function() conn:Disconnect(); value:Destroy(); if onDone then onDone() end end); tween:Play()
end
local function showCustomer(state)
 local present={}
 for _,customer in ipairs(state.customers) do present[customer.id]=true end
 for id,model in pairs(customerModels) do
  if not present[id] then
   customerModels[id]=nil
   local prompt=model:FindFirstChild("ServePotion",true); if prompt then prompt.Enabled=false end
   local start=model:GetPivot(); moveCustomer(model,start,CFrame.new(start.Position+Vector3.new(0,0,15)),2,function() model:Destroy() end)
  end
 end
 local positions={CFrame.new(0,4,7),CFrame.new(0,4,11),CFrame.new(0,3,15)}
 for index,customer in ipairs(state.customers) do
  local model=customerModels[customer.id]
  if not model then model=makeCustomer(customer.name,customer.order,customer.id); customerModels[customer.id]=model; model:PivotTo(CFrame.new(positions[index].Position+Vector3.new(0,-1,13))) end
  model.Head.BillboardGui.CustomerLabel.Text=customer.name..(customer.order and "\nWould like: "..customer.order or "")
  local prompt=model.Torso.ServePotion; prompt.Enabled=false
  if index==1 then npc=model end
  moveCustomer(model,model:GetPivot(),positions[index],2.5,function() if npc==model and model.Parent then prompt.Enabled=true end end)
 end
end
remote.OnClientEvent:Connect(function(kind,s)
 if kind=="gathered" then
  local model=s.model
  if not model or not model:IsDescendantOf(world) then return end
  local parts,detectors={},{}
  for _,object in ipairs(model:GetDescendants()) do
   if object:IsA("BasePart") then
    parts[object]=object.LocalTransparencyModifier; object.LocalTransparencyModifier=1
   elseif object:IsA("ClickDetector") then
    detectors[object]=object.MaxActivationDistance; object.MaxActivationDistance=0
   end
  end
  task.delay(s.regrowTime,function()
   for part,transparency in pairs(parts) do if part.Parent then part.LocalTransparencyModifier=transparency end end
   for detector,distance in pairs(detectors) do if detector.Parent then detector.MaxActivationDistance=distance end end
  end)
  return
 end
 if kind~="state" then return end
 if s.customerId~=lastCustomerId then lastCustomerId=s.customerId; showCustomer(s) end
 brewingPrompt.ActionText=#s.selected>=2 and "Brew" or "Add ingredient"
 brewingPrompt.Enabled=not s.canServe and not s.brewing
 brewEndsAt=s.brewing and (os.clock()+s.brewTimeLeft) or nil
 contentsText.Text=s.brewing and "Brewing potion..." or (s.canServe and "Cauldron: potion ready!" or ("Cauldron: "..(#s.selected>0 and table.concat(s.selected," + ") or "empty").."\n"..(#s.selected==2 and "Unequip and hold E to brew" or "Equip an ingredient and hold E")))
 updateBook(s.recipes)
 timerEnd=os.clock()+s.timeLeft
 clearButton.Visible=not s.canServe and not s.brewing and #s.selected>0
 upgradePrompt.Enabled=s.upgrade<3
 upgradePrompt.ActionText="Lounge upgrade: "..s.upgradeCost.." coins (+20s)"
 score.Text=s.coins.." coins   •   Served "..s.served
 messageVersion+=1
 local version=messageVersion
 message.Text=s.message; message.Visible=true
 task.delay(5,function() if messageVersion==version then message.Visible=false end end)
end)
remote:FireServer("ready")
