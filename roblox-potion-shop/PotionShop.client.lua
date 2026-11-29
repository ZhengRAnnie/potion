-- Place in StarterPlayer > StarterPlayerScripts as a LocalScript.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenServ ice")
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
local frame=Instance.new("Frame"); frame.Name="ShopPanel"; frame.Size=UDim2.new(0.92,0,0.86,0); frame.AnchorPoint=Vector2.new(0.5,0.5); frame.Position=UDim2.new(0.5,0,0.5,0); frame.BackgroundColor3=Color3.fromRGB(32,43,38); frame.BackgroundTransparency=0.04; frame.Parent=gui; corner(frame,16)
local toggle=Instance.new("TextButton"); toggle.Name="ToggleShop"; toggle.Size=UDim2.new(0,135,0,40); toggle.Position=UDim2.new(1,-150,0,15); toggle.Text="Hide shop"; toggle.BackgroundColor3=Color3.fromRGB(75,105,79); toggle.TextColor3=Color3.new(1,1,1); toggle.Font=Enum.Font.GothamBold; toggle.TextSize=14; toggle.Parent=gui; corner(toggle,8)
toggle.Activated:Connect(function() frame.Visible=not frame.Visible; toggle.Text=frame.Visible and "Hide shop" or "Open shop" end)
local constraint=Instance.new("UISizeConstraint"); constraint.MaxSize=Vector2.new(760,650); constraint.Parent=frame
local title=label(frame,"✦  MOONLIT POTION SHOP",20,UDim2.new(.04,0,.025,0),UDim2.new(.53,0,.07,0)); title.TextScaled=true; title.TextXAlignment=Enum.TextXAlignment.Left; title.Font=Enum.Font.GothamBold
local score=label(frame,"",14,UDim2.new(.60,0,.03,0),UDim2.new(.36,0,.06,0)); score.TextScaled=true; score.TextXAlignment=Enum.TextXAlignment.Right
local customer=label(frame,"",22,UDim2.new(.05,0,.11,0),UDim2.new(.9,0,.08,0)); customer.Font=Enum.Font.GothamBold; customer.TextScaled=true
local order=label(frame,"",16,UDim2.new(.06,0,.2,0),UDim2.new(.88,0,.08,0))
local hint=label(frame,"",14,UDim2.new(.06,0,.29,0),UDim2.new(.88,0,.08,0),Color3.fromRGB(211,195,152))
local shelf=label(frame,"YOUR INVENTORY • CLICK INGREDIENTS OUTSIDE",13,UDim2.new(.05,0,.38,0),UDim2.new(.9,0,.05,0),Color3.fromRGB(177,199,172)); shelf.Font=Enum.Font.GothamBold; shelf.TextScaled=true
local ingredients={{"Moonflower","🌼"},{"Berry","🫐"},{"Mint","🌿"},{"Mushroom","🍄"},{"Crystal","💎"}}
local ingredientButtons={}
for i,item in ipairs(ingredients) do
 local b=button(frame,item[2].."\n"..item[1],UDim2.new(.04+(i-1)*.185,0,.44,0),UDim2.new(.17,0,.12,0))
 b.TextScaled=true
 local textLimit=Instance.new("UITextSizeConstraint"); textLimit.MaxTextSize=15; textLimit.Parent=b
 ingredientButtons[item[1]]=b
 b.Activated:Connect(function() remote:FireServer("add",item[1]) end)
