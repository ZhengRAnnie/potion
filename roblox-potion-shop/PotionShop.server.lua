-- Place in ServerScriptService. Creates a small shop and handles all game rules.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remote = Instance.new("RemoteEvent")
Remote.Name = "PotionShopEvent"
-- Publish the remote only after the world, player sessions, and handlers are ready.

local recipes = {
 {name="Healing Potion", ingredients={"Moonflower", "Berry"}, reward=15, color=Color3.fromRGB(240,100,130)},
 {name="Speed Potion", ingredients={"Berry", "Mint"}, reward=20, color=Color3.fromRGB(105,210,170)},
 {name="Night Vision Potion", ingredients={"Moonflower", "Mushroom"}, reward=25, color=Color3.fromRGB(157,120,230)},
 {name="Sparkle Potion", ingredients={"Crystal", "Berry"}, reward=30, color=Color3.fromRGB(245,195,95)},
 {name="Forest Potion", ingredients={"Mint", "Mushroom"}, reward=20, color=Color3.fromRGB(105,190,110)},
}
local names = {"Pip", "Hazel", "Clover", "Milo", "Fern", "Juniper", "Ash"}
local sessions = {}
local rng = Random.new()
local WAIT_SECONDS = 240
local GATHER_COOLDOWN = 8
local BREW_SECONDS = 30
local CUSTOMER_COUNT = 3

-- Build a complete map from parts so the experience needs no external assets.
local world=Instance.new("Folder"); world.Name="MoonlitValley"; world.Parent=workspace
local function part(name,size,position,color,material,parent)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=position; p.Color=color
 p.Material=material or Enum.Material.Wood; p.Anchored=true; p.TopSurface=Enum.SurfaceType.Smooth
 p.Parent=parent or world; return p
end
local function ball(name,size,pos,color,material,parent)
 local p=part(name,size,pos,color,material,parent); p.Shape=Enum.PartType.Ball; return p
end
local green=Color3.fromRGB(86,122,79)
part("Meadow",Vector3.new(200,2,200),Vector3.new(0,-1,0),green,Enum.Material.Grass)
-- Paths guide players from the shop to each gathering area.
local pathColor=Color3.fromRGB(149,133,101)
part("NorthPath",Vector3.new(9,.15,80),Vector3.new(0,.08,-51),pathColor,Enum.Material.Ground)
part("SouthPath",Vector3.new(9,.15,74),Vector3.new(0,.08,51),pathColor,Enum.Material.Ground)
part("WestPath",Vector3.new(76,.15,9),Vector3.new(-49,.08,0),pathColor,Enum.Material.Ground)
part("EastPath",Vector3.new(76,.15,9),Vector3.new(49,.08,0),pathColor,Enum.Material.Ground)
part("ShopFloor",Vector3.new(32,1,26),Vector3.new(0,.5,0),Color3.fromRGB(118,82,62))
part("BackWall",Vector3.new(32,15,1),Vector3.new(0,8,-13),Color3.fromRGB(104,78,74))
part("LeftWall",Vector3.new(1,15,26),Vector3.new(-16,8,0),Color3.fromRGB(104,78,74))
part("RightWall",Vector3.new(1,15,26),Vector3.new(16,8,0),Color3.fromRGB(104,78,74))
part("Roof",Vector3.new(34,1,28),Vector3.new(0,16,0),Color3.fromRGB(69,66,73),Enum.Material.Slate)
part("Counter",Vector3.new(22,4,3),Vector3.new(0,2.5,3),Color3.fromRGB(101,65,45))
part("CounterTop",Vector3.new(23,.5,4),Vector3.new(0,4.75,3),Color3.fromRGB(179,128,84))
for _,x in ipairs({-12,12}) do
 part("Shelf",Vector3.new(6,.4,1),Vector3.new(x,7,-12),Color3.fromRGB(161,115,75))
 for i=-1,1 do
  local bottle=part("DisplayBottle",Vector3.new(.7,1.4,.7),Vector3.new(x+i*1.4,7.9,-12),Color3.fromRGB(119+i*30,180,155),Enum.Material.Glass)
  bottle.Transparency=.25; bottle.CanCollide=false
 end
