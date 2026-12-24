-- ================================ UI
if not FLUENT_OK then
local blur=Instance.new("BlurEffect")
blur.Name="NightBlur"; blur.Size=20; blur.Enabled=false; blur.Parent=Lighting

local function corner(o,r)
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 10); c.Parent=o
return c
end

local gui=Instance.new("ScreenGui")
NIGHT_GUI=gui
gui.Name="Night"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true
gui.DisplayOrder=100; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent=gethui and gethui() or LP:WaitForChild("PlayerGui") end)
if not gui.Parent then gui.Parent=LP:WaitForChild("PlayerGui") end

local main=Instance.new("Frame")
main.Size=UDim2.fromOffset(322,430)
main.Position=UDim2.new(0.5,-161,0.5,-215)
main.BackgroundColor3=THEME.bg
main.BackgroundTransparency=0.05
main.BorderSizePixel=0
main.Active=true
main.ClipsDescendants=true
main.Parent=gui
corner(main,16)
local ms=Instance.new("UIStroke")
ms.Thickness=1.4; ms.Color=THEME.line; ms.Transparency=0.32; ms.Parent=main
local mg=Instance.new("UIGradient")
mg.Color=ColorSequence.new(Color3.fromRGB(28,31,38),Color3.fromRGB(10,11,14))
mg.Rotation=118; mg.Parent=main

local header=Instance.new("Frame")
header.Size=UDim2.new(1,0,0,46)
header.BackgroundColor3=Color3.fromRGB(25,28,35)
header.BackgroundTransparency=0.12
header.BorderSizePixel=0
header.Parent=main
corner(header,16)

local title=Instance.new("TextLabel")
title.BackgroundTransparency=1
title.Size=UDim2.fromOffset(160,26)
title.Position=UDim2.fromOffset(16,10)
title.Font=Enum.Font.GothamBlack
title.TextSize=18
title.TextColor3=THEME.text
title.TextXAlignment=Enum.TextXAlignment.Left
title.Text="NIGHT"
title.Parent=header

local tagline=Instance.new("TextLabel")
tagline.BackgroundTransparency=1
tagline.Size=UDim2.fromOffset(200,12)
tagline.Position=UDim2.fromOffset(17,28)
tagline.Font=Enum.Font.Gotham
tagline.TextSize=9
tagline.TextColor3=THEME.sub
tagline.TextXAlignment=Enum.TextXAlignment.Left
tagline.Text="mm2 - mobile"
tagline.Parent=header

local minBtn=Instance.new("TextButton")
minBtn.Size=UDim2.fromOffset(28,24)
minBtn.Position=UDim2.new(1,-38,0,12)
minBtn.BackgroundColor3=Color3.fromRGB(44,48,58)
minBtn.BorderSizePixel=0
minBtn.Text="-"
minBtn.Font=Enum.Font.GothamBold
minBtn.TextSize=16
minBtn.TextColor3=THEME.text
minBtn.Parent=header
corner(minBtn,7)

local dragging,dragStart,startPos=false,nil,nil
header.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
dragging=true; dragStart=i.Position; startPos=main.Position
end
end)
UIS.InputChanged:Connect(function(i)
if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
local d=i.Position-dragStart
main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
end
end)
UIS.InputEnded:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
dragging=false
end
end)

local sidebar=Instance.new("ScrollingFrame")
sidebar.Size=UDim2.new(0,80,1,-46)
sidebar.Position=UDim2.fromOffset(0,46)
sidebar.BackgroundTransparency=1
sidebar.BorderSizePixel=0
sidebar.ScrollBarThickness=2
sidebar.ScrollBarImageColor3=THEME.line
sidebar.CanvasSize=UDim2.new()
sidebar.AutomaticCanvasSize=Enum.AutomaticSize.None
sidebar.ScrollingDirection=Enum.ScrollingDirection.Y
sidebar.ElasticBehavior=Enum.ElasticBehavior.Never
sidebar.Parent=main
local sl=Instance.new("UIListLayout")
sl.Padding=UDim.new(0,2)
sl.Parent=sidebar
local sp=Instance.new("UIPadding")
sp.PaddingTop=UDim.new(0,8)
sp.PaddingLeft=UDim.new(0,7)
sp.PaddingRight=UDim.new(0,5)
sp.Parent=sidebar

local content=Instance.new("Frame")
content.Size=UDim2.new(1,-90,1,-84)
content.Position=UDim2.fromOffset(86,50)
content.BackgroundTransparency=1
content.Parent=main

local footer=Instance.new("TextLabel")
footer.Size=UDim2.new(1,-94,0,22)
footer.Position=UDim2.new(0,86,1,-26)
footer.BackgroundTransparency=1
footer.Font=Enum.Font.Code
footer.TextSize=9
footer.TextColor3=THEME.sub
footer.TextXAlignment=Enum.TextXAlignment.Left
footer.Text="..."
footer.Parent=main

local pages={}
local current=nil
local scaleRef=nil