end
local selected=label(frame,"",16,UDim2.new(.05,0,.59,0),UDim2.new(.9,0,.07,0)); selected.Font=Enum.Font.GothamBold
local message=label(frame,"",14,UDim2.new(.07,0,.67,0),UDim2.new(.86,0,.1,0),Color3.fromRGB(236,218,170))
local upgrade=button(frame,"Upgrade lounge",UDim2.new(.25,0,.925,0),UDim2.new(.5,0,.055,0),Color3.fromRGB(90,78,107)); upgrade.TextSize=13
upgrade.Activated:Connect(function() remote:FireServer("upgrade") end)
local clear=button(frame,"Clear",UDim2.new(.07,0,.8,0),UDim2.new(.25,0,.105,0),Color3.fromRGB(75,83,75))
local brew=button(frame,"Hold E at table",UDim2.new(.375,0,.8,0),UDim2.new(.25,0,.105,0),Color3.fromRGB(151,118,72))
local serve=button(frame,"Serve customer",UDim2.new(.68,0,.8,0),UDim2.new(.25,0,.105,0),Color3.fromRGB(91,130,88))
clear.Activated:Connect(function() remote:FireServer("clear") end)
brew.Activated:Connect(function() message.Text="Select two ingredients, hide the panel, then hold E at the cauldron." end)
serve.Activated:Connect(function() remote:FireServer("serve") end)
-- A client-local customer lets each player see their own order without crowding
-- other players' counters. The server remains responsible for orders and coins.
local timer=label(gui,"",16,UDim2.new(0,15,0,15),UDim2.fromOffset(180,40),Color3.fromRGB(255,225,165)); timer.BackgroundColor3=Color3.fromRGB(32,43,38); timer.BackgroundTransparency=.1; corner(timer,8)
local panelTimer=label(frame,"",14,UDim2.new(.05,0,.185,0),UDim2.new(.9,0,.035,0),Color3.fromRGB(255,225,165))
order.Position=UDim2.new(.06,0,.225,0); order.Size=UDim2.new(.88,0,.06,0)
local function updateTimerVisibility() timer.Visible=not frame.Visible end
frame:GetPropertyChangedSignal("Visible"):Connect(updateTimerVisibility); updateTimerVisibility()
local timerEnd=0
task.spawn(function()
 while gui.Parent do
  local remaining=math.max(0,math.ceil(timerEnd-os.clock()))
  timer.Text="Customer waits: "..remaining.."s"
  panelTimer.Text=timer.Text
  timer.TextColor3=remaining<=15 and Color3.fromRGB(255,135,120) or Color3.fromRGB(255,225,165)
  panelTimer.TextColor3=timer.TextColor3
  task.wait(.2)
 end
end)
local guide=label(gui,"🌼 West: Moonflower   •   🫐 East: Berry   •   🌿 North: Mint\n🍄 South: Mushroom   •   💎 Southeast: Crystal",13,UDim2.new(.5,-240,1,-72),UDim2.fromOffset(480,55),Color3.fromRGB(255,245,215)); guide.BackgroundColor3=Color3.fromRGB(32,43,38); guide.BackgroundTransparency=.15; guide.TextWrapped=true; corner(guide,8)
local guideSize=Instance.new("UISizeConstraint"); guideSize.MaxSize=Vector2.new(480,55); guideSize.Parent=guide
guide.Size=UDim2.new(.9,0,0,55); guide.AnchorPoint=Vector2.new(.5,1); guide.Position=UDim2.new(.5,0,1,-12)
local function updateGuideVisibility() guide.Visible=not frame.Visible end
frame:GetPropertyChangedSignal("Visible"):Connect(updateGuideVisibility); updateGuideVisibility()
-- The recipe book is available both in the shop and while exploring. Its
-- contents come from the same server-side recipes used to validate brewing.
local bookButton=button(gui,"Recipe book",UDim2.new(1,-150,0,62),UDim2.fromOffset(135,40),Color3.fromRGB(104,83,115))
local book=Instance.new("Frame"); book.Name="RecipeBook"; book.AnchorPoint=Vector2.new(.5,.5); book.Position=UDim2.fromScale(.5,.5); book.Size=UDim2.fromScale(.9,.75); book.BackgroundColor3=Color3.fromRGB(41,48,42); book.Visible=false; book.ZIndex=5; book.Parent=gui; corner(book,14)
local bookLimit=Instance.new("UISizeConstraint"); bookLimit.MaxSize=Vector2.new(520,520); bookLimit.Parent=book
local bookTitle=label(book,"✦  Potion recipe book",23,UDim2.new(.06,0,.03,0),UDim2.new(.7,0,.1,0)); bookTitle.Font=Enum.Font.GothamBold; bookTitle.TextXAlignment=Enum.TextXAlignment.Left; bookTitle.TextScaled=true; bookTitle.ZIndex=6
local closeBook=button(book,"Close",UDim2.new(.78,0,.03,0),UDim2.new(.17,0,.1,0),Color3.fromRGB(95,102,86)); closeBook.ZIndex=6; closeBook.TextScaled=true
local bookList=Instance.new("ScrollingFrame"); bookList.Position=UDim2.new(.06,0,.17,0); bookList.Size=UDim2.new(.88,0,.77,0); bookList.BackgroundTransparency=1; bookList.BorderSizePixel=0; bookList.ScrollBarThickness=6; bookList.AutomaticCanvasSize=Enum.AutomaticSize.Y; bookList.CanvasSize=UDim2.new(); bookList.ZIndex=6; bookList.Parent=book
local bookLayout=Instance.new("UIListLayout"); bookLayout.Padding=UDim.new(0,8); bookLayout.SortOrder=Enum.SortOrder.LayoutOrder; bookLayout.Parent=bookList
local function setBookVisible(visible)
 book.Visible=visible
 if visible then frame.Visible=false; toggle.Text="Open shop" end