end
part("BrewingTable",Vector3.new(6,.7,6),Vector3.new(-9,.85,-5),Color3.fromRGB(134,91,63))
local cauldron=ball("Cauldron",Vector3.new(4,3,4),Vector3.new(-9,2,-5),Color3.fromRGB(40,50,43),Enum.Material.Metal)
local brew=part("BubblingBrew",Vector3.new(3.1,.15,3.1),Vector3.new(-9,3.3,-5),Color3.fromRGB(129,208,154),Enum.Material.Neon); brew.CanCollide=false
local spawn=Instance.new("SpawnLocation"); spawn.Name="ShopSpawn"; spawn.Size=Vector3.new(5,1,5); spawn.Position=Vector3.new(0,1.1,-6); spawn.Anchored=true; spawn.Neutral=true; spawn.Transparency=1; spawn.Parent=world
local function sign(text,pos)
 local post=part("Signpost",Vector3.new(.5,5,.5),pos+Vector3.new(0,2.5,0),Color3.fromRGB(100,72,48))
 local board=part("Sign",Vector3.new(7,2,.5),pos+Vector3.new(0,4.5,0),Color3.fromRGB(104,70,47))
 local gui=Instance.new("BillboardGui"); gui.Size=UDim2.fromOffset(180,45); gui.AlwaysOnTop=true; gui.Adornee=board; gui.Parent=board
 local t=Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.Text=text; t.Font=Enum.Font.GothamBold; t.TextSize=15; t.TextColor3=Color3.fromRGB(255,241,202); t.TextStrokeTransparency=.25; t.Parent=gui
end
sign("MOONFLOWER MEADOW",Vector3.new(-24,0,-5)); sign("BERRY GROVE",Vector3.new(24,0,-5)); sign("MINT BROOK",Vector3.new(-5,0,-23)); sign("MUSHROOM WOODS",Vector3.new(7,0,25)); sign("CRYSTAL HOLLOW",Vector3.new(24,0,12))
local function tree(x,z,scale)
 scale=scale or 1
 part("TreeTrunk",Vector3.new(2,8*scale,2),Vector3.new(x,4*scale,z),Color3.fromRGB(104,72,51))
 for _,o in ipairs({{-2,0,0},{2,0,0},{0,2,0}}) do ball("Leaves",Vector3.new(7,6,7)*scale,Vector3.new(x+o[1]*scale,8*scale+o[2]*scale,z),Color3.fromRGB(58,100+math.random(0,35),68),Enum.Material.Grass) end
