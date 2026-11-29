-- Place in StarterPlayer > StarterPlayerScripts as a LocalScript.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("PotionShopEvent")
local gui=Instance.new("ScreenGui"); gui.Name="PotionShopUI"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local function corner(parent, radius) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,radius or 12); c.Parent=parent end
local function label(parent,text,size,pos,dim,color)
 local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Text=text; l.TextColor3=color or Color3.fromRGB(246,237,218); l.Font=Enum.Font.Gotham; l.TextSize=size; l.TextWrapped=true; l.Size=dim; l.Position=pos; l.Parent=parent; return l
end
local function button(parent,text,pos,dim,color)
 local b=Instance.new("TextButton"); b.Text=text; b.Size=dim; b.Position=pos; b.BackgroundColor3=color or Color3.fromRGB(75,105,79); b.TextColor3=Color3.fromRGB(255,248,231); b.Font=Enum.Font.GothamBold; b.TextSize=15; b.TextWrapped=true; b.Parent=parent; corner(b,8); return b
end
local frame=Instance.new("Frame"); frame.Name="ShopPanel"; frame.Size=UDim2.new(0.92,0,0.86,0); frame.Position=UDim2.new(0.04,0,0.07,0); frame.BackgroundColor3=Color3.fromRGB(32,43,38); frame.BackgroundTransparency=0.04; frame.Parent=gui; corner(frame,16)
local constraint=Instance.new("UISizeConstraint"); constraint.MaxSize=Vector2.new(760,650); constraint.Parent=frame
local title=label(frame,"✦  MOONLIT POTION SHOP",20,UDim2.new(.04,0,.025,0),UDim2.new(.7,0,.07,0)); title.TextXAlignment=Enum.TextXAlignment.Left; title.Font=Enum.Font.GothamBold
local score=label(frame,"",14,UDim2.new(.62,0,.03,0),UDim2.new(.34,0,.06,0)); score.TextXAlignment=Enum.TextXAlignment.Right
local customer=label(frame,"",22,UDim2.new(.05,0,.11,0),UDim2.new(.9,0,.08,0)); customer.Font=Enum.Font.GothamBold
local order=label(frame,"",16,UDim2.new(.06,0,.2,0),UDim2.new(.88,0,.08,0))
local hint=label(frame,"",14,UDim2.new(.06,0,.29,0),UDim2.new(.88,0,.08,0),Color3.fromRGB(211,195,152))
local shelf=label(frame,"INGREDIENT SHELF",13,UDim2.new(.05,0,.38,0),UDim2.new(.9,0,.05,0),Color3.fromRGB(177,199,172)); shelf.Font=Enum.Font.GothamBold
local ingredients={{"Moonflower","🌼"},{"Berry","🫐"},{"Mint","🌿"},{"Mushroom","🍄"},{"Crystal","💎"}}
for i,item in ipairs(ingredients) do
 local b=button(frame,item[2].."\n"..item[1],UDim2.new(.04+(i-1)*.185,0,.44,0),UDim2.new(.17,0,.12,0))
 b.Activated:Connect(function() remote:FireServer("add",item[1]) end)
end
local selected=label(frame,"",16,UDim2.new(.05,0,.59,0),UDim2.new(.9,0,.07,0)); selected.Font=Enum.Font.GothamBold
local message=label(frame,"",14,UDim2.new(.07,0,.67,0),UDim2.new(.86,0,.1,0),Color3.fromRGB(236,218,170))
local clear=button(frame,"Clear",UDim2.new(.07,0,.8,0),UDim2.new(.25,0,.105,0),Color3.fromRGB(75,83,75))
local brew=button(frame,"Brew potion",UDim2.new(.375,0,.8,0),UDim2.new(.25,0,.105,0),Color3.fromRGB(151,118,72))
local serve=button(frame,"Serve customer",UDim2.new(.68,0,.8,0),UDim2.new(.25,0,.105,0),Color3.fromRGB(91,130,88))
clear.Activated:Connect(function() remote:FireServer("clear") end)
brew.Activated:Connect(function() remote:FireServer("brew") end)
serve.Activated:Connect(function() remote:FireServer("serve") end)
remote.OnClientEvent:Connect(function(kind,s)
 if kind~="state" then return end
 score.Text="🪙 "..s.coins.."   •   Served "..s.served
 customer.Text="☻  "..s.customer.." is at the counter!"
 order.Text='“Could I have a '..s.order..', please?”'
 hint.Text="Recipe: "..table.concat(s.ingredients,"  +  ")
 selected.Text="Cauldron:  "..(#s.selected>0 and table.concat(s.selected,"  +  ") or "empty")
 message.Text=s.message
 serve.BackgroundColor3=s.canServe and Color3.fromRGB(91,150,88) or Color3.fromRGB(67,78,65)
end)
remote:FireServer("ready")
