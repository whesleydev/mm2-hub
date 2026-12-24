-- ================================ PAD DE VOO
local padGui=Instance.new("ScreenGui")
padGui.Name="NightPad"; padGui.IgnoreGuiInset=true; padGui.ResetOnSpawn=false
padGui.DisplayOrder=90
pcall(function() padGui.Parent=gethui and gethui() or LP:WaitForChild("PlayerGui") end)
if not padGui.Parent then padGui.Parent=LP:WaitForChild("PlayerGui") end

local pad=Instance.new("Frame")
pad.Size=UDim2.fromOffset(64,150)
pad.Position=UDim2.new(1,-80,0.5,-75)
pad.BackgroundTransparency=1
pad.Visible=false
pad.Parent=padGui

local function padRound(b,r)
local c=Instance.new("UICorner")
c.CornerRadius=UDim.new(0,r or 12)
c.Parent=b
end

local padUp=Instance.new("TextButton")
padUp.Size=UDim2.fromOffset(64,64)
padUp.Position=UDim2.fromOffset(0,0)
padUp.BackgroundColor3=Color3.fromRGB(50,90,150)
padUp.BackgroundTransparency=0.25
padUp.BorderSizePixel=0
padUp.Text="▲ SUBIR"
padUp.TextColor3=Color3.fromRGB(255,255,255)
padUp.Font=Enum.Font.GothamBold
padUp.TextSize=13
padUp.AutoButtonColor=false
padUp.Parent=pad
padRound(padUp,12)

local padDown=Instance.new("TextButton")
padDown.Size=UDim2.fromOffset(64,64)
padDown.Position=UDim2.fromOffset(0,86)
padDown.BackgroundColor3=Color3.fromRGB(150,60,60)
padDown.BackgroundTransparency=0.25
padDown.BorderSizePixel=0
padDown.Text="▼ DESCER"
padDown.TextColor3=Color3.fromRGB(255,255,255)
padDown.Font=Enum.Font.GothamBold
padDown.TextSize=13
padDown.AutoButtonColor=false
padDown.Parent=pad
padRound(padDown,12)

padUp.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
flyUp=true
padUp.BackgroundTransparency=0.05
end
end)
padUp.InputEnded:Connect(function()
flyUp=false
padUp.BackgroundTransparency=0.25
end)
padDown.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
flyDown=true
padDown.BackgroundTransparency=0.05
end
end)
padDown.InputEnded:Connect(function()
flyDown=false
padDown.BackgroundTransparency=0.25
end)

task.spawn(function()
while running do
pcall(function() pad.Visible=cfg.fly end)
task.wait(0.15)
end
end)