end
for _,v in ipairs({{-84,-80},{-70,-72},{-80,72},{-72,55},{72,-75},{85,-60},{76,65},{62,78},{-35,65},{32,70},{-60,45},{60,42},{-72,20},{76,15},{-28,-77},{30,-76}}) do tree(v[1],v[2],1) end
-- Brook and stepping stones.
part("Brook",Vector3.new(30,.18,15),Vector3.new(0,.12,-62),Color3.fromRGB(88,160,174),Enum.Material.Glass).Transparency=.25
for x=-12,12,6 do ball("SteppingStone",Vector3.new(4,.6,3),Vector3.new(x,.4,-62),Color3.fromRGB(140,151,142),Enum.Material.Slate) end
-- Crystal hollow has a rocky ring; the meadow has a little pond.
for i=1,8 do local a=i*math.pi/4; ball("HollowRock",Vector3.new(7,4,6),Vector3.new(65+math.cos(a)*15,2,48+math.sin(a)*15),Color3.fromRGB(104,103,122),Enum.Material.Slate) end
ball("Pond",Vector3.new(20,.3,14),Vector3.new(-60,.1,-40),Color3.fromRGB(95,166,174),Enum.Material.Glass).Transparency=.3
local spots={
 {name="Moonflower",x=-55,z=-35},{name="Moonflower",x=-69,z=-28},{name="Moonflower",x=-52,z=-52},
 {name="Berry",x=58,z=-38},{name="Berry",x=72,z=-30},{name="Berry",x=54,z=-53},
 {name="Mint",x=-10,z=-55},{name="Mint",x=11,z=-55},{name="Mint",x=0,z=-73},
 {name="Mushroom",x=-22,z=58},{name="Mushroom",x=1,z=65},{name="Mushroom",x=18,z=55},
 {name="Crystal",x=58,z=44},{name="Crystal",x=69,z=47},{name="Crystal",x=65,z=55},
}
local snapshot
local toolColors={Moonflower=Color3.fromRGB(245,235,192), Berry=Color3.fromRGB(146,65,142), Mint=Color3.fromRGB(71,188,120), Mushroom=Color3.fromRGB(188,80,90), Crystal=Color3.fromRGB(116,218,232)}
local function giveIngredient(player,name)
 local backpack=player:FindFirstChildOfClass("Backpack")
 if not backpack then return end
 local tool=Instance.new("Tool"); tool.Name=name; tool.ToolTip="Equip and hold E at the cauldron"; tool.CanBeDropped=false; tool:SetAttribute("PotionIngredient",name)
 local handle=Instance.new("Part"); handle.Name="Handle"; handle.Size=Vector3.new(1,1,1); handle.Shape=Enum.PartType.Ball; handle.Color=toolColors[name]; handle.Material=Enum.Material.SmoothPlastic; handle.CanCollide=false; handle.Parent=tool
 tool.Parent=backpack
end
local function removePotion(player)
 for _,container in pairs({player:FindFirstChildOfClass("Backpack"),player.Character}) do
  if container then
   for _,tool in ipairs(container:GetChildren()) do
    if tool:IsA("Tool") and tool:GetAttribute("PotionOrder") then tool:Destroy() end
   end
  end
 end
end
local function givePotion(player,recipe)
 local backpack=player:FindFirstChildOfClass("Backpack")
 if not backpack then return end
 local tool=Instance.new("Tool"); tool.Name=recipe.name; tool.ToolTip="Serve this potion to your customer"; tool.CanBeDropped=false; tool:SetAttribute("PotionOrder",true)
 local handle=Instance.new("Part"); handle.Name="Handle"; handle.Size=Vector3.new(1,1.4,1); handle.Color=recipe.color; handle.Material=Enum.Material.Glass; handle.Transparency=.2; handle.CanCollide=false; handle.Parent=tool
 tool.Parent=backpack
end
local function restoreSelected(player,s)
 if not s.brewed then
  for _,name in ipairs(s.selected or {}) do s.inventory[name]+=1; giveIngredient(player,name) end
 end
 s.selected={}