local function bindCanvas(sf)
local function apply()
local lay=sf:FindFirstChildOfClass("UIListLayout")
if not lay then return end
local sc=(scaleRef and scaleRef.Scale) or 1
sf.CanvasSize=UDim2.fromOffset(0,math.ceil(lay.AbsoluteContentSize.Y/math.max(sc,0.05))+8)
end
apply()
local lay=sf:FindFirstChildOfClass("UIListLayout")
if lay then
lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(apply)
end
sf:GetPropertyChangedSignal("AbsoluteSize"):Connect(apply)
CANVASBIND[#CANVASBIND+1]=apply
return apply
end
pcall(function() bindCanvas(sidebar) end)

local function newPage(id)
local sf=Instance.new("ScrollingFrame")
sf.Size=UDim2.new(1,0,1,0)
sf.BackgroundTransparency=1
sf.BorderSizePixel=0
sf.ScrollBarThickness=3
sf.ScrollBarImageColor3=THEME.line
sf.CanvasSize=UDim2.new()
sf.AutomaticCanvasSize=Enum.AutomaticSize.None
sf.ScrollingDirection=Enum.ScrollingDirection.Y
sf.ElasticBehavior=Enum.ElasticBehavior.Never
sf.Visible=false
sf.Parent=content
local p=Instance.new("UIPadding")
p.PaddingRight=UDim.new(0,6)
p.Parent=sf
local l=Instance.new("UIListLayout")
l.Padding=UDim.new(0,6)
l.SortOrder=Enum.SortOrder.LayoutOrder
l.Parent=sf
pages[id]=sf
bindCanvas(sf)
return sf
end

local function section(page,txt)
local l=Instance.new("TextLabel")
l.Size=UDim2.new(1,0,0,15)
l.BackgroundTransparency=1
l.Font=Enum.Font.GothamBold
l.TextSize=9
l.TextColor3=THEME.accent
l.TextXAlignment=Enum.TextXAlignment.Left
regText(l,txt,true,"  ")
l.Parent=page
return l
end

local function card(page,h)
local f=Instance.new("Frame")
f.Size=UDim2.new(1,0,0,h or 36)
f.BackgroundColor3=THEME.panel
f.BackgroundTransparency=0.1
f.BorderSizePixel=0
f.Parent=page
corner(f,9)
local s=Instance.new("UIStroke")
s.Color=THEME.line; s.Thickness=1; s.Transparency=0.75; s.Parent=f
return f
end

local function toggle(page,label,key,onChange)
local row=card(page,36)
local tb=Instance.new("TextButton")
tb.Size=UDim2.new(1,0,1,0)
tb.BackgroundTransparency=1
tb.Text=""
tb.Parent=row
local l=Instance.new("TextLabel")
l.BackgroundTransparency=1
l.Size=UDim2.new(1,-58,1,0)
l.Position=UDim2.fromOffset(12,0)
l.Font=Enum.Font.Gotham
l.TextSize=12
l.TextColor3=THEME.text
l.TextXAlignment=Enum.TextXAlignment.Left
regText(l,label)
l.Parent=row
local p=Instance.new("TextLabel")
p.Size=UDim2.fromOffset(40,18)
p.Position=UDim2.new(1,-48,0.5,-9)
p.BackgroundColor3=cfg[key] and Color3.fromRGB(64,120,86) or Color3.fromRGB(43,47,57)
p.Font=Enum.Font.GothamBold
p.TextSize=9
p.Text=cfg[key] and "ON" or "OFF"
p.TextColor3=cfg[key] and Color3.new(1,1,1) or THEME.sub
p.BorderSizePixel=0
p.Parent=row
corner(p,9)
tb.Activated:Connect(function()
cfg[key]=not cfg[key]
p.Text=cfg[key] and "ON" or "OFF"
p.BackgroundColor3=cfg[key] and Color3.fromRGB(64,120,86) or Color3.fromRGB(43,47,57)
p.TextColor3=cfg[key] and Color3.new(1,1,1) or THEME.sub
log(label..": "..tostring(cfg[key]))
if onChange then onChange(cfg[key]) end
end)
return row
end

local function slider(page,label,key,minv,maxv,stepv)
local row=card(page,46)
local l=Instance.new("TextLabel")
l.BackgroundTransparency=1
l.Size=UDim2.new(1,-90,0,20)
l.Position=UDim2.fromOffset(12,4)
l.Font=Enum.Font.Gotham
l.TextSize=11
l.TextColor3=THEME.text
l.TextXAlignment=Enum.TextXAlignment.Left
regText(l,label)
l.Parent=row
local v=Instance.new("TextLabel")
v.Size=UDim2.fromOffset(44,18)
v.Position=UDim2.new(1,-56,0,5)
v.BackgroundTransparency=1
v.Font=Enum.Font.GothamBold
v.TextSize=11
v.TextColor3=THEME.accent
v.TextXAlignment=Enum.TextXAlignment.Right
v.Text=tostring(math.floor(cfg[key]))
v.Parent=row
local minus=Instance.new("TextButton")
minus.Size=UDim2.fromOffset(28,22)
minus.Position=UDim2.new(1,-92,0,26)
minus.BackgroundColor3=Color3.fromRGB(43,47,57)
minus.BorderSizePixel=0
minus.Text="-"
minus.Font=Enum.Font.GothamBold
minus.TextSize=14
minus.TextColor3=THEME.text
minus.Parent=row
corner(minus,6)
local plus=Instance.new("TextButton")
plus.Size=UDim2.fromOffset(28,22)
plus.Position=UDim2.new(1,-30,0,26)
plus.BackgroundColor3=Color3.fromRGB(43,47,57)
plus.BorderSizePixel=0
plus.Text="+"
plus.Font=Enum.Font.GothamBold
plus.TextSize=14
plus.TextColor3=THEME.text
plus.Parent=row
corner(plus,6)
local function set(nv)
cfg[key]=math.clamp(nv,minv,maxv)
v.Text=tostring(math.floor(cfg[key]))
end
minus.Activated:Connect(function() set(cfg[key]-stepv) end)
plus.Activated:Connect(function() set(cfg[key]+stepv) end)
return row,set
end

local function button(page,label,cb,bg)
local b=Instance.new("TextButton")
b.Size=UDim2.new(1,0,0,34)
b.BackgroundColor3=bg or Color3.fromRGB(39,45,59)
b.BorderSizePixel=0
b.Font=Enum.Font.GothamBold
b.TextSize=12
b.TextColor3=THEME.text
regText(b,label)
b.Parent=page
corner(b,9)
local s=Instance.new("UIStroke")
s.Color=THEME.line; s.Thickness=1; s.Transparency=0.72; s.Parent=b
b.Activated:Connect(function()
local okk,e=pcall(cb)
if not okk then log("erro: "..tostring(e)) end
end)
return b
end

local function input(page,label,key,ph)
local row=card(page,52)
local l=Instance.new("TextLabel")
l.BackgroundTransparency=1
l.Size=UDim2.new(1,0,0,16)
l.Position=UDim2.fromOffset(12,4)
l.Font=Enum.Font.Gotham
l.TextSize=11
l.TextColor3=THEME.text
l.TextXAlignment=Enum.TextXAlignment.Left
regText(l,label)
l.Parent=row
local tb=Instance.new("TextBox")
tb.Size=UDim2.new(1,-24,0,24)
tb.Position=UDim2.fromOffset(12,22)
tb.BackgroundColor3=Color3.fromRGB(20,22,28)
tb.BorderSizePixel=0
tb.Font=Enum.Font.Code
tb.TextSize=11
tb.TextColor3=THEME.text
tb.TextXAlignment=Enum.TextXAlignment.Left
tb.PlaceholderText=ph or ""
tb.PlaceholderColor3=Color3.fromRGB(110,116,130)
tb.Text=cfg[key] or ""
tb.ClearTextOnFocus=false
tb.Parent=row
corner(tb,6)
tb.FocusLost:Connect(function()
cfg[key]=tb.Text
log(label..": "..tb.Text)
end)
return tb
end

local function seg(page,label,key,opts,onChange)
local head=Instance.new("TextLabel")
head.Size=UDim2.new(1,0,0,13)
head.BackgroundTransparency=1
head.Font=Enum.Font.Gotham
head.TextSize=10
head.TextColor3=THEME.sub
head.TextXAlignment=Enum.TextXAlignment.Left
head.Parent=page
local cur=""
for _,o in ipairs(opts) do
if cfg[key]==o[1] then cur=o[2] end
end
if cur=="" then cur=opts[1][2]; cfg[key]=opts[1][1] end
regText(head,label)
head.Text=head.Text.."  atual: "..cur
local row=Instance.new("Frame")
row.Size=UDim2.new(1,0,0,30)
row.BackgroundTransparency=1
row.Parent=page
local bx=2
for _,o in ipairs(opts) do
local b=Instance.new("TextButton")
b.Size=UDim2.fromOffset(62,28)
b.Position=UDim2.fromOffset(bx,0)
b.BackgroundColor3=Color3.fromRGB(39,45,59)
b.BorderSizePixel=0
b.Font=Enum.Font.GothamBold
b.TextSize=9
b.TextColor3=THEME.text
regText(b,o[2])
b.Parent=row
corner(b,7)
b.Activated:Connect(function()
cfg[key]=o[1]
head.Text=T(label).."  atual: "..T(o[2])
if onChange then onChange(o[1]) end
log(label..": "..o[1])
end)
bx=bx+64
end
return head
end

local statL,combL,farmL
local TABS={
{"ESP","Alvos"},
{"MOV","Mov"},
{"ANTI","Anti"},
{"FARM","Farm"},
{"COMBAT","Combat"},
{"ROLE","Role"},
{"PLAYER","Player"},
{"LOGS","Logs"},
{"EXPLOIT","Exploits"},
{"DUMP","Dump"},
{"CONFIG","Config"},
}

local function selectTab(id)
for k,v in pairs(pages) do v.Visible=(k==id) end
current=id
for _,b in ipairs(sidebar:GetChildren()) do
if b:IsA("TextButton") then
b.BackgroundColor3=(b.Name==id) and Color3.fromRGB(47,55,73) or Color3.fromRGB(29,32,39)
b.TextColor3=(b.Name==id) and THEME.text or THEME.sub
end
end
end

for i,t in ipairs(TABS) do
local b=Instance.new("TextButton")
b.Name=t[1]
b.Size=UDim2.new(1,0,0,32)
b.BackgroundColor3=Color3.fromRGB(29,32,39)
b.BorderSizePixel=0
b.Font=Enum.Font.GothamBold
b.TextSize=10
b.TextColor3=THEME.sub
regText(b,t[2])
b.LayoutOrder=i
b.Parent=sidebar
corner(b,8)
b.Activated:Connect(function() selectTab(t[1]) end)
end

-- ========== ESP
do
local function c2hex(c)
return string.format("%02X%02X%02X",math.floor(c.R*255),math.floor(c.G*255),math.floor(c.B*255))
end
local function hex2c(h)
h=tostring(h):gsub("#",""):gsub("%s","")
if #h==3 then h=h:sub(1,1)..h:sub(1,1)..h:sub(2,2)..h:sub(2,2)..h:sub(3,3)..h:sub(3,3) end
if #h~=6 then return nil end
local r=tonumber(h:sub(1,2),16); local g=tonumber(h:sub(3,4),16); local b=tonumber(h:sub(5,6),16)
if not (r and g and b) then return nil end
return Color3.fromRGB(r,g,b)
end
local PRESETS={{255,60,60},{70,140,255},{90,220,130},{255,215,70},{190,120,255},{240,240,245}}
local function colorRow(page,label,key)
local row=card(page,96)
local l=Instance.new("TextLabel")
l.BackgroundTransparency=1
l.Size=UDim2.new(1,0,0,16)
l.Position=UDim2.fromOffset(12,4)
l.Font=Enum.Font.Gotham
l.TextSize=11
l.TextColor3=THEME.text
l.TextXAlignment=Enum.TextXAlignment.Left
regText(l,label)
l.Parent=row
local sw=Instance.new("Frame")
sw.Size=UDim2.fromOffset(26,26)
sw.Position=UDim2.new(1,-38,0,20)
sw.BackgroundColor3=cfg[key]
sw.BorderSizePixel=0
sw.Parent=row
corner(sw,6)
local sws=Instance.new("UIStroke")
sws.Color=THEME.line; sws.Thickness=1; sws.Parent=sw
local tb=Instance.new("TextBox")
tb.Size=UDim2.new(1,-70,0,22)
tb.Position=UDim2.fromOffset(12,22)
tb.BackgroundColor3=Color3.fromRGB(20,22,28)
tb.BorderSizePixel=0
tb.Font=Enum.Font.Code
tb.TextSize=11
tb.TextColor3=THEME.text
tb.TextXAlignment=Enum.TextXAlignment.Left
tb.ClearTextOnFocus=false
tb.Text="# "..c2hex(cfg[key])
tb.Parent=row
corner(tb,6)
local function apply(c)
cfg[key]=c
sw.BackgroundColor3=c
tb.Text="# "..c2hex(c)
end
tb.FocusLost:Connect(function()
local c=hex2c(tb.Text)
if c then apply(c) log(label..": #"..c2hex(c)) else tb.Text="# "..c2hex(cfg[key]) log(label..": hex invalido") end
end)
local px=12
for i,p in ipairs(PRESETS) do
local b=Instance.new("TextButton")
b.Size=UDim2.fromOffset(28,20)
b.Position=UDim2.fromOffset(px,68)
b.BackgroundColor3=Color3.fromRGB(p[1],p[2],p[3])
b.BorderSizePixel=0
b.Text=""
b.Parent=row
corner(b,5)
b.Activated:Connect(function() apply(Color3.fromRGB(p[1],p[2],p[3])) end)
px=px+31
end
end

local pgE=newPage("ESP")
section(pgE,"GERAL")
toggle(pgE,"Nome","name")
toggle(pgE,"Role","role")
toggle(pgE,"Distancia","dist")
toggle(pgE,"HP Bar","hp")
slider(pgE,"Alcance (m)","maxdist",200,4000,100)
toggle(pgE,"So assassino","only_murderer")
slider(pgE,"Taxa (hz, 0=max)","esp_hz",0,120,15)
slider(pgE,"Tamanho do texto","text_size",8,20,1)

section(pgE,"CAIXA")
seg(pgE,"Modo da caixa","box",{{"none","Off"},{"corpo","Corpo"},{"cantos","Cantos"},{"3d","3D"}})
slider(pgE,"Espessura","thickness",1,5,1)
toggle(pgE,"Preencher caixa","boxfill")
slider(pgE,"Alpha do fundo","boxfill_alpha",0,100,10)

section(pgE,"ESQUELETO")
toggle(pgE,"Esqueleto","skeleton")
slider(pgE,"Espessura osso","skel_thick",1,4,1)

section(pgE,"RASTRO / PONTO")
toggle(pgE,"Snapline","spline")
seg(pgE,"Origem do rastro","spline_origin",{{"baixo","Baixo"},{"centro","Centro"},{"topo","Topo"}})
slider(pgE,"Espessura rastro","spline_thick",1,4,1)
toggle(pgE,"Ponto na cabeca","dot")
slider(pgE,"Tamanho do ponto","dot_size",1,10,1)

section(pgE,"CHAMS")
toggle(pgE,"Chams","chams")
slider(pgE,"Transparencia chams","cham_alpha",0,100,10)
toggle(pgE,"Contorno chams","cham_outline")

section(pgE,"CORES")
toggle(pgE,"Cor por role","byrole")
colorRow(pgE,"Assassino","col_murderer")
colorRow(pgE,"Xerife","col_sheriff")
colorRow(pgE,"Inocente","col_innocent")
colorRow(pgE,"Cor unica","color")

section(pgE,"PERIGO")
toggle(pgE,"Revelar assassino","reveal")

section(pgE,"STATUS")
button(pgE,"Diagnostico ESP",function() espDebug() end)
statL=Instance.new("TextLabel")
statL.Size=UDim2.new(1,0,0,64)
statL.BackgroundColor3=Color3.fromRGB(11,12,15)
statL.BorderSizePixel=0
statL.Font=Enum.Font.Code
statL.TextSize=10
statL.TextWrapped=true
statL.TextColor3=THEME.ok
statL.TextXAlignment=Enum.TextXAlignment.Left
statL.TextYAlignment=Enum.TextYAlignment.Top
statL.Text="..."
statL.Parent=pgE
corner(statL,8)
end

-- ========== MOV
do
local pgM=newPage("MOV")
section(pgM,"VELOCIDADE")
slider(pgM,"WalkSpeed","walkspeed",16,500,4)
slider(pgM,"JumpPower","jumppower",50,500,10)
section(pgM,"PULO")
toggle(pgM,"Pulo infinito","infjump")
toggle(pgM,"Auto bomb jump","bombjump")
toggle(pgM,"Wallhop","wallhop")
section(pgM,"VOO")
toggle(pgM,"Voar","fly",function(on)
if not on then stopFly() end
end)
slider(pgM,"Velocidade do voo","flyspeed",10,300,5)
local flyRow=Instance.new("Frame")
flyRow.Size=UDim2.new(1,0,0,34)
flyRow.BackgroundTransparency=1
flyRow.Parent=pgM
local upB=Instance.new("TextButton")
upB.Size=UDim2.new(0.48,0,1,0)
upB.BackgroundColor3=Color3.fromRGB(39,60,90)
upB.BorderSizePixel=0
upB.Text="SUBIR"
upB.Font=Enum.Font.GothamBold
upB.TextSize=11
upB.TextColor3=THEME.text
upB.Parent=flyRow
corner(upB,8)
local dnB=Instance.new("TextButton")
dnB.Size=UDim2.new(0.48,0,1,0)
dnB.Position=UDim2.new(0.52,0,0,0)
dnB.BackgroundColor3=Color3.fromRGB(39,60,90)
dnB.BorderSizePixel=0
dnB.Text="DESCER"
dnB.Font=Enum.Font.GothamBold
dnB.TextSize=11
dnB.TextColor3=THEME.text
dnB.Parent=flyRow
corner(dnB,8)
upB.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then flyUp=true end
end)
upB.InputEnded:Connect(function() flyUp=false end)
dnB.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then flyDown=true end
end)
dnB.InputEnded:Connect(function() flyDown=false end)
section(pgM,"OUTROS")
toggle(pgM,"Noclip","noclip")
toggle(pgM,"Ghost","ghost")
section(pgM,"TELEPORTE")
local tpList=Instance.new("Frame")
tpList.Size=UDim2.new(1,0,0,10)
tpList.BackgroundTransparency=1
tpList.Parent=pgM
local tpL=Instance.new("UIListLayout")
tpL.Padding=UDim.new(0,4)
tpL.Parent=tpList
task.spawn(function()
while running do
pcall(function()
for _,c in ipairs(tpList:GetChildren()) do
if c:IsA("TextButton") then c:Destroy() end
end
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP then
local b=Instance.new("TextButton")
b.Size=UDim2.new(1,0,0,30)
b.BackgroundColor3=Color3.fromRGB(32,36,45)
b.BorderSizePixel=0
b.Text="TP: "..pl.Name
b.Font=Enum.Font.Gotham
b.TextSize=11
b.TextColor3=THEME.text
b.Parent=tpList
corner(b,7)
b.Activated:Connect(function()
local ch,root=myChar()
local tgt=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
if ch and root and tgt then
ch:PivotTo(CFrame.new(tgt.Position+Vector3.new(0,4,0)))
log("tp -> "..pl.Name)
end
end)
end
end
end)
task.wait(5)
end
end)

