-- NIGHT | MM2 | Android (Delta/Arceus)
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/mm2-hub/main/lunar_mm2.lua"))()

local ok, err = pcall(function()

local Players   = game:GetService("Players")
local RunService= game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local Lighting  = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local t0=os.clock()
while not Players.LocalPlayer and os.clock()-t0<10 do task.wait(0.1) end
local LP=Players.LocalPlayer
if not LP then error("LocalPlayer nulo") end
local Camera=Workspace.CurrentCamera

local running=true
local LOGS={}
local function log(msg)
local s=tostring(msg)
local stamp=string.format("%02d:%02d:%02d",os.date("*t").hour or 0,os.date("*t").min or 0,os.date("*t").sec or 0)
LOGS[#LOGS+1]=stamp.."  "..s
if #LOGS>1500 then table.remove(LOGS,1) end
print("[NIGHT] "..s)
end

-- ============================== TEMA
local THEME={
bg=Color3.fromRGB(13,14,17),
panel=Color3.fromRGB(20,22,27),
metalA=Color3.fromRGB(64,70,84),
metalB=Color3.fromRGB(22,24,30),
line=Color3.fromRGB(72,82,102),
accent=Color3.fromRGB(150,185,255),
text=Color3.fromRGB(233,238,248),
sub=Color3.fromRGB(138,148,168),
ok=Color3.fromRGB(120,225,155),
danger=Color3.fromRGB(255,95,95),
}

local cfg={
esp=false,name=true,role=true,hp=true,dist=true,chams=false,
box="none",skeleton=false,dot=false,spline=false,box3d=false,
maxdist=1200,thickness=1,color=Color3.fromRGB(150,185,255),byrole=true,
coin_esp=false,autocollect=false,coinradius=120,collect_delay=0.25,
fly=false,flyspeed=55,noclip=false,walkspeed=16,jumppower=50,infjump=false,ghost=false,
reveal=false,autoequip=false,autoswing=false,escape=false,escape_radius=45,
blur=true,
}

-- ============================== ESP
local espGui=Instance.new("ScreenGui")
espGui.Name="NightESP"; espGui.IgnoreGuiInset=true; espGui.ResetOnSpawn=false
espGui.DisplayOrder=4; espGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pcall(function() espGui.Parent=gethui and gethui() or LP:WaitForChild("PlayerGui") end)
if not espGui.Parent then espGui.Parent=LP:WaitForChild("PlayerGui") end

local HAS_DRAWING=false
pcall(function() local d=Drawing.new("Line"); d:Remove(); HAS_DRAWING=true end)

local STAT={targets=0,bill=0,box=0,err="",drawing=HAS_DRAWING}

local pool={}
local function poolOf(pl)
local t=pool[pl]
if not t then
t={bill=nil,nameL=nil,distL=nil,hpb=nil,hpf=nil,tag=nil,hl=nil,skel={},box=nil,dot=nil,spline=nil,edges={}}
pool[pl]=t
end
return t
end

local function roleColor(r)
if r=="Murderer" then return Color3.fromRGB(255,90,90) end
if r=="Sheriff" then return Color3.fromRGB(105,170,255) end
if r=="Morto" then return Color3.fromRGB(140,140,140) end
return Color3.fromRGB(120,225,155)
end

local function toolsOf(pl)
local out={}
for _,bag in ipairs({pl.Character,pl:FindFirstChild("Backpack")}) do
if bag then
for _,o in ipairs(bag:GetChildren()) do
if o:IsA("Tool") then out[#out+1]=o.Name end
end
end
end
return out
end

local function getRole(pl)
local ch=pl.Character
if not ch then return "Saindo" end
local hum=ch:FindFirstChildOfClass("Humanoid")
if hum and hum.Health<=0 then return "Morto" end
local a=pl:GetAttribute("Role") or ch:GetAttribute("Role")
if type(a)=="string" then
local l=a:lower()
if l:find("murder") then return "Murderer" end
if l:find("sheriff") then return "Sheriff" end
if l:find("innocent") then return "Innocent" end
end
local names={}
for _,n in ipairs(toolsOf(pl)) do names[#names+1]=n:lower() end
for _,n in ipairs(names) do if n:find("knife") then return "Murderer" end end
for _,n in ipairs(names) do
if n:find("gun") or n:find("revolver") or n:find("pistol") then return "Sheriff" end
end
return "Innocent"
end

local R6B={{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local R15B={
{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}

local function partOf(ch,n)
local p=ch:FindFirstChild(n)
if p and p:IsA("BasePart") then return p end
return nil
end

local function billboardFor(t,pl,ch)
local head=partOf(ch,"Head")
if not head then return nil end
if t.bill and t.bill.Adornee==head then return t.bill end
if t.bill then t.bill:Destroy() end

local bb=Instance.new("BillboardGui")
bb.Name="NightESP"
bb.Adornee=head
bb.Size=UDim2.fromOffset(200,52)
bb.StudsOffsetWorldSpace=Vector3.new(0,1.6,0)
bb.AlwaysOnTop=true
bb.LightInfluence=0
bb.MaxDistance=8000
bb.ResetOnSpawn=false
bb.Parent=espGui

local nm=Instance.new("TextLabel")
nm.BackgroundTransparency=1; nm.Size=UDim2.new(1,0,0,15); nm.Position=UDim2.fromOffset(0,0)
nm.Font=Enum.Font.GothamBold; nm.TextSize=12; nm.TextColor3=Color3.new(1,1,1)
nm.TextStrokeTransparency=0.35; nm.Text=""; nm.Parent=bb

local dl=Instance.new("TextLabel")
dl.BackgroundTransparency=1; dl.Size=UDim2.new(1,0,0,13); dl.Position=UDim2.fromOffset(0,15)
dl.Font=Enum.Font.Gotham; dl.TextSize=10; dl.TextColor3=Color3.fromRGB(205,212,228)
dl.TextStrokeTransparency=0.45; dl.Text=""; dl.Parent=bb

local hb=Instance.new("Frame")
hb.BorderSizePixel=0; hb.BackgroundColor3=Color3.fromRGB(18,18,22)
hb.Size=UDim2.new(0.8,0,0,4); hb.Position=UDim2.new(0.1,0,0,31); hb.Visible=false; hb.Parent=bb
local hf=Instance.new("Frame")
hf.BorderSizePixel=0; hf.BackgroundColor3=Color3.fromRGB(120,225,155)
hf.Size=UDim2.new(1,0,1,0); hf.Parent=hb

local tg=Instance.new("TextLabel")
tg.BackgroundTransparency=1; tg.Size=UDim2.new(1,0,0,13); tg.Position=UDim2.fromOffset(0,36)
tg.Font=Enum.Font.GothamBold; tg.TextSize=10; tg.TextColor3=Color3.fromRGB(255,120,120)
tg.TextStrokeTransparency=0.3; tg.Text=""; tg.Parent=bb

t.bill=bb; t.nameL=nm; t.distL=dl; t.hpb=hb; t.hpf=hf; t.tag=tg
return bb
end

local function clearDrawing(t)
for _,l in ipairs(t.skel) do pcall(function() l:Remove() end) end
t.skel={}
if t.box then pcall(function() t.box:Remove() end); t.box=nil end
if t.dot then pcall(function() t.dot:Remove() end); t.dot=nil end
if t.spline then pcall(function() t.spline:Remove() end); t.spline=nil end
for _,l in ipairs(t.edges) do pcall(function() l:Remove() end) end
t.edges={}
end

local function destroyEntry(t)
if t.bill then t.bill:Destroy() end
if t.hl then t.hl:Destroy() end
clearDrawing(t)
end

local function clearESP()
for pl,t in pairs(pool) do destroyEntry(t); pool[pl]=nil end
end

local function w2s(p)
local sp,on=Camera:WorldToScreenPoint(p)
return sp.X,sp.Y,(on and sp.Z>0)
end

local function bodyLimits(ch)
local list = partOf(ch,"UpperTorso") and {
"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand",
"RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot",
"RightUpperLeg","RightLowerLeg","RightFoot"} or
{"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
local mn,mx=nil,nil
for _,n in ipairs(list) do
local p=partOf(ch,n)
if p then
local h=p.Size/2
for _,sx in ipairs({-1,1}) do for _,sy in ipairs({-1,1}) do for _,sz in ipairs({-1,1}) do
local w=(p.CFrame*Vector3.new(sx*h.X,sy*h.Y,sz*h.Z)).Position
if not mn then mn,mx=w,w else
mn=Vector3.new(math.min(mn.X,w.X),math.min(mn.Y,w.Y),math.min(mn.Z,w.Z))
mx=Vector3.new(math.max(mx.X,w.X),math.max(mx.Y,w.Y),math.max(mx.Z,w.Z))
end
end end end
end
end
return mn,mx
end

local CORNERS={{-1,-1,-1},{1,-1,-1},{1,1,-1},{-1,1,-1},{-1,-1,1},{1,-1,1},{1,1,1},{-1,1,1}}
local EDGES={{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}

local function drawESP(pl)
local t=poolOf(pl)
local ch=pl.Character
if pl==LP or not ch then
if t.bill then t.bill.Enabled=false end
if t.hl then t.hl.Enabled=false end
clearDrawing(t)
return
end
local hum=ch:FindFirstChildOfClass("Humanoid")
local root=ch:FindFirstChild("HumanoidRootPart") or partOf(ch,"Torso")
if not hum or hum.Health<=0 or not root then
if t.bill then t.bill.Enabled=false end
if t.hl then t.hl.Enabled=false end
clearDrawing(t)
return
end

local role=getRole(pl)
local dist=(root.Position-Camera.CFrame.Position).Magnitude
local hunted=(cfg.reveal and role=="Murderer")
if dist>cfg.maxdist and not hunted then
if t.bill then t.bill.Enabled=false end
if t.hl then t.hl.Enabled=false end
clearDrawing(t)
return
end

local col = cfg.byrole and roleColor(role) or cfg.color
if hunted then col=Color3.fromRGB(255,60,60) end

-- billboard
local bb=billboardFor(t,pl,ch)
if bb then
bb.Enabled=true
if t.nameL then
local showName = cfg.name or hunted
t.nameL.Visible=showName
t.nameL.Text = hunted and (pl.Name.."  ASSASSINO")
or (cfg.role and (pl.Name.." ["..role.."]") or pl.Name)
end
if t.distL then
t.distL.Visible=cfg.dist
t.distL.Text=string.format("%dm",math.floor(dist/3))
end
if t.hpb then
t.hpb.Visible=cfg.hp
local f=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
t.hpf.Size=UDim2.new(f,0,1,0)
t.hpf.BackgroundColor3=Color3.fromRGB(255*(1-f),255*f,80)
end
if t.tag then
t.tag.Text = hunted and "PERIGO" or ""
end
end

-- chams
if cfg.chams or hunted then
if not t.hl or t.hl.Parent~=ch then
if t.hl then t.hl:Destroy() end
t.hl=Instance.new("Highlight")
t.hl.Parent=ch
t.hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
t.hl.FillTransparency=0.6
t.hl.OutlineTransparency=0
end
t.hl.FillColor=col; t.hl.OutlineColor=col; t.hl.Enabled=true
elseif t.hl then
t.hl.Enabled=false
end

STAT.bill=STAT.bill+1

-- drawing
if not HAS_DRAWING then return end
local mn,mx=bodyLimits(ch)
if not mn then return end
local minx,miny,maxx,maxy=math.huge,math.huge,-math.huge,-math.huge
local pt={}
local any=false
for i,s in ipairs(CORNERS) do
local wp=Vector3.new((s[1]<0) and mn.X or mx.X,(s[2]<0) and mn.Y or mx.Y,(s[3]<0) and mn.Z or mx.Z)
local x,y,v=w2s(wp)
pt[i]={x=x,y=y,on=v}
if v then
any=true
if x<minx then minx=x end
if x>maxx then maxx=x end
if y<miny then miny=y end
if y>maxy then maxy=y end
end
end
if not any then return end
local W,H=maxx-minx,maxy-miny

if cfg.box~="none" or hunted then
if not t.box then t.box=Drawing.new("Square") end
t.box.Position=Vector2.new(minx,miny)
t.box.Size=Vector2.new(W,H)
t.box.Color=col
t.box.Thickness=hunted and 3 or cfg.thickness
t.box.Filled=false
t.box.Visible=(cfg.box=="corpo") or (cfg.box=="cantos") or hunted
STAT.box=STAT.box+1
end

if cfg.box=="3d" then
for i,e in ipairs(EDGES) do
if not t.edges[i] then t.edges[i]=Drawing.new("Line") end
local a,b=pt[e[1]],pt[e[2]]
local l=t.edges[i]
if a.on and b.on then
l.From=Vector2.new(a.x,a.y); l.To=Vector2.new(b.x,b.y)
l.Color=col; l.Thickness=cfg.thickness; l.Visible=true
else
l.Visible=false
end
end
end

if cfg.skeleton then
local bones=partOf(ch,"UpperTorso") and R15B or R6B
for i,b in ipairs(bones) do
if not t.skel[i] then t.skel[i]=Drawing.new("Line") end
local a=partOf(ch,b[1]); local c=partOf(ch,b[2])
local l=t.skel[i]
if a and c and a~=c then
local ax,ay,av=w2s(a.Position)
local cx,cy,cv=w2s(c.Position)
if av and cv then
l.From=Vector2.new(ax,ay); l.To=Vector2.new(cx,cy)
l.Color=col; l.Thickness=cfg.thickness+0.5; l.Visible=true
else l.Visible=false end
else l.Visible=false end
end
end

if cfg.dot then
if not t.dot then t.dot=Drawing.new("Circle") end
local head=partOf(ch,"Head")
local hx,hy,hv=w2s(head.Position)
t.dot.Position=Vector2.new(hx,hy)
t.dot.Radius=4; t.dot.Thickness=1; t.dot.Color=col; t.dot.Filled=true
t.dot.Visible=hv
end

if cfg.spline then
if not t.spline then t.spline=Drawing.new("Line") end
t.spline.From=Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y)
t.spline.To=Vector2.new((minx+maxx)/2,maxy)
t.spline.Color=col; t.spline.Thickness=cfg.thickness; t.spline.Visible=true
end
end

RunService.RenderStepped:Connect(function()
if not running then return end
local okk,e=pcall(function()
Camera=Workspace.CurrentCamera
STAT.targets=0; STAT.bill=0; STAT.box=0
local active={}
for _,pl in ipairs(Players:GetPlayers()) do
active[pl]=true
if pl~=LP then STAT.targets=STAT.targets+1 end
if cfg.esp then drawESP(pl) end
end
for pl,t in pairs(pool) do
if not active[pl] then destroyEntry(t); pool[pl]=nil end
end
if not cfg.esp and next(pool) then clearESP() end
end)
if not okk then STAT.err=tostring(e) end
end)

-- ============================== MOEDA
local coinHL={}
local lastCollect=0

local function isCoin(o)
if not o:IsA("BasePart") then return false end
local n=o.Name:lower()
return (n:find("coin",1,true)~=nil) or (n:find("cash",1,true)~=nil)
end

local function clearCoins()
for o,hl in pairs(coinHL) do if hl and hl.Parent then hl:Destroy() end coinHL[o]=nil end
end

task.spawn(function()
while running do
pcall(function()
local ch=LP.Character
local root=ch and (ch:FindFirstChild("HumanoidRootPart") or partOf(ch,"Torso"))
local seen={}
local nearest,nearD=nil,math.huge
for _,o in ipairs(Workspace:GetDescendants()) do
if isCoin(o) then
seen[o]=true
if cfg.coin_esp then
local hl=coinHL[o]
if not hl or hl.Parent~=o then
if hl then hl:Destroy() end
hl=Instance.new("Highlight")
hl.FillColor=Color3.fromRGB(255,215,0)
hl.OutlineColor=Color3.fromRGB(255,240,160)
hl.FillTransparency=0.3
hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent=o
coinHL[o]=hl
end
end
if root and cfg.autocollect then
local d=(o.Position-root.Position).Magnitude
if d<nearD then nearest,nearD=o,d end
end
end
end
for o,hl in pairs(coinHL) do
if not seen[o] then
if hl and hl.Parent then hl:Destroy() end
coinHL[o]=nil
end
end
if nearest and nearD<=cfg.coinradius and root and os.clock()-lastCollect>cfg.collect_delay then
lastCollect=os.clock()
local hum=ch:FindFirstChildOfClass("Humanoid")
ch:PivotTo(CFrame.new(nearest.Position+Vector3.new(0,2.5,0)))
if firetouchinterest then
pcall(firetouchinterest,nearest,root,0)
pcall(firetouchinterest,nearest,root,1)
end
end
end)
task.wait(cfg.autocollect and 0.15 or 0.4)
end
end)

-- ============================== PAGINA MOV
local pgM=newPage("MOV")
section(pgM,"VOO")
toggle(pgM,"Voar","fly")
slider(pgM,"Velocidade do voo","flyspeed",10,300,5)
local flyRow=Instance.new("Frame")
flyRow.Size=UDim2.new(1,0,0,34)
flyRow.BackgroundTransparency=1
flyRow.Parent=pgM
local upB=Instance.new("TextButton")
upB.Size=UDim2.new(0.48,0,1,0)
upB.BackgroundColor3=Color3.fromRGB(40,60,90)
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
dnB.BackgroundColor3=Color3.fromRGB(40,60,90)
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

section(pgM,"CHAO")
toggle(pgM,"Noclip (atravessar)","noclip")
toggle(pgM,"Ghost (transparente)","ghost")
toggle(pgM,"Pulo infinito","infjump")
slider(pgM,"WalkSpeed","walkspeed",16,200,4)
slider(pgM,"JumpPower","jumppower",50,300,10)

section(pgM,"TELEPORTE")
local tpList=Instance.new("Frame")
tpList.Size=UDim2.new(1,0,0,10)
tpList.BackgroundTransparency=1
tpList.Parent=pgM
local tpLay=Instance.new("UIListLayout")
tpLay.Padding=UDim.new(0,4)
tpLay.Parent=tpList
local function rebuildTP()
for _,c in ipairs(tpList:GetChildren()) do
if c:IsA("TextButton") then c:Destroy() end
end
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP then
local b=Instance.new("TextButton")
b.Size=UDim2.new(1,0,0,30)
b.BackgroundColor3=Color3.fromRGB(34,38,48)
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
end
task.spawn(function()
while running do
pcall(rebuildTP)
task.wait(4)
end
end)

-- ============================== PAGINA COMBAT
local pgC=newPage("COMBAT")
section(pgC,"PERIGO")
toggle(pgC,"Revelar assassino","reveal",function(on)
log("revelar: "..tostring(on))
end)
slider(pgC,"Raio de fuga","escape_radius",10,200,5)
toggle(pgC,"Fugir do assassino","escape",function(on)
log("fuga automatica: "..tostring(on))
end)
section(pgC,"ARMA")
toggle(pgC,"Auto equipar (knife/gun)","autoequip")
toggle(pgC,"Auto golpe (perto)","autoswing")
section(pgC,"INFO")
local roleBox=Instance.new("TextLabel")
roleBox.Size=UDim2.new(1,0,0,90)
roleBox.BackgroundColor3=Color3.fromRGB(12,13,16)
roleBox.BorderSizePixel=0
roleBox.Font=Enum.Font.Code
roleBox.TextSize=10
roleBox.TextWrapped=true
roleBox.TextColor3=THEME.text
roleBox.TextXAlignment=Enum.TextXAlignment.Left
roleBox.TextYAlignment=Enum.TextYAlignment.Top
roleBox.Text="..."
roleBox.Parent=pgC
corner(roleBox,8)

-- ============================== PAGINA FARM
local pgF=newPage("FARM")
section(pgF,"MOEDA")
toggle(pgF,"Coin ESP","coin_esp")
toggle(pgF,"Auto coletar (teleporte)","autocollect",function(on)
log("auto-coleta: "..tostring(on))
end)
slider(pgF,"Raio de coleta","coinradius",20,600,20)
button(pgF,"Coletar a mais proxima agora",function()
local ch,root=myChar()
if not ch or not root then return end
local best,bd=nil,math.huge
for _,o in ipairs(Workspace:GetDescendants()) do
if isCoin(o) then
local d=(o.Position-root.Position).Magnitude
if d<bd then best,bd=o,d end
end
end
if best then
ch:PivotTo(CFrame.new(best.Position+Vector3.new(0,2.5,0)))
log(string.format("coletando em %d studs",math.floor(bd)))
else
log("nenhuma moeda no mapa")
end
end,Color3.fromRGB(54,72,44))
section(pgF,"INFO")
local farmBox=Instance.new("TextLabel")
farmBox.Size=UDim2.new(1,0,0,70)
farmBox.BackgroundColor3=Color3.fromRGB(12,13,16)
farmBox.BorderSizePixel=0
farmBox.Font=Enum.Font.Code
farmBox.TextSize=10
farmBox.TextWrapped=true
farmBox.TextColor3=THEME.text
farmBox.TextXAlignment=Enum.TextXAlignment.Left
farmBox.TextYAlignment=Enum.TextYAlignment.Top
farmBox.Text="..."
farmBox.Parent=pgF
corner(farmBox,8)

-- ============================== PAGINA PLAYER
local pgP=newPage("PLAYER")
section(pgP,"SERVIDOR")
local playerList=Instance.new("Frame")
playerList.Size=UDim2.new(1,0,0,10)
playerList.BackgroundTransparency=1
playerList.Parent=pgP
local plLay=Instance.new("UIListLayout")
plLay.Padding=UDim.new(0,4)
plLay.Parent=playerList

local function roleLine(pl)
local tools=toolsOf(pl)
local tstr=(#tools>0) and table.concat(tools,",") or "sem tool"
return string.format("%s [%s] %s",pl.Name,getRole(pl),tstr)
end

local function rebuildPlayers()
for _,c in ipairs(playerList:GetChildren()) do
if c:IsA("TextLabel") then c:Destroy() end
end
for _,pl in ipairs(Players:GetPlayers()) do
local l=Instance.new("TextLabel")
l.Size=UDim2.new(1,0,0,26)
l.BackgroundColor3=Color3.fromRGB(22,24,30)
l.BorderSizePixel=0
l.Font=Enum.Font.Code
l.TextSize=10
l.TextXAlignment=Enum.TextXAlignment.Left
l.TextColor3=roleColor(getRole(pl))
l.Text="  "..roleLine(pl)
l.Parent=playerList
corner(l,6)
end
end
task.spawn(function()
while running do
pcall(rebuildPlayers)
task.wait(2)
end
end)
button(pgP,"Copiar lista",function()
local out={}
for _,pl in ipairs(Players:GetPlayers()) do out[#out+1]=roleLine(pl) end
local txt=table.concat(out,"\n")
if setclipboard then
pcall(setclipboard,txt)
log("lista copiada")
else
log("sem setclipboard - use a aba LOGS")
end
log("=== PLAYERS ===\n"..txt)
end)
button(pgP,"Logar lista",function()
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
end,Color3.fromRGB(40,46,60))

-- ============================== PAGINA LOGS
local pgL=newPage("LOGS")
section(pgL,"TERMINAL")
local logBox=Instance.new("TextBox")
logBox.Size=UDim2.new(1,0,0,300)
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

local function refreshLogs()
logBox.Text=table.concat(LOGS,"\n")
end

task.spawn(function()
while running do
pcall(function()
if current=="LOGS" then refreshLogs() end
end)
task.wait(0.6)
end
end)
button(pgL,"Copiar tudo",function()
refreshLogs()
if setclipboard then
pcall(setclipboard,logBox.Text)
log("logs copiados ("..#LOGS.." linhas)")
else
log("sem setclipboard: toque e segure no texto acima para selecionar")
end
end)
button(pgL,"Limpar",function()
LOGS={}
refreshLogs()
end,Color3.fromRGB(70,40,40))
button(pgL,"Refresh",function() refreshLogs() end,Color3.fromRGB(40,46,60))

-- ============================== PAGINA CONFIG
local pgS=newPage("CONFIG")
section(pgS,"VISUAL")
toggle(pgS,"Blur iOS","blur",function(on)
if blur then blur.Enabled=on and main.Visible end
end)
section(pgS,"SISTEMA")
button(pgS,"Reset ESP",function()
clearESP()
clearCoins()
log("ESP resetado")
end,Color3.fromRGB(70,50,50))
button(pgS,"Desligar tudo",function()
running=false
cfg.esp=false; cfg.fly=false; cfg.noclip=false; cfg.autocollect=false; cfg.escape=false
pcall(clearESP); pcall(clearCoins); pcall(stopFly)
pcall(function() gui:Destroy() end)
pcall(function() espGui:Destroy() end)
pcall(function() if blur then blur:Destroy() end end)
log("desligado")
end,Color3.fromRGB(120,44,44))

-- ============================== BOTAO FLUTUANTE
local float=Instance.new("TextButton")
float.Size=UDim2.fromOffset(46,46)
float.Position=UDim2.new(0,14,0.5,-23)
float.BackgroundColor3=Color3.fromRGB(26,30,38)
float.BorderSizePixel=0
float.Text="N"
float.Font=Enum.Font.GothamBlack
float.TextSize=20
float.TextColor3=THEME.accent
float.Parent=gui
corner(float,23)
local fs=Instance.new("UIStroke")
fs.Color=THEME.line; fs.Thickness=1.2; fs.Transparency=0.3; fs.Parent=float

local open=true
local function setOpen(v)
open=v
main.Visible=v
float.Text="N"
if blur then blur.Enabled=(v and cfg.blur) end
end
float.Activated:Connect(function() setOpen(not open) end)
minBtn.Activated:Connect(function() setOpen(false) end)

-- ============================== LOOPS DE UI
task.spawn(function()
while running do
pcall(function()
footer.Text=string.format("alvos:%d  bill:%d  box:%d  draw:%s  %s",
STAT.targets,STAT.bill,STAT.box,
HAS_DRAWING and "sim" or "nao",
(STAT.err~="" and ("erro:"..STAT.err:sub(1,28))) or "ok")
if current=="VISUAL" then
statL.Text=string.format("alvos: %d\nbillboard: %d\ncaixa: %d\ndrawing: %s\nerro: %s",
STAT.targets,STAT.bill,STAT.box,
HAS_DRAWING and "disponivel" or "INDISPONIVEL",
(STAT.err=="" and "nenhum") or STAT.err)
end
if current=="COMBAT" then
local lines={}
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP then lines[#lines+1]=roleLine(pl) end
end
roleBox.Text=(#lines>0) and table.concat(lines,"\n") or "sozinho no servidor"
end
if current=="FARM" then
local n=0
for _,o in ipairs(Workspace:GetDescendants()) do
if isCoin(o) then n=n+1 end
end
farmBox.Text=string.format("moedas no mapa: %d\nauto: %s\nraio: %d",
n,tostring(cfg.autocollect),cfg.coinradius)
end
end)
task.wait(0.5)
end
end)

selectTab("VISUAL")
setOpen(true)

log("Night carregado")
log("place: "..tostring(game.PlaceId))
log("drawing: "..(HAS_DRAWING and "sim" or "nao"))
log("players no server: "..#Players:GetPlayers())

end)

if not ok then
warn("[NIGHT] erro fatal: "..tostring(err))
local sg=Instance.new("ScreenGui")
pcall(function() sg.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") end)
local f=Instance.new("Frame",sg)
f.Size=UDim2.fromOffset(320,120)
f.Position=UDim2.new(0.5,-160,0.2,0)
f.BackgroundColor3=Color3.fromRGB(30,10,10)
f.BorderSizePixel=0
local l=Instance.new("TextLabel",f)
l.Size=UDim2.new(1,-16,1,-16)
l.Position=UDim2.fromOffset(8,8)
l.BackgroundTransparency=1
l.TextWrapped=true
l.Font=Enum.Font.Code
l.TextSize=11
l.TextColor3=Color3.fromRGB(255,140,140)
l.TextXAlignment=Enum.TextXAlignment.Left
l.TextYAlignment=Enum.TextYAlignment.Top
l.Text="NIGHT erro:\n"..tostring(err)
end
