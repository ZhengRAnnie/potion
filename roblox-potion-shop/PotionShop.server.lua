-- Place in ServerScriptService. Creates a small shop and handles all game rules.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remote = Instance.new("RemoteEvent")
Remote.Name = "PotionShopEvent"
Remote.Parent = ReplicatedStorage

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
local WAIT_SECONDS = 90
local GATHER_COOLDOWN = 8

local function part(name, size, position, color, material)
 local p = Instance.new("Part")
 p.Name=name; p.Size=size; p.Position=position; p.Color=color; p.Material=material or Enum.Material.Wood
 p.Anchored=true; p.TopSurface=Enum.SurfaceType.Smooth; p.Parent=workspace
 return p
end
-- Only create the starter set once. You can replace these parts with your own shop.
if not workspace:FindFirstChild("PotionShopFloor") then
 part("PotionShopFloor", Vector3.new(60,1,60), Vector3.new(0,-0.5,0), Color3.fromRGB(91,111,78), Enum.Material.Grass)
 part("ShopFloor", Vector3.new(32,1,26), Vector3.new(0,0,0), Color3.fromRGB(103,74,58))
 part("BackWall", Vector3.new(32,16,1), Vector3.new(0,8,-13), Color3.fromRGB(92,73,75))
 part("LeftWall", Vector3.new(1,16,26), Vector3.new(-16,8,0), Color3.fromRGB(92,73,75))
 part("RightWall", Vector3.new(1,16,26), Vector3.new(16,8,0), Color3.fromRGB(92,73,75))
 part("Counter", Vector3.new(22,4,3), Vector3.new(0,2,3), Color3.fromRGB(101,65,45))
 part("CounterTop", Vector3.new(23,0.5,4), Vector3.new(0,4.25,3), Color3.fromRGB(169,120,78))
 local spawn = Instance.new("SpawnLocation"); spawn.Name="ShopSpawn"; spawn.Size=Vector3.new(6,1,6); spawn.Position=Vector3.new(0,1,-5); spawn.Anchored=true; spawn.Neutral=true; spawn.Transparency=0.5; spawn.Parent=workspace
end

-- Gather spots are shared in the world, but each player has their own cooldown.
local spots = {
 {name="Moonflower", position=Vector3.new(-22,1, -8), color=Color3.fromRGB(245,225,153)},
 {name="Berry", position=Vector3.new(22,1,-9), color=Color3.fromRGB(145,70,160)},
 {name="Mint", position=Vector3.new(-22,1,8), color=Color3.fromRGB(75,180,107)},
 {name="Mushroom", position=Vector3.new(22,1,8), color=Color3.fromRGB(220,100,95)},
 {name="Crystal", position=Vector3.new(0,1,25), color=Color3.fromRGB(100,210,230)},
}
local gatherFolder=Instance.new("Folder"); gatherFolder.Name="PotionGatherSpots"; gatherFolder.Parent=workspace
local snapshot
for _,spot in ipairs(spots) do
 local node=Instance.new("Part"); node.Name=spot.name; node.Shape=Enum.PartType.Ball; node.Size=Vector3.new(2,2,2); node.Position=spot.position; node.Anchored=true; node.Color=spot.color; node.Material=Enum.Material.Neon; node.Parent=gatherFolder
 local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Gather"; prompt.ObjectText=spot.name; prompt.HoldDuration=0.5; prompt.MaxActivationDistance=10; prompt.Parent=node
 prompt.Triggered:Connect(function(player)
  local s=sessions[player]; if not s then return end
  local now=os.clock(); local last=s.gatheredAt[spot.name] or -math.huge
  if now-last<GATHER_COOLDOWN then snapshot(player,spot.name.." needs a moment to grow back."); return end
  s.gatheredAt[spot.name]=now; s.inventory[spot.name]+=1
  snapshot(player,"Gathered 1 "..spot.name.."! Open the shop to add it to the cauldron.")
 end)
end

snapshot = function(player, message)
 local s=sessions[player]; if not s then return end
 local r=recipes[s.recipe]
 Remote:FireClient(player,"state",{coins=s.coins, served=s.served, customer=s.customer, customerId=s.customerId, order=r.name, ingredients=r.ingredients, selected=s.selected, message=message or "Choose two ingredients, then brew.", canServe=s.brewed, recipes=recipes, inventory=s.inventory, timeLeft=math.max(0,s.deadline-os.clock())})
end
local function newCustomer(s)
 s.customerId=(s.customerId or 0)+1
 s.customer=names[rng:NextInteger(1,#names)]
 s.recipe=rng:NextInteger(1,#recipes)
 s.selected={}; s.brewed=false; s.deadline=os.clock()+WAIT_SECONDS
end
local function start(player)
 if sessions[player] then return end
 local s={coins=0,served=0,inventory={Moonflower=0,Berry=0,Mint=0,Mushroom=0,Crystal=0},gatheredAt={}}; sessions[player]=s; newCustomer(s)
end
Players.PlayerAdded:Connect(start)
Players.PlayerRemoving:Connect(function(player) sessions[player]=nil end)
for _,p in ipairs(Players:GetPlayers()) do start(p) end
task.spawn(function()
 while true do
  task.wait(0.5)
  for player,s in pairs(sessions) do
   if os.clock()>=s.deadline then
    local name=s.customer; newCustomer(s)
    snapshot(player,name.." ran out of patience and left. A new customer has arrived!")
   end
  end
 end
end)
Remote.OnServerEvent:Connect(function(player, action, value)
 local s=sessions[player]; if not s then return end
 if os.clock()>=s.deadline then
  local name=s.customer; newCustomer(s); snapshot(player,name.." ran out of patience and left. A new customer has arrived!"); return
 end
 if action=="ready" then snapshot(player)
 elseif action=="add" and not s.brewed then
  local valid={Moonflower=true,Berry=true,Mint=true,Mushroom=true,Crystal=true}
  if type(value)=="string" and valid[value] and #s.selected<2 then
   local used=0; for _,item in ipairs(s.selected) do if item==value then used+=1 end end
   if s.inventory[value]>used then table.insert(s.selected,value)
   else snapshot(player,"You need to find more "..value.." first!"); return end
  end
  snapshot(player)
 elseif action=="clear" and not s.brewed then s.selected={}; snapshot(player,"Cauldron cleared. Try a new combination.")
 elseif action=="brew" and not s.brewed then
  if #s.selected~=2 then snapshot(player,"Add two ingredients first!"); return end
  for _,item in ipairs(s.selected) do s.inventory[item]-=1 end
  local needed=recipes[s.recipe].ingredients
  local correct=(s.selected[1]==needed[1] and s.selected[2]==needed[2]) or (s.selected[1]==needed[2] and s.selected[2]==needed[1])
  if correct then s.brewed=true; snapshot(player,"Perfect! Your potion is ready to serve.")
  else s.selected={}; snapshot(player,"That combination fizzled! Check the recipe and try again.") end
 elseif action=="serve" and s.brewed then
  local reward=recipes[s.recipe].reward; local customer=s.customer
  s.coins+=reward; s.served+=1; newCustomer(s)
  snapshot(player,customer.." loved it! You earned "..reward.." coins. A new customer is here!")
 end
end)
