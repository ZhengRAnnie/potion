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

local function snapshot(player, message)
 local s=sessions[player]; if not s then return end
 local r=recipes[s.recipe]
 Remote:FireClient(player,"state",{coins=s.coins, served=s.served, customer=s.customer, customerId=s.customerId, order=r.name, ingredients=r.ingredients, selected=s.selected, message=message or "Choose two ingredients, then brew.", canServe=s.brewed, recipes=recipes})
end
local function newCustomer(s)
 s.customerId=(s.customerId or 0)+1
 s.customer=names[rng:NextInteger(1,#names)]
 s.recipe=rng:NextInteger(1,#recipes)
 s.selected={}; s.brewed=false
end
local function start(player)
 if sessions[player] then return end
 local s={coins=0,served=0}; sessions[player]=s; newCustomer(s)
end
Players.PlayerAdded:Connect(start)
Players.PlayerRemoving:Connect(function(player) sessions[player]=nil end)
for _,p in ipairs(Players:GetPlayers()) do start(p) end
Remote.OnServerEvent:Connect(function(player, action, value)
 local s=sessions[player]; if not s then return end
 if action=="ready" then snapshot(player)
 elseif action=="add" and not s.brewed then
  local valid={Moonflower=true,Berry=true,Mint=true,Mushroom=true,Crystal=true}
  if type(value)=="string" and valid[value] and #s.selected<2 then table.insert(s.selected,value) end
  snapshot(player)
 elseif action=="clear" and not s.brewed then s.selected={}; snapshot(player,"Cauldron cleared. Try a new combination.")
 elseif action=="brew" and not s.brewed then
  if #s.selected~=2 then snapshot(player,"Add two ingredients first!"); return end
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