end
for index,spot in ipairs(spots) do
 local model=Instance.new("Model"); model.Name=spot.name; model.Parent=world
 local pos=Vector3.new(spot.x,0,spot.z)
 local node=part("GatherTarget",Vector3.new(3,3,3),pos+Vector3.new(0,1.5,0),Color3.new(1,1,1),Enum.Material.SmoothPlastic,model); node.Transparency=1; node.CanCollide=false
 local function piece(name,size,offset,color,shape,material)
  local p=part(name,size,pos+offset,color,material,model); p.CanCollide=false; if shape then p.Shape=shape end; return p
 end
 if spot.name=="Moonflower" then
  piece("Stem",Vector3.new(.3,2,.3),Vector3.new(0,1,0),Color3.fromRGB(67,146,80))
  for i=1,6 do local a=i*math.pi/3; piece("Petal",Vector3.new(1.1,.5,1.1),Vector3.new(math.cos(a)*.7,2.2,math.sin(a)*.7),Color3.fromRGB(245,235,192),Enum.PartType.Ball,Enum.Material.Neon) end
  piece("FlowerCenter",Vector3.new(.7,.5,.7),Vector3.new(0,2.25,0),Color3.fromRGB(242,193,81),Enum.PartType.Ball)
 elseif spot.name=="Berry" then
  for i=1,5 do local a=i*math.pi*2/5; piece("Leaves",Vector3.new(2,2,2),Vector3.new(math.cos(a),1,math.sin(a)),Color3.fromRGB(67,120,65),Enum.PartType.Ball,Enum.Material.Grass); piece("Berry",Vector3.new(.6,.6,.6),Vector3.new(math.cos(a)*1.35,1.5,math.sin(a)*1.35),Color3.fromRGB(146,65,142),Enum.PartType.Ball) end
 elseif spot.name=="Mint" then
  for i=1,5 do local a=i*math.pi*2/5; piece("MintLeaf",Vector3.new(.7,1.5,.7),Vector3.new(math.cos(a)*.6,1,math.sin(a)*.6),Color3.fromRGB(71,188,120),Enum.PartType.Ball,Enum.Material.Grass) end
 elseif spot.name=="Mushroom" then
  piece("Stalk",Vector3.new(.8,1.5,.8),Vector3.new(0,.75,0),Color3.fromRGB(237,221,192))
  piece("Cap",Vector3.new(3,1.3,3),Vector3.new(0,1.7,0),Color3.fromRGB(188,80,90),Enum.PartType.Ball)
  for i=1,4 do local a=i*math.pi/2; piece("Spot",Vector3.new(.45,.2,.45),Vector3.new(math.cos(a)*.7,2.25,math.sin(a)*.7),Color3.fromRGB(255,237,213),Enum.PartType.Ball) end
 else
  for i=1,3 do local crystal=piece("CrystalShard",Vector3.new(.8,2+i*.5,.8),Vector3.new((i-2)*.9,1.4,0),Color3.fromRGB(116,218,232),nil,Enum.Material.Neon); crystal.Orientation=Vector3.new(0,25*i,(i-2)*15) end
 end
 node.CanQuery=false
 local function gather(player)
  local s=sessions[player]; if not s then return end
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root or (root.Position-node.Position).Magnitude>12 then return end
  local now=os.clock(); local last=s.gatheredAt[index] or -math.huge
  if now-last<GATHER_COOLDOWN then snapshot(player,spot.name.." is regrowing. Try another nearby."); return end
  if s.inventory[spot.name]>=99 then snapshot(player,"Your "..spot.name.." inventory is full."); return end
  s.gatheredAt[index]=now; s.inventory[spot.name]+=1; giveIngredient(player,spot.name)
  Remote:FireClient(player,"gathered",{model=model,regrowTime=GATHER_COOLDOWN})
 end
 -- Each visible part can be clicked or tapped, including petals and berries.
 for _,piecePart in ipairs(model:GetChildren()) do
  if piecePart:IsA("BasePart") and piecePart~=node then
   local click=Instance.new("ClickDetector"); click.MaxActivationDistance=10; click.Parent=piecePart
   click.MouseClick:Connect(gather)
  end
 end
end

-- Spread the valley landmarks and gathering nodes out while keeping the shop
-- itself in place. Paths and the ground are enlarged so every area stays reachable.
local MAP_SCALE=1.8
for _,object in ipairs(world:GetChildren()) do
 if object:IsA("Model") then
  local pivot=object:GetPivot()
  object:PivotTo(pivot+Vector3.new(pivot.Position.X*(MAP_SCALE-1),0,pivot.Position.Z*(MAP_SCALE-1)))
 elseif object:IsA("BasePart") then
  if object.Name=="Meadow" then
   object.Size=Vector3.new(360,object.Size.Y,360)
  elseif object.Name:find("Path") then
   object.Size=Vector3.new(object.Size.X*MAP_SCALE,object.Size.Y,object.Size.Z*MAP_SCALE)
   object.Position=Vector3.new(object.Position.X*MAP_SCALE,object.Position.Y,object.Position.Z*MAP_SCALE)
  elseif math.max(math.abs(object.Position.X),math.abs(object.Position.Z))>20 then
   object.Position=Vector3.new(object.Position.X*MAP_SCALE,object.Position.Y,object.Position.Z*MAP_SCALE)
  end
 end