end
-- ========== ANTI
do
local pgA=newPage("ANTI")
section(pgA,"PROTECAO")
toggle(pgA,"Anti AFK","antiafk")
toggle(pgA,"Anti Void","antivoid")
toggle(pgA,"Anti Fling","antifling")
section(pgA,"INFO")
local antiL=Instance.new("TextLabel")
antiL.Size=UDim2.new(1,0,0,70)
antiL.BackgroundColor3=Color3.fromRGB(11,12,15)
antiL.BorderSizePixel=0
antiL.Font=Enum.Font.Code
antiL.TextSize=10
antiL.TextWrapped=true
antiL.TextColor3=THEME.sub
antiL.TextXAlignment=Enum.TextXAlignment.Left
antiL.TextYAlignment=Enum.TextYAlignment.Top
antiL.Text="anti afk: input a cada 55s\nanti void: volta pra ultima posicao segura\nanti fling: zera velocidade acima de 600"
antiL.Parent=pgA
corner(antiL,8)

end
-- ========== FARM
do
local pgF=newPage("FARM")
section(pgF,"MOEDA")
toggle(pgF,"Coin ESP","coin_esp")
toggle(pgF,"Auto coletar","autocollect")
toggle(pgF,"Raio de coleta (magnet)","pickup")
slider(pgF,"Raio do magnet","pickup_radius",10,150,5)
slider(pgF,"Raio de coleta","coinradius",20,600,20)
section(pgF,"AUTO FARM")
toggle(pgF,"Auto farm (subsolo)","autofarm")
slider(pgF,"Altura do subsolo","undery",-200,0,5)
section(pgF,"INFO")
farmL=Instance.new("TextLabel")
farmL.Size=UDim2.new(1,0,0,70)
farmL.BackgroundColor3=Color3.fromRGB(11,12,15)
farmL.BorderSizePixel=0
farmL.Font=Enum.Font.Code
farmL.TextSize=10
farmL.TextWrapped=true
farmL.TextColor3=THEME.text
farmL.TextXAlignment=Enum.TextXAlignment.Left
farmL.TextYAlignment=Enum.TextYAlignment.Top
farmL.Text="..."
farmL.Parent=pgF
corner(farmL,8)
button(pgF,"Coletar mais proxima",function()
local ch,root=myChar()
if not ch or not root then return end
local coins=allCoins()
if #coins==0 then log("sem moeda") return end
local best,bd=nil,math.huge
for _,c in ipairs(coins) do
local d=(c.Position-root.Position).Magnitude
if d<bd then best,bd=c,d end
end
if best then collectAt(best); log(string.format("coletando a %d",math.floor(bd))) end
end,Color3.fromRGB(52,70,42))