end
bookButton.Activated:Connect(function() setBookVisible(not book.Visible) end)
closeBook.Activated:Connect(function() setBookVisible(false) end)
toggle.Activated:Connect(function() if frame.Visible then book.Visible=false end end)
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
local cauldron=waitForRequired(world,"Cauldron","the cauldron")
local contentsBillboard=Instance.new("BillboardGui"); contentsBillboard.Name="MyCauldronContents"; contentsBillboard.Adornee=cauldron; contentsBillboard.Size=UDim2.fromOffset(230,70); contentsBillboard.StudsOffset=Vector3.new(0,4,0); contentsBillboard.AlwaysOnTop=true; contentsBillboard.MaxDistance=35; contentsBillboard.Parent=gui
local contentsText=Instance.new("TextLabel"); contentsText.Size=UDim2.fromScale(1,1); contentsText.BackgroundColor3=Color3.fromRGB(32,43,38); contentsText.BackgroundTransparency=.1; contentsText.TextColor3=Color3.fromRGB(255,244,219); contentsText.Font=Enum.Font.GothamBold; contentsText.TextSize=14; contentsText.TextWrapped=true; contentsText.Text="Cauldron: empty\nEquip an ingredient and hold E"; contentsText.Parent=contentsBillboard; corner(contentsText,8)
local npc, lastCustomerId
local npcFolder=Instance.new("Folder"); npcFolder.Name="MyPotionCustomers"; npcFolder.Parent=workspace
local function makePart(model,name,size,offset,color)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color; p.Material=Enum.Material.SmoothPlastic
 p.Anchored=true; p.CanCollide=false; p.CFrame=offset; p.Parent=model; return p
end
local function makeCustomer(name,order)
 local model=Instance.new("Model"); model.Name=name
 local skin=Color3.fromRGB(235,190,155)
 local colors={Color3.fromRGB(125,87,145),Color3.fromRGB(87,137,112),Color3.fromRGB(160,100,82),Color3.fromRGB(88,116,161)}
 local shirt=colors[math.random(1,#colors)]
 local torso=makePart(model,"Torso",Vector3.new(2,2,1),CFrame.new(0,3,0),shirt); model.PrimaryPart=torso
 local head=makePart(model,"Head",Vector3.new(1.8,1.2,1),CFrame.new(0,4.65,0),skin)
 local round=Instance.new("SpecialMesh"); round.MeshType=Enum.MeshType.Head; round.Parent=head
 local face=Instance.new("Decal"); face.Face=Enum.NormalId.Front; face.Texture="rbxasset://textures/face.png"; face.Parent=head
 makePart(model,"LeftArm",Vector3.new(.7,2,.8),CFrame.new(-1.4,3,0),skin)
 makePart(model,"RightArm",Vector3.new(.7,2,.8),CFrame.new(1.4,3,0),skin)
 makePart(model,"LeftLeg",Vector3.new(.8,2,.9),CFrame.new(-.5,1,0),Color3.fromRGB(62,56,66))
 makePart(model,"RightLeg",Vector3.new(.8,2,.9),CFrame.new(.5,1,0),Color3.fromRGB(62,56,66))
 local sign=Instance.new("BillboardGui"); sign.Size=UDim2.fromOffset(230,64); sign.StudsOffset=Vector3.new(0,2,0); sign.AlwaysOnTop=true; sign.Adornee=head; sign.Parent=head
 local text=Instance.new("TextLabel"); text.Size=UDim2.fromScale(1,1); text.BackgroundColor3=Color3.fromRGB(33,45,38); text.BackgroundTransparency=.15; text.TextColor3=Color3.fromRGB(255,244,219); text.Text=name.."\nWould like: "..order; text.TextWrapped=true; text.Font=Enum.Font.GothamBold; text.TextSize=14; text.Parent=sign; corner(text,8)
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
 local old=npc
 if old then
  local start=old:GetPivot(); moveCustomer(old,start,CFrame.new(start.Position+Vector3.new(0,0,15)),2,function() old:Destroy() end)
 end
 local current=makeCustomer(state.customer,state.order); npc=current
 -- Pivot is the torso at height 3. Customers enter from the open front.
 moveCustomer(current,CFrame.new(0,3,22),CFrame.new(0,3,7),2.5)
end
remote.OnClientEvent:Connect(function(kind,s)
 if kind~="state" then return end
 if s.customerId~=lastCustomerId then lastCustomerId=s.customerId; showCustomer(s) end
 contentsText.Text=s.canServe and "Cauldron: potion ready!" or ("Cauldron: "..(#s.selected>0 and table.concat(s.selected," + ") or "empty").."\n"..(#s.selected==2 and "Unequip and hold E to brew" or "Equip an ingredient and hold E"))
 updateBook(s.recipes)
 timerEnd=os.clock()+s.timeLeft
 for _,item in ipairs(ingredients) do ingredientButtons[item[1]].Text=item[2].."\n"..item[1].." ×"..(s.inventory[item[1]] or 0) end
 upgrade.Text=s.upgrade>=3 and "Lounge fully upgraded" or ("Upgrade lounge: "..s.upgradeCost.." coins (+20s)")
 score.Text="🪙 "..s.coins.."   •   Served "..s.served
 customer.Text="☻  "..s.customer.." is at the counter!"
 order.Text='“Could I have a '..s.order..', please?”'
 hint.Text="Recipe: "..table.concat(s.ingredients,"  +  ").."  •  Brew at the cauldron"
 selected.Text="Cauldron:  "..(#s.selected>0 and table.concat(s.selected,"  +  ") or "empty")
 message.Text=s.message
 serve.BackgroundColor3=s.canServe and Color3.fromRGB(91,150,88) or Color3.fromRGB(67,78,65)
end)
remote:FireServer("ready")



