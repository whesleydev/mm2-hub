-- ================================ PLAYERS (modal + descobrir funcoes)
local function discoverFunctions()
local rs=svcOf("ReplicatedStorage")
if not rs then log("sem ReplicatedStorage") return end
local list={}
for _,d in ipairs(rs:GetDescendants()) do
if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
list[#list+1]=d:GetFullName()
end
end
log("=== FUNCOES/REMOTES ("..#list..") ===")
log("para silent aim: copie o nome do remote de dano (knife/gun) e me envie")
for i=1,math.min(#list,150) do log("  "..list[i]) end
for _,pl in ipairs(Players:GetPlayers()) do
local tl=toolsOf(pl)
log(pl.Name.." ["..getRole(pl).."] -> "..((#tl>0) and table.concat(tl,",") or "sem tool"))
end
return list
end

local function openPlayerList()
pcall(function()
local old=LP:WaitForChild("PlayerGui"):FindFirstChild("NightPlayers")
if old then old:Destroy() end
end)
local sg=Instance.new("ScreenGui")
sg.Name="NightPlayers"; sg.IgnoreGuiInset=true; sg.ResetOnSpawn=false; sg.DisplayOrder=120
pcall(function() sg.Parent=gethui and gethui() or LP:WaitForChild("PlayerGui") end)
if not sg.Parent then sg.Parent=LP:WaitForChild("PlayerGui") end

local f=Instance.new("Frame")
f.Size=UDim2.fromOffset(300,360)
f.Position=UDim2.new(0.5,-150,0.5,-180)
f.BackgroundColor3=Color3.fromRGB(16,18,23)
f.BorderSizePixel=0
f.Parent=sg
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,14); c.Parent=f
local st=Instance.new("UIStroke")
st.Color=Color3.fromRGB(110,140,190); st.Thickness=1; st.Transparency=0.4; st.Parent=f

local hd=Instance.new("TextLabel")
hd.Size=UDim2.new(1,0,0,34)
hd.BackgroundColor3=Color3.fromRGB(24,28,36)
hd.BorderSizePixel=0
hd.Text="  PLAYERS ("..#Players:GetPlayers()..")"
hd.Font=Enum.Font.GothamBold
hd.TextSize=13
hd.TextColor3=Color3.fromRGB(230,236,248)
hd.TextXAlignment=Enum.TextXAlignment.Left
hd.Parent=f
local hc=Instance.new("UICorner"); hc.CornerRadius=UDim.new(0,14); hc.Parent=hd

local close=Instance.new("TextButton")
close.Size=UDim2.fromOffset(26,24)
close.Position=UDim2.new(1,-32,0,5)
close.BackgroundColor3=Color3.fromRGB(60,40,44)
close.BorderSizePixel=0
close.Text="x"
close.Font=Enum.Font.GothamBold
close.TextSize=13
close.TextColor3=Color3.new(1,1,1)
close.Parent=hd
local cc=Instance.new("UICorner"); cc.CornerRadius=UDim.new(0,7); cc.Parent=close
close.Activated:Connect(function() sg:Destroy() end)

local sf=Instance.new("ScrollingFrame")
sf.Size=UDim2.new(1,-16,1,-96)
sf.Position=UDim2.fromOffset(8,40)
sf.BackgroundTransparency=1
sf.BorderSizePixel=0
sf.ScrollBarThickness=3
sf.CanvasSize=UDim2.new()
sf.AutomaticCanvasSize=Enum.AutomaticSize.Y
sf.Parent=f
local lay=Instance.new("UIListLayout")
lay.Padding=UDim.new(0,5)
lay.Parent=sf

local function row(pl)
local r=Instance.new("Frame")
r.Size=UDim2.new(1,-8,0,40)
r.BackgroundColor3=Color3.fromRGB(23,26,33)
r.BorderSizePixel=0
r.Parent=sf
local rc=Instance.new("UICorner"); rc.CornerRadius=UDim.new(0,8); rc.Parent=r

local l=Instance.new("TextLabel")
l.Size=UDim2.new(1,-196,1,0)
l.Position=UDim2.fromOffset(8,0)
l.BackgroundTransparency=1
l.Text=pl.Name.."  ["..getRole(pl).."]"
l.Font=Enum.Font.Code
l.TextSize=10
l.TextXAlignment=Enum.TextXAlignment.Left
l.TextColor3=roleColor(getRole(pl))
l.Parent=r

local sk=Instance.new("TextButton")
sk.Size=UDim2.fromOffset(44,26)
sk.Position=UDim2.new(1,-190,0.5,-13)
sk.BackgroundColor3=Color3.fromRGB(110,80,50)
sk.BorderSizePixel=0
sk.Text="skin"
sk.Font=Enum.Font.GothamBold
sk.TextSize=9
sk.TextColor3=Color3.new(1,1,1)
sk.Parent=r
local skc=Instance.new("UICorner"); skc.CornerRadius=UDim.new(0,6); skc.Parent=sk
sk.Activated:Connect(function()
copySkin(pl)
end)

local fw=Instance.new("TextButton")
fw.Size=UDim2.fromOffset(44,26)
fw.Position=UDim2.new(1,-144,0.5,-13)
fw.BackgroundColor3=Color3.fromRGB(70,60,110)
fw.BorderSizePixel=0
fw.Text="seguir"
fw.Font=Enum.Font.GothamBold
fw.TextSize=9
fw.TextColor3=Color3.new(1,1,1)
fw.Parent=r
local fwc=Instance.new("UICorner"); fwc.CornerRadius=UDim.new(0,6); fwc.Parent=fw
fw.Activated:Connect(function()
if cfg.follow and cfg.follow_target==pl then
cfg.follow=false
cfg.follow_target=nil
fw.Text="seguir"
log("perseguir: parado")
else
cfg.follow_target=pl
cfg.follow=true
fw.Text="parar"
log("perseguir: "..pl.Name)
end
end)
if cfg.follow and cfg.follow_target==pl then fw.Text="parar" end

local tp=Instance.new("TextButton")
tp.Size=UDim2.fromOffset(38,26)
tp.Position=UDim2.new(1,-98,0.5,-13)
tp.BackgroundColor3=Color3.fromRGB(40,70,110)
tp.BorderSizePixel=0
tp.Text="TP"
tp.Font=Enum.Font.GothamBold
tp.TextSize=10
tp.TextColor3=Color3.new(1,1,1)
tp.Parent=r
local tc=Instance.new("UICorner"); tc.CornerRadius=UDim.new(0,6); tc.Parent=tp
tp.Activated:Connect(function()
local ch=myChar()
local tgt=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
if ch and tgt then
ch:PivotTo(CFrame.new(tgt.Position+Vector3.new(0,4,0)))
log("tp -> "..pl.Name)
end
end)

local vb=Instance.new("TextButton")
vb.Size=UDim2.fromOffset(36,26)
vb.Position=UDim2.new(1,-56,0.5,-13)
vb.BackgroundColor3=Color3.fromRGB(40,44,56)
vb.BorderSizePixel=0
vb.Text="ver"
vb.Font=Enum.Font.GothamBold
vb.TextSize=10
vb.TextColor3=Color3.fromRGB(220,226,240)
vb.Parent=r
local vc=Instance.new("UICorner"); vc.CornerRadius=UDim.new(0,6); vc.Parent=vb
vb.Activated:Connect(function()
local tl=toolsOf(pl)
log(pl.Name.." ["..getRole(pl).."] -> "..((#tl>0) and table.concat(tl,",") or "sem tool"))
end)
end

for _,pl in ipairs(Players:GetPlayers()) do
row(pl)
end

local disc=Instance.new("TextButton")
disc.Size=UDim2.new(1,-16,0,30)
disc.Position=UDim2.new(0,8,1,-40)
disc.BackgroundColor3=Color3.fromRGB(46,74,52)
disc.BorderSizePixel=0
disc.Text=T("Descobrir funcoes").." (ativa na partida)"
disc.Font=Enum.Font.GothamBold
disc.TextSize=11
disc.TextColor3=Color3.new(1,1,1)
disc.Parent=f
local dc=Instance.new("UICorner"); dc.CornerRadius=UDim.new(0,8); dc.Parent=disc
disc.Activated:Connect(function()
log("descobrindo funcoes...")
discoverFunctions()
if Fluent then pcall(function() Fluent:Notify({Title="NIGHT",Content="funcoes logadas na aba Logs",Duration=5}) end) end
end)
end