end
-- ========== COMBAT
do
local pgC=newPage("COMBAT")
section(pgC,"ARMA")
toggle(pgC,"Auto equipar","autoequip")
toggle(pgC,"Auto golpe","autoswing")
section(pgC,"FUGA")
toggle(pgC,"Fugir do assassino","escape")
slider(pgC,"Raio de fuga","escape_radius",10,200,5)
section(pgC,"MIRA")
seg(pgC,"Estilo de mira","aimstyle",{{"Cabeca","Cabeca"},{"Corpo","Corpo"},{"Auto","Auto"},{"Suave","Suave"},{"Insta","Insta"}})
toggle(pgC,"Auto mira","aim")
toggle(pgC,"Auto atirar / golpear","autofire")
slider(pgC,"Alcance da mira","aimdist",30,600,30)
slider(pgC,"Suavidade","aimsmooth",5,100,5)
toggle(pgC,"Silent aim (camera)","silent")
toggle(pgC,"Auto kill so assassino","autokill_onlymurderer")
toggle(pgC,"Notificador de assassino","notifymurderer")
section(pgC,"INFO")
combL=Instance.new("TextLabel")
combL.Size=UDim2.new(1,0,0,90)
combL.BackgroundColor3=Color3.fromRGB(11,12,15)
combL.BorderSizePixel=0
combL.Font=Enum.Font.Code
combL.TextSize=10
combL.TextWrapped=true
combL.TextColor3=THEME.text
combL.TextXAlignment=Enum.TextXAlignment.Left
combL.TextYAlignment=Enum.TextYAlignment.Top
combL.Text="..."
combL.Parent=pgC
corner(combL,8)

end
-- ========== ROLE
do
local pgR=newPage("ROLE")
section(pgR,"AJUDA POR PAPEL")
toggle(pgR,"Auto kill (TP + golpe)","autokill")
toggle(pgR,"Fugir do xerife","fleesheriff")
section(pgR,"AJUSTE")
slider(pgR,"Alcance do auto kill","killdist",5,60,5)
section(pgR,"INFO")
local roleL=Instance.new("TextLabel")
roleL.Size=UDim2.new(1,0,0,58)
roleL.BackgroundColor3=Color3.fromRGB(11,12,15)
roleL.BorderSizePixel=0
roleL.Font=Enum.Font.Code
roleL.TextSize=10
roleL.TextWrapped=true
roleL.TextColor3=THEME.text
roleL.TextXAlignment=Enum.TextXAlignment.Left
roleL.TextYAlignment=Enum.TextYAlignment.Top
roleL.Text="..."
roleL.Parent=pgR
corner(roleL,8)

end
-- ========== PLAYER
do
local pgP=newPage("PLAYER")
section(pgP,"SERVIDOR")
local playerList=Instance.new("Frame")
playerList.Size=UDim2.new(1,0,0,10)
playerList.BackgroundTransparency=1
playerList.Parent=pgP
local plL=Instance.new("UIListLayout")
plL.Padding=UDim.new(0,4)
plL.Parent=playerList
task.spawn(function()
while running do
pcall(function()
for _,c in ipairs(playerList:GetChildren()) do
if c:IsA("TextLabel") then c:Destroy() end
end
for _,pl in ipairs(Players:GetPlayers()) do
local l=Instance.new("TextLabel")
l.Size=UDim2.new(1,0,0,26)
l.BackgroundColor3=Color3.fromRGB(20,22,28)
l.BorderSizePixel=0
l.Font=Enum.Font.Code
l.TextSize=10
l.TextXAlignment=Enum.TextXAlignment.Left
l.TextColor3=roleColor(getRole(pl))
l.Text="  "..roleLine(pl)
l.Parent=playerList
corner(l,6)
end
end)
task.wait(2)
end
end)
section(pgP,"PERSEGUIR")
local followL=Instance.new("TextLabel")
followL.Size=UDim2.new(1,0,0,28)
followL.BackgroundColor3=Color3.fromRGB(11,12,15)
followL.BorderSizePixel=0
followL.Font=Enum.Font.Code
followL.TextSize=10
followL.TextColor3=THEME.text
followL.TextXAlignment=Enum.TextXAlignment.Left
followL.Text="  alvo: nenhum"
followL.Parent=pgP
corner(followL,7)
toggle(pgP,"Perseguir alvo","follow",function(v)
if not v then cfg.follow_target=nil end
end)
task.spawn(function()
while running do
pcall(function()
local t=cfg.follow_target
followL.Text="  alvo: "..((t and t.Parent) and t.Name or "nenhum")
end)
task.wait(0.5)
end
end)

button(pgP,"Logar lista",function()
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
end)