end

-- A separate building sells the lounge upgrade. It is built after the valley
-- is scaled so its counter and interaction remain at their intended positions.
local upgradeShop=Instance.new("Folder"); upgradeShop.Name="UpgradeShop"; upgradeShop.Parent=world
local function shopPart(name,size,pos,color,material)
 return part(name,size,pos,color,material or Enum.Material.Wood,upgradeShop)
end
local wallColor=Color3.fromRGB(92,103,92)
shopPart("Floor",Vector3.new(22,1,18),Vector3.new(42,.5,12),Color3.fromRGB(130,95,70))
shopPart("BackWall",Vector3.new(22,11,1),Vector3.new(42,6.5,3),wallColor)
shopPart("LeftWall",Vector3.new(1,11,18),Vector3.new(31,6.5,12),wallColor)
shopPart("RightWall",Vector3.new(1,11,18),Vector3.new(53,6.5,12),wallColor)
shopPart("Roof",Vector3.new(24,1,20),Vector3.new(42,12.5,12),Color3.fromRGB(75,65,80),Enum.Material.Slate)
shopPart("Counter",Vector3.new(14,3.5,2),Vector3.new(42,2.75,12),Color3.fromRGB(101,65,45))
shopPart("CounterTop",Vector3.new(15,.4,3),Vector3.new(42,4.7,12),Color3.fromRGB(179,128,84))
local shopSign=shopPart("UpgradeShopSign",Vector3.new(10,2,.4),Vector3.new(42,10,21),Color3.fromRGB(73,58,67))
local signGui=Instance.new("SurfaceGui"); signGui.Face=Enum.NormalId.Back; signGui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud; signGui.PixelsPerStud=40; signGui.Parent=shopSign
local signText=Instance.new("TextLabel"); signText.Size=UDim2.fromScale(1,1); signText.BackgroundTransparency=1; signText.Text="SHOP UPGRADES"; signText.TextColor3=Color3.fromRGB(255,244,219); signText.Font=Enum.Font.GothamBold; signText.TextScaled=true; signText.Parent=signGui
local keeper=Instance.new("Model"); keeper.Name="Shopkeeper"; keeper.Parent=upgradeShop
local function keeperPart(name,size,pos,color)
 local p=part(name,size,pos,color,Enum.Material.SmoothPlastic,keeper); p.CanCollide=false; return p
end
local skin=Color3.fromRGB(205,155,120)
local keeperTorso=keeperPart("Torso",Vector3.new(2,2,1),Vector3.new(42,4,8),Color3.fromRGB(105,87,135))
local keeperHead=keeperPart("Head",Vector3.new(1.8,1.2,1),Vector3.new(42,5.65,8),skin)
local headMesh=Instance.new("SpecialMesh"); headMesh.MeshType=Enum.MeshType.Head; headMesh.Parent=keeperHead
local face=Instance.new("Decal"); face.Face=Enum.NormalId.Back; face.Texture="rbxasset://textures/face.png"; face.Parent=keeperHead
keeperPart("Hair",Vector3.new(1.85,.35,1.05),Vector3.new(42,6.28,8),Color3.fromRGB(72,48,42))
keeperPart("LeftArm",Vector3.new(.7,2,.8),Vector3.new(40.6,4,8),skin)
keeperPart("RightArm",Vector3.new(.7,2,.8),Vector3.new(43.4,4,8),skin)
keeperPart("LeftLeg",Vector3.new(.8,2,.9),Vector3.new(41.5,2,8),Color3.fromRGB(62,56,66))
keeperPart("RightLeg",Vector3.new(.8,2,.9),Vector3.new(42.5,2,8),Color3.fromRGB(62,56,66))
local upgradePrompt=Instance.new("ProximityPrompt"); upgradePrompt.Name="BuyUpgrade"; upgradePrompt.ActionText="Upgrade lounge"; upgradePrompt.ObjectText="Shopkeeper"; upgradePrompt.KeyboardKeyCode=Enum.KeyCode.E; upgradePrompt.HoldDuration=1.5; upgradePrompt.MaxActivationDistance=9; upgradePrompt.RequiresLineOfSight=false; upgradePrompt.Parent=keeperTorso

