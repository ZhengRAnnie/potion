-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Standalone start screen: it does not modify the shop interface or game rules.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "PotionStartScreen"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(21, 37, 32)
backdrop.BorderSizePixel = 0
backdrop.Parent = gui
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(43, 69, 53)), ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 27, 28))})
gradient.Rotation = 90
gradient.Parent = backdrop

local function label(text, size, position, dimensions, color)
 local l = Instance.new("TextLabel")
 l.BackgroundTransparency = 1; l.Text = text; l.TextSize = size; l.TextWrapped = true
 l.TextColor3 = color; l.Font = Enum.Font.Gotham; l.Position = position; l.Size = dimensions
 l.Parent = backdrop; return l
end
local gold = Color3.fromRGB(225, 202, 148)
local cream = Color3.fromRGB(249, 241, 220)
local stars = label("✧    ·    ✦       ☾       ✦    ·    ✧", 25, UDim2.fromScale(.05,.12), UDim2.fromScale(.9,.08), gold)
local eyebrow = label("A LITTLE MAGIC AWAITS", 14, UDim2.fromScale(.1,.25), UDim2.fromScale(.8,.05), gold)
eyebrow.Font = Enum.Font.GothamBold
local title = label("Moonlit\nPotion Shop", 48, UDim2.fromScale(.1,.31), UDim2.fromScale(.8,.24), cream)
title.Font = Enum.Font.GothamBold; title.TextScaled = true
local titleLimit = Instance.new("UITextSizeConstraint"); titleLimit.MaxTextSize = 60; titleLimit.MinTextSize = 20; titleLimit.Parent = title
local subtitle = label("Gather ingredients. Brew a little magic.\nWelcome your next customer.", 18, UDim2.fromScale(.1,.57), UDim2.fromScale(.8,.1), Color3.fromRGB(201, 216, 195))
local play = Instance.new("TextButton")
play.Name = "PlayButton"; play.AnchorPoint = Vector2.new(.5,0); play.Position = UDim2.fromScale(.5,.73)
play.Size = UDim2.new(.6,0,0,54); play.BackgroundColor3 = gold; play.TextColor3 = Color3.fromRGB(35, 48, 37)
play.Text = "OPEN THE SHOP"; play.Font = Enum.Font.GothamBold; play.TextSize = 17; play.Parent = backdrop
local limit = Instance.new("UISizeConstraint"); limit.MaxSize = Vector2.new(280,54); limit.Parent = play
local round = Instance.new("UICorner"); round.CornerRadius = UDim.new(0,8); round.Parent = play
local footer = label("✦  Your cozy little shop in the woods  ✦", 13, UDim2.fromScale(.1,.91), UDim2.fromScale(.8,.05), Color3.fromRGB(155, 176, 154))

local started = false
play.Activated:Connect(function()
 if started then return end
 started = true; play.Active = false
 local fade = TweenService:Create(backdrop, TweenInfo.new(.3), {BackgroundTransparency = 1})
 for _, object in ipairs(backdrop:GetDescendants()) do
  if object:IsA("TextLabel") or object:IsA("TextButton") then
   TweenService:Create(object, TweenInfo.new(.3), {TextTransparency = 1, BackgroundTransparency = 1}):Play()
  end
 end
 fade:Play(); fade.Completed:Wait(); gui:Destroy()
end)