end
-- ========== LOGS
do
local pgL=newPage("LOGS")
section(pgL,"TERMINAL")
local logBox=Instance.new("TextBox")
logBox.Size=UDim2.new(1,0,0,320)
logBox.BackgroundColor3=Color3.fromRGB(8,9,11)
logBox.BorderSizePixel=0
logBox.Font=Enum.Font.Code
logBox.TextSize=10
logBox.TextWrapped=true
logBox.MultiLine=true
logBox.ClearTextOnFocus=false
logBox.TextEditable=false
logBox.TextXAlignment=Enum.TextXAlignment.Left
logBox.TextYAlignment=Enum.TextYAlignment.Top
logBox.TextColor3=Color3.fromRGB(140,240,170)
logBox.Text=""
logBox.Parent=pgL
corner(logBox,8)
local function refreshLogs() logBox.Text=table.concat(LOGS,"\n") end
task.spawn(function()
while running do
pcall(function() if current=="LOGS" then refreshLogs() end end)
task.wait(0.6)
end
end)
button(pgL,"Copiar tudo",function()
refreshLogs()
if setclipboard then
pcall(setclipboard,logBox.Text)
log("copiado ("..#LOGS.." linhas)")
else
log("sem setclipboard: toque longo no texto")
end
end)
button(pgL,"Limpar",function() LOGS={}; refreshLogs() end,Color3.fromRGB(70,40,40))

end
-- ========== DUMP & SILENT
do
local pgD=newPage("DUMP")
section(pgD,"REMOTES")
input(pgD,"Filtro","dump_filter","knife / gun / hit")
button(pgD,"Listar remotes",function()
dumpRemotes(cfg.dump_filter or "")
end)
button(pgD,"Copiar lista",function()
local list=dumpRemotes(cfg.dump_filter or "")
local out={}
for _,d in ipairs(list) do out[#out+1]=d:GetFullName() end
if setclipboard then pcall(setclipboard,table.concat(out,"\n")) end
log("lista copiada ("..#out..")")
end)
local fillRemotes
button(pgD,"Atualizar lista",function() if fillRemotes then fillRemotes() end end)
local remCount=Instance.new("TextLabel")
remCount.Size=UDim2.new(1,0,0,14)
remCount.BackgroundTransparency=1
remCount.Font=Enum.Font.Code
remCount.TextSize=10
remCount.TextColor3=THEME.sub
remCount.TextXAlignment=Enum.TextXAlignment.Left
remCount.Text="  toque: listar"
remCount.Parent=pgD

local remList=Instance.new("ScrollingFrame")
remList.Size=UDim2.new(1,0,0,160)
remList.BackgroundColor3=Color3.fromRGB(11,12,15)
remList.BorderSizePixel=0
remList.ScrollBarThickness=3
remList.ScrollBarImageColor3=THEME.line
remList.CanvasSize=UDim2.new()
remList.Parent=pgD
corner(remList,8)
local remLay=Instance.new("UIListLayout")
remLay.Padding=UDim.new(0,2)
remLay.Parent=remList
local remPad=Instance.new("UIPadding")
remPad.PaddingTop=UDim.new(0,4)
remPad.PaddingLeft=UDim.new(0,4)
remPad.PaddingRight=UDim.new(0,4)
remPad.Parent=remList

local remTB=nil
fillRemotes=function()
for _,c in ipairs(remList:GetChildren()) do
if c:IsA("TextButton") then c:Destroy() end
end
local list=remoteList(cfg.dump_filter or "")
remCount.Text="  "..#list.." remotes (toque = silent)"
for _,d in ipairs(list) do
local b=Instance.new("TextButton")
b.Size=UDim2.new(1,-4,0,24)
b.BackgroundColor3=Color3.fromRGB(26,30,38)
b.BorderSizePixel=0
b.Font=Enum.Font.Code
b.TextSize=10
b.TextColor3=THEME.text
b.TextXAlignment=Enum.TextXAlignment.Left
b.Text="  "..d.Name.."   ["..d.ClassName:gsub("Remote","").."]"
b.Parent=remList
corner(b,6)
b.Activated:Connect(function()
cfg.silent_remote=d.Name
if remTB then remTB.Text=d.Name end
log("silent remote: "..d.Name)
end)
end
remList.CanvasSize=UDim2.fromOffset(0,#list*26+8)
end

section(pgD,"HOOK (SILENT AIM)")
toggle(pgD,"Hook: logar FireServer","dumphook",function(v)
installHook()
HOOK.on=v
log(v and "hook log: ON (ataca e ve no console)" or "hook log: OFF")
end)
remTB=input(pgD,"Remote do silent (ou *)","silent_remote","KnifeHit")
toggle(pgD,"Silent remoto ON","silent_remote_on",function(v)
local ok=installHook()
HOOK.silent=v and ok
log(v and ("silent remoto: "..cfg.silent_remote) or "silent remoto: OFF")
end)
button(pgD,"Status do hook",function()
log("instalado:"..tostring(HOOK.installed).." log:"..tostring(HOOK.on).." silent:"..tostring(HOOK.silent).." reescritas:"..HOOK.calls.." alvo:"..tostring(LASTAIM))
end)
button(pgD,"Limpar logs",function() LOGS={} end)

-- ========== EXPLOITS / TESTES
local pgX=newPage("EXPLOIT")
local warnL=Instance.new("TextLabel")
warnL.Size=UDim2.new(1,0,0,44)
warnL.BackgroundColor3=Color3.fromRGB(48,30,18)
warnL.BorderSizePixel=0
warnL.Font=Enum.Font.Code
warnL.TextSize=10
warnL.TextWrapped=true
warnL.TextColor3=Color3.fromRGB(255,196,140)
warnL.TextXAlignment=Enum.TextXAlignment.Left
warnL.Text="  area de teste. funcoes agressivas/detectaveis. use sabendo do risco."
warnL.Parent=pgX
corner(warnL,8)

section(pgX,"HITBOX")
toggle(pgX,"Expandir hitbox","hitboxex",function(v)
if not v and hbRestore then hbRestore() end
end)
slider(pgX,"Tamanho da hitbox","hitboxscale",1,10,1)
seg(pgX,"Parte da hitbox","hitboxparts",{{"Cabeca","Cabeca"},{"Corpo","Corpo"},{"Ambos","Ambos"}})
toggle(pgX,"So no assassino","hitboxmurderer")

section(pgX,"AUTOMACAO AGRESSIVA")
toggle(pgX,"Kill Aura","killaura")
slider(pgX,"Raio do Kill Aura","killaura_radius",5,40,1)
toggle(pgX,"Reach (x raio)","reach")
slider(pgX,"Reach x","reach_size",1,3,1)
toggle(pgX,"Fling no assassino","flingmurderer")
toggle(pgX,"Auto pegar arma caida","autogun")

section(pgX,"SILENT REMOTO")
remTB=input(pgX,"Remote do silent (ou *)","silent_remote","KnifeHit")
toggle(pgX,"Silent remoto ON","silent_remote_on",function(v)
local ok=installHook()
HOOK.silent=v and ok
log(v and ("silent remoto: "..cfg.silent_remote) or "silent remoto: OFF")
end)

button(pgX,"Combo vitoria (roubado)",function()
cfg.aim=true
cfg.autofire=true
cfg.silent=true
cfg.autokill=true
cfg.headshot=true
cfg.aimstyle="Cabeca"
cfg.hitboxex=true
cfg.hitboxscale=2
cfg.hitboxmurderer=false
log("combo vitoria: ligado")
end,Color3.fromRGB(58,96,64))

section(pgX,"INFO")
local exL=Instance.new("TextLabel")
exL.Size=UDim2.new(1,0,0,64)
exL.BackgroundColor3=Color3.fromRGB(11,12,15)
exL.BorderSizePixel=0
exL.Font=Enum.Font.Code
exL.TextSize=10
exL.TextWrapped=true
exL.TextColor3=THEME.sub
exL.TextXAlignment=Enum.TextXAlignment.Left
exL.TextYAlignment=Enum.TextYAlignment.Top
exL.Text="  hitbox: mexe no tamanho das partes do alvo (client-side).\n  kill aura: ataca tudo no raio. reach multiplica o raio.\n  silent remoto: reescreve o pacote antes de enviar."
exL.Parent=pgX
corner(exL,8)

end
-- ========== CONFIG
do
local pgS=newPage("CONFIG")
section(pgS,"Idioma")
local langRow=Instance.new("Frame")
langRow.Size=UDim2.new(1,0,0,60)
langRow.BackgroundTransparency=1
langRow.Parent=pgS
local lx,ly=0,0
for i,lg in ipairs({{"pt","Portugues"},{"en","English"},{"es","Espanol"},{"fr","Francais"},{"it","Italiano"},{"de","Deutsch"},{"ru","Russian"},{"zh","Chinese"}}) do
local b=Instance.new("TextButton")
b.Size=UDim2.fromOffset(56,26)
b.Position=UDim2.fromOffset(lx,ly)
b.BackgroundColor3=Color3.fromRGB(39,45,59)
b.BorderSizePixel=0
b.Font=Enum.Font.GothamBold
b.TextSize=9
b.TextColor3=THEME.text
regText(b,lg[2])
b.Parent=langRow
corner(b,7)
local code=lg[1]
b.Activated:Connect(function()
LANG=code
applyLang()
log("idioma: "..code)
end)
lx=lx+58
if lx>170 then lx=0; ly=ly+30 end
end

section(pgS,"VISUAL")
toggle(pgS,"Blur iOS","blur",function(on)
if blur then blur.Enabled=(on and main.Visible) end
end)
section(pgS,"TAMANHO")
local sizeRow=Instance.new("Frame")
sizeRow.Size=UDim2.new(1,0,0,30)
sizeRow.BackgroundTransparency=1
sizeRow.Parent=pgS
local sx2=0
for _,sz in ipairs({{"P",0.85},{"M",1.0},{"G",1.15}}) do
local b=Instance.new("TextButton")
b.Size=UDim2.fromOffset(90,28)
b.Position=UDim2.fromOffset(sx2,0)
b.BackgroundColor3=Color3.fromRGB(39,45,59)
b.BorderSizePixel=0
b.Text=sz[1]
b.Font=Enum.Font.GothamBold
b.TextSize=11
b.TextColor3=THEME.text
b.Parent=sizeRow
corner(b,7)
local target=sz[2]
b.Activated:Connect(function()
cfg.uiscale=target
TweenService:Create(scale,TweenInfo.new(0.25,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Scale=target}):Play()
log("escala do menu: "..target)
end)
sx2=sx2+94
end

section(pgS,"SISTEMA")
section(pgS,"Atualizacao")
toggle(pgS,"Checar ao abrir","autoupdate",function(v)
if v then task.delay(1,function() checkUpdate(false) end) end
end)
button(pgS,"Buscar atualizacao",function() checkUpdate(false) end,Color3.fromRGB(44,52,74))
button(pgS,"Atualizar agora",function() applyUpdate() end,Color3.fromRGB(70,56,30))
button(pgS,"Salvar config",function() saveCfg() end,Color3.fromRGB(46,70,54))
button(pgS,"Carregar config",function()
if loadCfg() then
pcall(function() if blur then blur.Enabled=(cfg.blur and main.Visible) end end)
pcall(function() if scaleRef then scaleRef.Scale=cfg.uiscale or scaleRef.Scale end end)
applyLang()
log("config aplicada")
end
end,Color3.fromRGB(46,58,70))
button(pgS,"Destravar personagem",function()
pcall(stopFly)
unlockChar()
end,Color3.fromRGB(58,84,110))
button(pgS,"Reset ESP",function() clearESP(); clearCoins(); log("reset") end,Color3.fromRGB(70,50,50))
button(pgS,"Desligar tudo",function()
running=false
pcall(clearESP); pcall(clearCoins); pcall(stopFly)
pcall(function() gui:Destroy() end)
pcall(function() espGui:Destroy() end)
pcall(function() if blur then blur:Destroy() end end)
end,Color3.fromRGB(120,44,44))

end
-- ========== FLUTUANTE
do
local float=Instance.new("TextButton")
float.Size=UDim2.fromOffset(46,46)
float.Position=UDim2.new(0,14,0.5,-23)
float.BackgroundColor3=Color3.fromRGB(24,28,36)
float.BorderSizePixel=0
float.Text="N"
float.Font=Enum.Font.GothamBlack
float.TextSize=20
float.TextColor3=THEME.accent
float.Parent=gui
corner(float,23)
local fst=Instance.new("UIStroke")
fst.Color=THEME.line; fst.Thickness=1.2; fst.Transparency=0.3; fst.Parent=float

local scale=Instance.new("UIScale")
scale.Scale=1
scale.Parent=main
scaleRef=scale
if cfg.uiscale then scale.Scale=cfg.uiscale end
scale:GetPropertyChangedSignal("Scale"):Connect(function()
for _,fn in ipairs(CANVASBIND) do pcall(fn) end
end)

local open=true
local animating=false

local function tween(obj,time,props,style)
local ti=TweenInfo.new(time,style or Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
local t=TweenService:Create(obj,ti,props)
t:Play()
return t
end

local function playIn()
scale.Scale=0.86
main.BackgroundTransparency=1
header.BackgroundTransparency=1
main.Visible=true
tween(scale,0.42,{Scale=1},Enum.EasingStyle.Back)
tween(main,0.30,{BackgroundTransparency=0.05})
tween(header,0.30,{BackgroundTransparency=0.12})
if blur and cfg.blur then
blur.Size=0
blur.Enabled=true
tween(blur,0.45,{Size=20},Enum.EasingStyle.Sine)
end
end

local function playOut()
if blur then
tween(blur,0.25,{Size=0},Enum.EasingStyle.Sine)
end
tween(scale,0.22,{Scale=0.9},Enum.EasingStyle.Quad)
local t=tween(main,0.22,{BackgroundTransparency=1},Enum.EasingStyle.Quad)
t.Completed:Connect(function()
if not open then main.Visible=false end
end)
end

local function setOpen(v)
if animating then return end
open=v
if v then
playIn()
else
playOut()
end
if blur and not v then
task.delay(0.3,function()
if not open and blur then blur.Enabled=false end
end)
end
end

float.Activated:Connect(function()
if animating then return end
setOpen(not open)
end)
minBtn.Activated:Connect(function() setOpen(false) end)

-- ========== LOOP UI
task.spawn(function()
while running do
pcall(function()
footer.Text=string.format("alvos:%d bill:%d box:%d draw:%s %s",
STAT.targets,STAT.bill,STAT.box,
HAS_DRAWING and "sim" or "nao",
(STAT.err~="" and ("| "..STAT.err:sub(1,22))) or "")
if current=="ESP" then
statL.Text=string.format("alvos: %d\nbillboard: %d\ncaixa: %d\ndrawing: %s\nerro: %s",
STAT.targets,STAT.bill,STAT.box,
HAS_DRAWING and "disponivel" or "INDISPONIVEL",
(STAT.err=="" and "nenhum") or STAT.err)
elseif current=="COMBAT" then
local t={}
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP then t[#t+1]=roleLine(pl) end
end
combL.Text=(#t>0) and table.concat(t,"\n") or "sozinho"
elseif current=="FARM" then
farmL.Text=string.format("moedas: %d\nauto farm: %s\nsubsolo: %d\nauto coletar: %s",
#allCoins(),tostring(cfg.autofarm),cfg.undery,tostring(cfg.autocollect))
end
end)
task.wait(0.5)
end
end)

selectTab("ESP")
main.Visible=false
open=false
task.delay(0.15,function() setOpen(true) end)
do
local toast=Instance.new("TextLabel")
toast.Size=UDim2.new(1,-20,0,46)
toast.Position=UDim2.new(0,10,0,54)
toast.BackgroundColor3=Color3.fromRGB(44,18,18)
toast.BackgroundTransparency=0.08
toast.BorderSizePixel=0
toast.TextWrapped=true
toast.Font=Enum.Font.Code
toast.TextSize=10
toast.TextColor3=Color3.fromRGB(255,170,170)
toast.TextXAlignment=Enum.TextXAlignment.Left
toast.Text="fluent falhou: "..tostring(FLUENT_ERR)
toast.Parent=gui
corner(toast,8)
task.delay(14,function() if toast then toast:Destroy() end end)
end
print("[NIGHT] ui pronta")
log("Night v5 carregado")
log("place: "..tostring(game.PlaceId))
log("drawing: "..(HAS_DRAWING and "sim" or "nao"))
log("players: "..#Players:GetPlayers())
end
end

if FLUENT_OK then
local W=FLUENT_WINDOW
local function sec(t,name)
if not t then return nil end
local okk,res=pcall(function() return t:AddSection(T(name)) end)
if okk and res then return res end
return nil
end
local g=sec
local gR=sec
local function tog(group,key,title,def,cb)
if not group then return end
local info={
Title=T(title),
Default=def or false,
Callback=function(v)
cfg[key]=v
log(title..": "..tostring(v))
if cb then cb(v) end
end,
}
local el
local okk=pcall(function() el=group:AddToggle(key,info) end)
if not okk then pcall(function() el=group:AddToggle(info) end) end
if el then LBLREG[#LBLREG+1]={el=el,key=title} end
end
local function bindTouchSlider(el,minv,maxv)
if not el or not el.Frame then return end
local frame=el.Frame
local function update(px)
local ax,aw=frame.AbsolutePosition.X,frame.AbsoluteSize.X
local rx=ax+aw-160
local ratio=math.clamp((px-rx)/150,0,1)
local value=minv+ratio*(maxv-minv)
pcall(function() el:SetValue(value) end)
end
local dragging=false
frame.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
dragging=true
update(i.Position.X)
end
end)
UIS.InputChanged:Connect(function(i)
if dragging and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
update(i.Position.X)
end
end)
UIS.InputEnded:Connect(function(i)
if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
dragging=false
end
end)
end

local function sld(group,key,title,minv,maxv,def,cb)
if not group then return end
local info={
Title=T(title),
Default=def or minv,
Min=minv,
Max=maxv,
Rounding=0,
Callback=function(v)
cfg[key]=v
if cb then cb(v) end
end,
}
local el
local okk=pcall(function() el=group:AddSlider(key,info) end)
if not okk then pcall(function() el=group:AddSlider(info) end) end
if el then
LBLREG[#LBLREG+1]={el=el,key=title}
bindTouchSlider(el,minv,maxv)
end
end
local function btn(group,title,cb)
if not group then return end
local info={
Title=T(title),
Callback=function()
local okk,e=pcall(cb)
if not okk then log("erro: "..tostring(e)) end
end,
}
local el
local okk=pcall(function() el=group:AddButton(T(title),info) end)
if not okk then pcall(function() el=group:AddButton(info) end) end
if el then LBLREG[#LBLREG+1]={el=el,key=title} end
end
local function inp(group,key,title,def,cb)
if not group then return end
local info={
Title=T(title),
Default=def or "",
Placeholder=def or "",
Callback=function(v)
if cb then cb(v) else cfg[key]=v end
end,
}
local el
local okk=pcall(function() el=group:AddInput(key,info) end)
if not okk then pcall(function() el=group:AddInput(info) end) end
if el then LBLREG[#LBLREG+1]={el=el,key=title} end
end

local function lbl(group,text)
if not group then return end
local okk=pcall(function() group:AddParagraph(T(text)) end)
if not okk then
pcall(function() group:AddParagraph({Title=text,Content=""}) end)
end
if not okk then pcall(function() group:AddLabel(text) end) end
end
local function drop(group,key,title,values,def,cb)
if not group then return end
local info={
Title=T(title),
Values=values,
Default=def,
Multi=false,
Callback=function(v)
if cb then cb(v) end
end,
}
local el
local okk=pcall(function() el=group:AddDropdown(key,info) end)
if not okk then pcall(function() el=group:AddDropdown(info) end) end
if el then LBLREG[#LBLREG+1]={el=el,key=title} end
end

local function addTab(name,icon)
local okk,res=pcall(function() return W:AddTab({Title=name,Icon=icon}) end)
if okk and res then return res end
local okk2,res2=pcall(function() return W:AddTab(name,icon) end)
if okk2 and res2 then return res2 end
local okk3,res3=pcall(function() return W:AddTab(name) end)
if okk3 then return res3 end
return nil
end
local T={}
T.ESP=addTab("Alvos","eye")
T.MOV=addTab("Mov","move")
T.ANTI=addTab("Anti","shield")
T.FARM=addTab("Farm","coins")
T.COMBAT=addTab("Combat","swords")
T.PLAYER=addTab("Player","users")
T.DUMP=addTab("Dump","code")
T.LOGS=addTab("Logs","terminal")
T.ROLE=addTab("Role","sword")
	T.CONFIG=addTab("Config","settings")

-- ALVOS
local e1=g(T.ESP,"Nomes")
tog(e1,"name","Nome",cfg.name)
tog(e1,"role","Role",cfg.role)
tog(e1,"dist","Distancia",cfg.dist)
tog(e1,"hp","Barra de vida",cfg.hp)
local e2=g(T.ESP,"Caixa")
drop(e2,"boxmode","Tipo de caixa",{"Off","Corpo","Cantos","3D"},"Off",function(v)
if v=="Off" then cfg.box="none"
elseif v=="Corpo" then cfg.box="corpo"
elseif v=="Cantos" then cfg.box="cantos"
else cfg.box="3d" end
log("caixa: "..cfg.box)
end)
local e3=g(T.ESP,"Linhas")
tog(e3,"skeleton","Esqueleto",cfg.skeleton)
tog(e3,"spline","Snapline",cfg.spline)
tog(e3,"dot","Ponto na cabeca",cfg.dot)
local e4=g(T.ESP,"Corpo")
tog(e4,"chams","Chams",cfg.chams)
tog(e4,"byrole","Cor por role",cfg.byrole)
local e5=g(T.ESP,"Perigo")
tog(e5,"reveal","Revelar assassino",cfg.reveal)
local e6R=gR(T.ESP,"Ajuste")
sld(e6R,"maxdist","Distancia maxima",200,4000,cfg.maxdist)
sld(e6R,"thickness","Espessura",1,5,cfg.thickness)
local e7R=gR(T.ESP,"Status")
btn(e7R,"Diagnostico ESP",function() espDebug() end)
local function updStatus()
pcall(function()
if Fluent and Fluent.Options and e7R then end
end)
end
btn(e6R,"TESTE: NIGHT OK",function()
local ch=myChar()
local head=ch and partOf(ch,"Head")
if not head then log("sem head") return end
local bb=Instance.new("BillboardGui")
bb.Size=UDim2.fromOffset(200,40)
bb.Adornee=head
bb.StudsOffsetWorldSpace=Vector3.new(0,2,0)
bb.AlwaysOnTop=true
bb.Parent=espGui
local l=Instance.new("TextLabel")
l.BackgroundTransparency=1
l.Size=UDim2.new(1,0,1,0)
l.Font=Enum.Font.GothamBlack
l.TextSize=16
l.TextColor3=Color3.fromRGB(120,255,160)
l.Text="NIGHT OK"
l.Parent=bb
log("teste criado")
task.delay(6,function() bb:Destroy() end)
end)

-- MOV
local m1=g(T.MOV,"Velocidade")
sld(m1,"walkspeed","WalkSpeed",16,500,cfg.walkspeed)
sld(m1,"jumppower","JumpPower",50,500,cfg.jumppower)
local m2=g(T.MOV,"Pulo")
tog(m2,"infjump","Pulo infinito",cfg.infjump)
tog(m2,"bombjump","Auto bomb jump",cfg.bombjump)
tog(m2,"wallhop","Wallhop",cfg.wallhop)
local m3=g(T.MOV,"Voo")
tog(m3,"fly","Voar (botoes na tela)",cfg.fly,function(on)
if not on then stopFly() end
end)
sld(m3,"flyspeed","Velocidade do voo",10,300,cfg.flyspeed)
local m4=g(T.MOV,"Outros")
tog(m4,"noclip","Noclip",cfg.noclip)
tog(m4,"ghost","Ghost",cfg.ghost)
local m5R=gR(T.MOV,"Teleporte")
lbl(m5R,"teleporte por player agora fica na aba Player")

-- ANTI
local a1=g(T.ANTI,"Protecao")
tog(a1,"antiafk","Anti AFK",cfg.antiafk)
tog(a1,"antivoid","Anti Void",cfg.antivoid)
tog(a1,"antifling","Anti Fling",cfg.antifling)
local a2R=gR(T.ANTI,"Info")
lbl(a2R,"Anti AFK: input a cada 55s")
lbl(a2R,"Anti Void: volta pra ultima posicao")
lbl(a2R,"Anti Fling: zera velocidade > 600")

-- FARM
local f1=g(T.FARM,"Moeda")
tog(f1,"coin_esp","Coin ESP",cfg.coin_esp)
tog(f1,"autocollect","Auto coletar",cfg.autocollect)
tog(f1,"pickup","Raio de coleta (magnet)",cfg.pickup)
sld(f1,"pickup_radius","Raio do magnet",10,150,cfg.pickup_radius)
sld(f1,"coinradius","Raio de coleta",20,600,cfg.coinradius)
local f2=g(T.FARM,"Auto farm")
drop(f2,"travel","Modo de movimento",{"Teleporte","Voo","Andar"},"Teleporte",function(v)
if v=="Voo" then cfg.travel="fly"
elseif v=="Andar" then cfg.travel="walk"
else cfg.travel="tp" end
log("modo de movimento: "..cfg.travel)
end)
tog(f2,"autofarm","Auto farm (subsolo)",cfg.autofarm)
tog(f2,"farmsafe","Farm seguro (foge do assassino)",cfg.farmsafe)
sld(f2,"farmradius","Raio de seguranca",20,300,cfg.farmradius)
sld(f2,"undery","Altura do subsolo",-200,0,cfg.undery)
local f3R=gR(T.FARM,"Acoes")
btn(f3R,"Coletar mais proxima",function()
local ch,root=myChar()
if not ch or not root then return end
local coins=allCoins()
if #coins==0 then log("sem moeda") return end
local best,bd=nil,math.huge
for _,c in ipairs(coins) do
local d=(c.Position-root.Position).Magnitude
if d<bd then best,bd=c,d end
end
if best then collectAt(best); log("coletando a "..math.floor(bd)) end
end)

-- COMBAT
local c1=g(T.COMBAT,"Arma")
tog(c1,"autoequip","Auto equipar",cfg.autoequip)
tog(c1,"autoswing","Auto golpe",cfg.autoswing)
local cA=g(T.COMBAT,"Mira")
drop(cA,"aimstyle","Estilo de mira",{"Cabeca","Corpo","Auto","Suave","Insta"},cfg.aimstyle,function(v)
cfg.aimstyle=v
log("mira: "..v)
end)
tog(cA,"aim","Auto mira",cfg.aim)
tog(cA,"autofire","Auto atirar / golpear",cfg.autofire)
sld(cA,"aimdist","Alcance da mira",30,600,cfg.aimdist)
sld(cA,"aimsmooth","Suavidade",5,100,cfg.aimsmooth)
local cH=g(T.COMBAT,"Hitbox do inimigo")
tog(cH,"hitboxex","Expandir hitbox",cfg.hitboxex,function(v)
if not v then hbRestore() end
end)
sld(cH,"hitboxscale","Tamanho da hitbox",1,10,cfg.hitboxscale)
drop(cH,"hitboxparts","Parte da hitbox",{"Cabeca","Corpo","Ambos"},cfg.hitboxparts,function(v) cfg.hitboxparts=v end)
tog(cH,"hitboxmurderer","So no assassino",cfg.hitboxmurderer)
local cX=g(T.COMBAT,"Extras")
tog(cX,"killaura","Kill Aura",cfg.killaura)
sld(cX,"killaura_radius","Raio do Kill Aura",5,40,cfg.killaura_radius)
tog(cX,"reach","Reach (x raio)",cfg.reach)
sld(cX,"reach_size","Reach x",1,3,cfg.reach_size)
tog(cX,"silent","Silent aim",cfg.silent)
tog(cX,"autokill_onlymurderer","Auto kill so assassino",cfg.autokill_onlymurderer)
tog(cX,"notifymurderer","Notificador de assassino",cfg.notifymurderer)
tog(cX,"flingmurderer","Fling no assassino",cfg.flingmurderer)
tog(cX,"autogun","Auto pegar arma caida",cfg.autogun)
btn(cX,"Combo vitoria",function()
cfg.aim=true
cfg.autofire=true
cfg.silent=true
cfg.autokill=true
cfg.aimstyle="Cabeca"
cfg.hitboxex=true
cfg.hitboxscale=2
cfg.hitboxmurderer=false
log("combo vitoria: ligado")
end)
local c2=g(T.COMBAT,"Fuga")
tog(c2,"escape","Fugir do assassino",cfg.escape)
sld(c2,"escape_radius","Raio de fuga",10,200,cfg.escape_radius)

-- ROLE
local r1=g(T.ROLE,"Ajuda por papel")
lbl(r1,"deteccao automatica: se voce for sheriff mira no assassino, se for assassino mira em innocent/sheriff")
tog(r1,"autokill","Auto kill (teleporte + golpe)",cfg.autokill)
tog(r1,"fleesheriff","Fugir do xerife (assassino)",cfg.fleesheriff)
local r2=g(T.ROLE,"Ajuste")
sld(r2,"killdist","Alcance do auto kill",5,60,cfg.killdist)
btn(r2,"Logar meu papel",function()
log("meu papel: "..getRole(LP))
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
end)

-- PLAYER
local p1=g(T.PLAYER,"Servidor")
btn(p1,"Lista de players",function() openPlayerList() end)
btn(p1,"Descobrir funcoes",function() discoverFunctions() end)
lbl(p1,"TP e lista completa no botao Lista de players")
btn(p1,"Logar lista",function()
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
end)
local pF=g(T.PLAYER,"Perseguir")
tog(pF,"follow","Perseguir alvo",cfg.follow,function(v)
if not v then cfg.follow_target=nil end
end)
local names={}
for _,pl in ipairs(Players:GetPlayers()) do names[#names+1]=pl.Name end
drop(pF,"follow_pick","Alvo",names,(cfg.follow_target and cfg.follow_target.Name) or "",function(v)
for _,pl in ipairs(Players:GetPlayers()) do
if pl.Name==v then cfg.follow_target=pl; cfg.follow=true end
end
log("alvo: "..tostring(v))
end)
local p2R=gR(T.PLAYER,"Info")
lbl(p2R,"knife = Murderer | gun = Sheriff")

-- LOGS
local l1=g(T.LOGS,"Terminal")
lbl(l1,"tudo vai pro console tambem")
btn(l1,"Copiar logs",function()
local txt=table.concat(LOGS,"\n")
if setclipboard then pcall(setclipboard,txt); log("copiado ("..#LOGS..")") else log("sem setclipboard") end
end)
btn(l1,"Limpar logs",function() LOGS={} end)
local l2R=gR(T.LOGS,"Dump")
btn(l2R,"Logar jogadores",function()
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
end)

-- DUMP
local d1=g(T.DUMP,"Remotes")
inp(d1,"dump_filter","Filtro","")
btn(d1,"Listar remotes",function() dumpRemotes(cfg.dump_filter or "") end)
btn(d1,"Copiar lista",function()
local list=dumpRemotes(cfg.dump_filter or "")
local out={}
for _,d in ipairs(list) do out[#out+1]=d:GetFullName() end
if setclipboard then pcall(setclipboard,table.concat(out,"\n")) end
log("lista copiada ("..#out..")")
end)
local d2=g(T.DUMP,"Silent aim (remoto)")
tog(d2,"dumphook","Hook: logar FireServer",cfg.dumphook,function(v)
installHook()
HOOK.on=v
end)
inp(d2,"silent_remote","Remote do silent (ou *)","KnifeHit")
tog(d2,"silent_remote_on","Silent remoto ON",cfg.silent_remote_on,function(v)
local ok=installHook()
HOOK.silent=v and ok
log(v and ("silent remoto: "..cfg.silent_remote) or "silent remoto: OFF")
end)
btn(d2,"Status do hook",function()
log("instalado:"..tostring(HOOK.installed).." log:"..tostring(HOOK.on).." silent:"..tostring(HOOK.silent).." reescritas:"..HOOK.calls)
end)
btn(d2,"Limpar logs",function() LOGS={} end)

-- CONFIG
local langBox=g(T.CONFIG,"Idioma")
drop(langBox,"lang","Idioma",{"Portugues","English","Espanol","Francais","Italiano","Deutsch","Russian","Chinese"},"Portugues",function(v)
if v=="English" then LANG="en"
elseif v=="Espanol" then LANG="es"
elseif v=="Francais" then LANG="fr"
elseif v=="Italiano" then LANG="it"
elseif v=="Deutsch" then LANG="de"
elseif v=="Russian" then LANG="ru"
elseif v=="Chinese" then LANG="zh"
else LANG="pt" end
applyLang()
log("idioma: "..LANG)
pcall(function() Fluent:Notify({Title="NIGHT",Content="idioma: "..LANG,Duration=4}) end)
end)

local s1=g(T.CONFIG,"Sistema")
btn(s1,"Reset ESP",function() clearESP(); clearCoins(); log("reset") end)
btn(s1,"Desligar tudo",function()
running=false
pcall(clearESP); pcall(clearCoins); pcall(stopFly)
pcall(function() if padGui then padGui:Destroy() end end)
pcall(function() if Fluent then Fluent:Destroy() end end)
end)
local s3R=gR(T.CONFIG,"Tamanho")
local function setUIScale(v)
local root=W.Root
if not root then return end
local us=root:FindFirstChildOfClass("UIScale")
if not us then
us=Instance.new("UIScale")
us.Parent=root
end
us.Scale=v
log("escala do menu: "..v)
end
btn(s3R,"Pequeno",function() setUIScale(0.7) end)
btn(s3R,"Medio",function() setUIScale(0.85) end)
btn(s3R,"Grande",function() setUIScale(1) end)
setUIScale(0.85)

local s2R=gR(T.CONFIG,"Tema")
btn(s2R,"Escuro",function() pcall(function() Fluent:SetTheme("Dark") end) end)
btn(s2R,"Escurissimo",function() pcall(function() Fluent:SetTheme("Darker") end) end)
btn(s2R,"Claro",function() pcall(function() Fluent:SetTheme("Light") end) end)
btn(s2R,"Ciano",function() pcall(function() Fluent:SetTheme("Aqua") end) end)
btn(s2R,"Ametista",function() pcall(function() Fluent:SetTheme("Amethyst") end) end)
btn(s2R,"Rosa",function() pcall(function() Fluent:SetTheme("Rose") end) end)

do
local fgui=Instance.new("ScreenGui")
fgui.Name="NightToggle"; fgui.IgnoreGuiInset=true; fgui.ResetOnSpawn=false
fgui.DisplayOrder=95
pcall(function() fgui.Parent=gethui and gethui() or LP:WaitForChild("PlayerGui") end)
if not fgui.Parent then fgui.Parent=LP:WaitForChild("PlayerGui") end

local fb=Instance.new("TextButton")
fb.Size=UDim2.fromOffset(44,44)
fb.Position=UDim2.new(0,12,0.5,-22)
fb.BackgroundColor3=Color3.fromRGB(24,28,36)
fb.BackgroundTransparency=0.1
fb.BorderSizePixel=0
fb.Text="N"
fb.Font=Enum.Font.GothamBlack
fb.TextSize=18
fb.TextColor3=Color3.fromRGB(150,186,255)
fb.Parent=fgui
local fc=Instance.new("UICorner"); fc.CornerRadius=UDim.new(1,0); fc.Parent=fb
local fs=Instance.new("UIStroke")
fs.Color=Color3.fromRGB(120,150,205); fs.Thickness=1.2; fs.Transparency=0.35; fs.Parent=fb

local function toggleWin()
local okk=pcall(function() W:Minimize() end)
if not okk then
pcall(function() W.Root.Visible=not W.Root.Visible end)
end
end
fb.Activated:Connect(toggleWin)
end

if Fluent then
pcall(function()
Fluent:Notify({Title="NIGHT",Content="carregado | botao N abre/fecha o menu",Duration=6})
end)
end
end

log("place: "..tostring(game.PlaceId))
log("drawing: "..(HAS_DRAWING and "sim" or "nao"))
log("players: "..#Players:GetPlayers())
log("ui: "..(FLUENT_OK and "fluent" or ("night | fluent falhou: "..tostring(FLUENT_ERR))))

end)

print("[NIGHT] fim ok="..tostring(ok)..(ok and "" or (" erro="..tostring(err))))
if not ok then
warn("[NIGHT] erro fatal: "..tostring(err))
local Players2=game:GetService("Players")
local sg=Instance.new("ScreenGui")
pcall(function() sg.Parent=Players2.LocalPlayer:WaitForChild("PlayerGui") end)
local f=Instance.new("Frame")
f.Size=UDim2.fromOffset(320,140)
f.Position=UDim2.new(0.5,-160,0.15,0)
f.BackgroundColor3=Color3.fromRGB(28,10,10)
f.BorderSizePixel=0
f.Parent=sg
local l=Instance.new("TextLabel")
l.Size=UDim2.new(1,-16,1,-16)
l.Position=UDim2.fromOffset(8,8)
l.BackgroundTransparency=1
l.TextWrapped=true
l.Font=Enum.Font.Code
l.TextSize=11
l.TextColor3=Color3.fromRGB(255,140,140)
l.TextXAlignment=Enum.TextXAlignment.Left
l.TextYAlignment=Enum.TextYAlignment.Top
l.Text="NIGHT erro fatal:\n"..tostring(err)
l.Parent=f
end