snapshot = function(player, message)
 local s=sessions[player]; if not s then return end
 local r=recipes[s.recipe]
 local customers={}
 for index,customer in ipairs(s.queue) do table.insert(customers,{id=customer.id,name=customer.name,order=index==1 and recipes[customer.recipe].name or nil}) end
 Remote:FireClient(player,"state",{coins=s.coins, served=s.served, customer=s.customer, customerId=s.customerId, customers=customers, order=r.name, ingredients=r.ingredients, selected=s.selected, message=message or "Choose two ingredients, then brew.", canServe=s.brewed, brewing=s.brewing or false, brewTimeLeft=s.brewing and math.max(0,s.brewEndsAt-os.clock()) or 0, recipes=recipes, inventory=s.inventory, timeLeft=math.max(0,s.deadline-os.clock()), upgrade=s.upgrade, upgradeCost=(s.upgrade+1)*50})
end
local function addCustomer(s)
 s.nextCustomerId=(s.nextCustomerId or 0)+1
 local used={}
 for _,customer in ipairs(s.queue) do used[customer.name]=true end
 local available={}
 for _,name in ipairs(names) do if not used[name] then table.insert(available,name) end end
 table.insert(s.queue,{id=s.nextCustomerId,name=available[rng:NextInteger(1,#available)],recipe=rng:NextInteger(1,#recipes)})
end
local function newCustomer(s,player)
 if player then restoreSelected(player,s); removePotion(player) end
 if not s.queue then s.queue={} else table.remove(s.queue,1) end
 while #s.queue<CUSTOMER_COUNT do addCustomer(s) end
 local customer=s.queue[1]
 s.customerId=customer.id; s.customer=customer.name; s.recipe=customer.recipe
 s.selected={}; s.brewed=false; s.brewing=false; s.deadline=os.clock()+WAIT_SECONDS+s.upgrade*20
end
-- Brewing is triggered only by the table prompt, never by a client remote.
local brewingPrompt=Instance.new("ProximityPrompt")
brewingPrompt.Name="BrewPotion"; brewingPrompt.ActionText="Add ingredient"; brewingPrompt.ObjectText="Cauldron"
brewingPrompt.KeyboardKeyCode=Enum.KeyCode.E; brewingPrompt.HoldDuration=1.5; brewingPrompt.MaxActivationDistance=8; brewingPrompt.RequiresLineOfSight=false; brewingPrompt.Parent=cauldron
brewingPrompt.Triggered:Connect(function(player)
 local s=sessions[player]; if not s then return end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root or (root.Position-cauldron.Position).Magnitude>10 then return end
 if os.clock()>=s.deadline then
  local name=s.customer; newCustomer(s,player); snapshot(player,name.." ran out of patience and left. A new customer has arrived!"); return
 end
 if s.brewed then snapshot(player,"Your potion is ready. Serve it to your customer!"); return end
 if s.brewing then return end
 local held=player.Character and player.Character:FindFirstChildOfClass("Tool")
 local ingredient=held and held:GetAttribute("PotionIngredient")
 if ingredient and s.inventory[ingredient] and s.inventory[ingredient]>0 then
  if #s.selected>=2 then snapshot(player,"The cauldron is full. Unequip your ingredient and hold E to brew."); return end
  s.inventory[ingredient]-=1; table.insert(s.selected,ingredient); held:Destroy()
  snapshot(player,ingredient.." added to the cauldron. "..(#s.selected==2 and "Unequip your ingredient and hold E to brew." or "Hold another ingredient and add it.")); return
 end
 if #s.selected~=2 then snapshot(player,"Equip an ingredient from your backpack, then hold E at the cauldron."); return end
 local needed=recipes[s.recipe].ingredients
 local correct=(s.selected[1]==needed[1] and s.selected[2]==needed[2]) or (s.selected[1]==needed[2] and s.selected[2]==needed[1])
 s.brewing=true
 s.brewEndsAt=os.clock()+BREW_SECONDS
 local customerId=s.customerId
 snapshot(player,"Brewing your potion... Please wait "..BREW_SECONDS.." seconds.")
 task.delay(BREW_SECONDS,function()
  if sessions[player]~=s or s.customerId~=customerId or not s.brewing or os.clock()>=s.deadline then return end
  s.brewing=false
  if correct then s.brewed=true; givePotion(player,recipes[s.recipe]); snapshot(player,"Perfect! Your potion is in your backpack and ready to serve.")
  else s.selected={}; snapshot(player,"That combination fizzled! Check the recipe and try again.") end
 end)
end)
local function start(player)
 if sessions[player] then return end
 local s={coins=0,served=0,upgrade=0,inventory={Moonflower=0,Berry=0,Mint=0,Mushroom=0,Crystal=0},gatheredAt={}}; sessions[player]=s; newCustomer(s,player)
 local function rebuildTools(character)
  local backpack=player:WaitForChild("Backpack",10); if not backpack or sessions[player]~=s or player.Character~=character then return end
  for _,container in ipairs({backpack,character}) do
   for _,tool in ipairs(container:GetChildren()) do if tool:IsA("Tool") and (tool:GetAttribute("PotionIngredient") or tool:GetAttribute("PotionOrder")) then tool:Destroy() end end
  end
  for name,count in pairs(s.inventory) do for _=1,count do giveIngredient(player,name) end end
  if s.brewed then givePotion(player,recipes[s.recipe]) end
 end
 player.CharacterAdded:Connect(function(character) task.defer(rebuildTools,character) end)
 if player.Character then task.defer(rebuildTools,player.Character) end
end
Players.PlayerAdded:Connect(start)
Players.PlayerRemoving:Connect(function(player) sessions[player]=nil end)
for _,p in ipairs(Players:GetPlayers()) do start(p) end
task.spawn(function()
 while true do
  task.wait(0.5)
  for player,s in pairs(sessions) do
   if os.clock()>=s.deadline then
    local name=s.customer; newCustomer(s,player)
    snapshot(player,name.." ran out of patience and left. A new customer has arrived!")
   end
  end
 end
end)
Remote.OnServerEvent:Connect(function(player, action, value)
 local s=sessions[player]; if not s then return end
 if os.clock()>=s.deadline then
  local name=s.customer; newCustomer(s,player); snapshot(player,name.." ran out of patience and left. A new customer has arrived!"); return
 end
 if action=="ready" then snapshot(player)
 elseif action=="upgrade" then
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root or (root.Position-keeperTorso.Position).Magnitude>10 then return end
  local cost=(s.upgrade+1)*50
  if s.upgrade>=3 then snapshot(player,"Your customer lounge is fully upgraded!")
  elseif s.coins<cost then snapshot(player,"You need "..cost.." coins to upgrade the lounge.")
  else s.coins-=cost; s.upgrade+=1; s.deadline+=20; snapshot(player,"Lounge upgraded! Customers will wait 20 seconds longer.") end
 elseif action=="add" and not s.brewed then
  snapshot(player,"Equip the ingredient from your backpack and hold E at the cauldron to add it.")
 elseif action=="clear" and not s.brewed and not s.brewing then
  restoreSelected(player,s); snapshot(player,"Ingredients returned to your backpack.")
 elseif action=="serve" then
  if value~=s.customerId then return end
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root or (root.Position-Vector3.new(0,4,7)).Magnitude>9 then snapshot(player,"Move closer to your customer to serve them."); return end
  if not s.brewed then snapshot(player,"Brew your customer's potion before serving."); return end
  local reward=recipes[s.recipe].reward; local customer=s.customer
  s.coins+=reward; s.served+=1; newCustomer(s,player)
  snapshot(player,customer.." loved it! You earned "..reward.." coins. A new customer is here!")
 end
end)

-- The client waits for this event before requesting its first state.
Remote.Parent = ReplicatedStorage
