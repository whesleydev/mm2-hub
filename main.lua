-- NIGHT v4 | MM2 | Android
-- loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/USER/mm2-hub@main/lunar_mm2.lua"))()

local NIGHT_VER="6.6"
print("[NIGHT] v"..NIGHT_VER.." iniciando")

local ok, err = pcall(function()

local Players   = game:GetService("Players")
local RunService= game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local Lighting  = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")

local USE_FLUENT=true
local Fluent=nil
local FLUENT_WINDOW=nil
local FLUENT_ERR=""
do
if USE_FLUENT then
print("[NIGHT] carregando fluent...")
local urls={
"https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua",
"https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Fluent.lua",
"https://raw.githubusercontent.com/dawid-scripts/Fluent/main/Fluent.lua",
}
for _,u in ipairs(urls) do
if not Fluent then
local okk,res=pcall(function()
return loadstring(game:HttpGet(u))()
end)
if okk and type(res)=="table" and res.CreateWindow then
Fluent=res
else
FLUENT_ERR=FLUENT_ERR.."| "..tostring(res):sub(1,70).." "
end
end
end
if Fluent then
local okw,werr=pcall(function()
FLUENT_WINDOW=Fluent:CreateWindow({
Title="NIGHT",
SubTitle="mm2 - mobile · v"..NIGHT_VER,
TabWidth=150,
Size=UDim2.fromOffset(
math.floor(math.min(560,(Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize.X or 800)*0.72)),
math.floor(math.min(470,(Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize.Y or 400)*0.86))),
Acrylic=false,
Theme="Dark",
MinimizeKey=Enum.KeyCode.RightControl,
Transparency=0.15,
})
end)
if not okw then
FLUENT_WINDOW=nil
FLUENT_ERR=FLUENT_ERR.."| CreateWindow: "..tostring(werr)
end
end
end
end
local FLUENT_OK=(USE_FLUENT and Fluent~=nil and FLUENT_WINDOW~=nil)

local t0=os.clock()
while not Players.LocalPlayer and os.clock()-t0<10 do task.wait(0.1) end
local LP=Players.LocalPlayer
if not LP then error("LocalPlayer nulo") end
local Camera=Workspace.CurrentCamera

local running=true
_G.NIGHT_VERSION=NIGHT_VER
local LOGS={}
local function log(msg)
local s=tostring(msg)
local t=os.date("*t")
LOGS[#LOGS+1]=string.format("%02d:%02d:%02d  %s",t.hour,t.min,t.sec,s)
if #LOGS>1200 then table.remove(LOGS,1) end
print("[NIGHT] "..s)
end
local function try(f,...)
local okk,e=pcall(f,...)
if not okk then log("erro: "..tostring(e)) end
return okk,e
end

-- ================================ TEMA
local THEME={
bg=Color3.fromRGB(11,12,15),
panel=Color3.fromRGB(19,21,26),
metalA=Color3.fromRGB(62,68,82),
metalB=Color3.fromRGB(20,22,27),
line=Color3.fromRGB(74,84,104),
accent=Color3.fromRGB(148,186,255),
text=Color3.fromRGB(232,237,247),
sub=Color3.fromRGB(136,146,166),
ok=Color3.fromRGB(118,225,152),
danger=Color3.fromRGB(255,96,96),
}

local cfg={
-- esp (cada um independente)
name=false,role=false,dist=false,hp=false,
box="none",skeleton=false,spline=false,dot=false,chams=false,reveal=false,
maxdist=1500,thickness=1,byrole=true,color=Color3.fromRGB(148,186,255),
-- mov
fly=false,flyspeed=55,noclip=false,ghost=false,infjump=false,
walkspeed=16,jumppower=50,bombjump=false,wallhop=false,
-- anti
antiafk=false,antivoid=false,antifling=false,
-- farm
coin_esp=false,autocollect=false,coinradius=400,
autofarm=false,undery=-55,travel="tp",farmsafe=true,farmradius=80,
-- combat
autoequip=false,autoswing=false,escape=false,escape_radius=45,
aim=false,autofire=false,autokill=false,fleesheriff=false,aimdist=250,killdist=16,headshot=true,
aimstyle="Cabeca",aimsmooth=50,
hitboxex=false,hitboxscale=2,hitboxparts="Cabeca",hitboxmurderer=true,
killaura=false,killaura_radius=10,reach=false,reach_size=1.5,
notifymurderer=false,flingmurderer=false,autogun=false,
follow=false,follow_target=nil,
farmhover=true,farmhide_dist=30,collect_dist=12,
pickup=false,pickup_radius=45,silent=false,autokill_onlymurderer=false,skin=false,
dumphook=false,silent_remote="",silent_remote_on=false,uiscale=0.85,autoupdate=false,
-- esp estetica
col_murderer=Color3.fromRGB(255,60,60),
col_sheriff=Color3.fromRGB(70,140,255),
col_innocent=Color3.fromRGB(90,220,130),
esp_trans=0,
boxfill=false,boxfill_alpha=80,
skel_thick=1.2,spline_thick=1.2,spline_origin="baixo",
dot_size=4,text_size=12,
cham_alpha=60,cham_outline=true,
only_murderer=false,esp_hz=0,
-- ui
blur=true,
}

-- ================================ UTIL
local function partOf(ch,n)
local p=ch:FindFirstChild(n)
if p and p:IsA("BasePart") then return p end
return nil
end

local function myChar()
local c=LP.Character
return c, c and (c:FindFirstChild("HumanoidRootPart") or partOf(c,"Torso")), c and c:FindFirstChildOfClass("Humanoid")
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
for _,n in ipairs(toolsOf(pl)) do
local l=n:lower()
if l:find("knife") then return "Murderer" end
end
for _,n in ipairs(toolsOf(pl)) do
local l=n:lower()
if l:find("gun") or l:find("revolver") or l:find("pistol") then return "Sheriff" end
end
return "Innocent"
end

local function roleColor(r)
if r=="Murderer" then return Color3.fromRGB(255,88,88) end
if r=="Sheriff" then return Color3.fromRGB(104,168,255) end
if r=="Morto" then return Color3.fromRGB(150,150,150) end
return Color3.fromRGB(118,225,152)
end

local function roleLine(pl)
local t=toolsOf(pl)
return string.format("%s [%s] %s",pl.Name,getRole(pl),(#t>0) and table.concat(t,",") or "sem tool")
end

local function isCoin(o)
if not o:IsA("BasePart") then return false end
local n=o.Name:lower()
return (n:find("coin",1,true)~=nil) or (n:find("cash",1,true)~=nil)
end

local function allCoins()
local out={}
for _,o in ipairs(Workspace:GetDescendants()) do
if isCoin(o) then out[#out+1]=o end
end
return out
end

-- ================================ ESP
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
t={bill=nil,nameL=nil,distL=nil,hpb=nil,hpf=nil,tag=nil,hl=nil,
   skel={},edges={},corners={},box=nil,boxFill=nil,dot=nil,spline=nil,
   boxAlt=nil,boxAltStroke=nil,
   nameD=nil,distD=nil,tagD=nil,hpBgD=nil,hpFgD=nil}
pool[pl]=t
end
return t
end

local R6B={{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local R15B={
{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local CORNERS={{-1,-1,-1},{1,-1,-1},{1,1,-1},{-1,1,-1},{-1,-1,1},{1,-1,1},{1,1,1},{-1,1,1}}
local EDGES={{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}
local BODY_R6={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
local BODY_R15={"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand",
"RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot",
"RightUpperLeg","RightLowerLeg","RightFoot"}

local function anyESP()
return cfg.name or cfg.role or cfg.dist or cfg.hp or cfg.chams or cfg.reveal
or cfg.box~="none" or cfg.skeleton or cfg.spline or cfg.dot
end

local function roleColor2(role)
if role=="Murderer" then return cfg.col_murderer end
if role=="Sheriff" then return cfg.col_sheriff end
return cfg.col_innocent
end

local function espColor(role)
if cfg.byrole then return roleColor2(role) end
return cfg.color
end

-- Drawing.Transparency nos executores modernos e OPACIDADE (1 = solido).
-- cfg.esp_trans e 0..100 onde 0 = solido.
local function espOp()
return 1-math.clamp((cfg.esp_trans or 0)/100,0,1)
end

local function clearDrawing(t)
for _,l in ipairs(t.skel) do pcall(function() l:Remove() end) end
t.skel={}
for _,l in ipairs(t.edges) do pcall(function() l:Remove() end) end
t.edges={}
if t.corners then
for _,l in ipairs(t.corners) do pcall(function() l:Remove() end) end
end
t.corners={}
if t.box then pcall(function() t.box:Remove() end); t.box=nil end
if t.boxFill then pcall(function() t.boxFill:Remove() end); t.boxFill=nil end
if t.dot then pcall(function() t.dot:Remove() end); t.dot=nil end
if t.spline then pcall(function() t.spline:Remove() end); t.spline=nil end
for _,k in ipairs({"nameD","distD","tagD","hpBgD","hpFgD"}) do
if t[k] then pcall(function() t[k]:Remove() end); t[k]=nil end
end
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
local list=partOf(ch,"UpperTorso") and BODY_R15 or BODY_R6
local mn,mx=nil,nil
for _,n in ipairs(list) do
local p=partOf(ch,n)
if p then
local h=p.Size/2
for _,sx in ipairs({-1,1}) do
for _,sy in ipairs({-1,1}) do
for _,sz in ipairs({-1,1}) do
local w=(p.CFrame*Vector3.new(sx*h.X,sy*h.Y,sz*h.Z)).Position
if not mn then
mn,mx=w,w
else
mn=Vector3.new(math.min(mn.X,w.X),math.min(mn.Y,w.Y),math.min(mn.Z,w.Z))
mx=Vector3.new(math.max(mx.X,w.X),math.max(mx.Y,w.Y),math.max(mx.Z,w.Z))
end
end
end
end
end
end
return mn,mx
end

local function billboardFor(t,ch)
local head=partOf(ch,"Head") or partOf(ch,"UpperTorso") or partOf(ch,"Torso")
if not head then return nil end
if t.bill and t.bill.Adornee==head then return t.bill end
if t.bill then t.bill:Destroy() end

local bb=Instance.new("BillboardGui")
bb.Name="NightESP"
bb.Adornee=head
bb.Size=UDim2.fromOffset(220,56)
bb.StudsOffsetWorldSpace=Vector3.new(0,1.7,0)
bb.AlwaysOnTop=true
bb.LightInfluence=0
bb.MaxDistance=cfg.maxdist*4
bb.ResetOnSpawn=false
bb.Parent=espGui

local nm=Instance.new("TextLabel")
nm.BackgroundTransparency=1; nm.Size=UDim2.new(1,0,0,16)
nm.Font=Enum.Font.GothamBold; nm.TextSize=12; nm.TextColor3=Color3.new(1,1,1)
nm.TextStrokeTransparency=0.35; nm.Text=""; nm.Parent=bb

local dl=Instance.new("TextLabel")
dl.BackgroundTransparency=1; dl.Size=UDim2.new(1,0,0,13); dl.Position=UDim2.fromOffset(0,16)
dl.Font=Enum.Font.Gotham; dl.TextSize=10; dl.TextColor3=Color3.fromRGB(206,214,230)
dl.TextStrokeTransparency=0.45; dl.Text=""; dl.Parent=bb

local hb=Instance.new("Frame")
hb.BorderSizePixel=0; hb.BackgroundColor3=Color3.fromRGB(16,16,20)
hb.Size=UDim2.new(0.8,0,0,4); hb.Position=UDim2.new(0.1,0,0,32)
hb.Visible=false; hb.Parent=bb
local hf=Instance.new("Frame")
hf.BorderSizePixel=0; hf.BackgroundColor3=Color3.fromRGB(118,225,152)
hf.Size=UDim2.new(1,0,1,0); hf.Parent=hb

local tg=Instance.new("TextLabel")
tg.BackgroundTransparency=1; tg.Size=UDim2.new(1,0,0,13); tg.Position=UDim2.fromOffset(0,38)
tg.Font=Enum.Font.GothamBold; tg.TextSize=10; tg.TextColor3=Color3.fromRGB(255,110,110)
tg.TextStrokeTransparency=0.3; tg.Text=""; tg.Parent=bb

local bx=Instance.new("Frame")
bx.BackgroundTransparency=1
bx.BorderSizePixel=0
bx.Size=UDim2.fromOffset(46,54)
bx.Position=UDim2.new(0.5,-23,0,0)
bx.Visible=false
bx.Parent=bb
local bs=Instance.new("UIStroke")
bs.Transparency=0
bs.Thickness=1.5
bs.Parent=bx
t.boxAlt=bx; t.boxAltStroke=bs

t.bill=bb; t.nameL=nm; t.distL=dl; t.hpb=hb; t.hpf=hf; t.tag=tg
return bb
end

local function dText(t,key,font)
if not t[key] then
t[key]=Drawing.new("Text")
t[key].Font=font or 2
t[key].Center=true
t[key].Outline=true
t[key].OutlineColor=Color3.new(0,0,0)
end
return t[key]
end

local function drawTextESP(t,ch,pl,role,col,op,dist,hum,hunted)
local head=partOf(ch,"Head") or partOf(ch,"UpperTorso") or partOf(ch,"Torso")
if not head then return end
local top=head.Position+Vector3.new(0,head.Size.Y*0.5+0.55,0)
local hx,hy,hv=w2s(top)
if not hv then
for _,k in ipairs({"nameD","distD","tagD","hpBgD","hpFgD"}) do
if t[k] then t[k].Visible=false end
end
return
end
local size=cfg.text_size or 12
local y=hy

if hunted then
local tg=dText(t,"tagD",2)
tg.Text="PERIGO"
tg.Size=size
tg.Color=cfg.col_murderer
tg.Position=Vector2.new(hx,y)
tg.Transparency=op
tg.ZIndex=5
tg.Visible=true
y=y+size+2
elseif t.tagD then t.tagD.Visible=false end

local showName=(cfg.name or cfg.role or hunted)
if showName then
local nm=dText(t,"nameD",2)
if hunted then nm.Text=pl.Name.." ASSASSINO"
elseif cfg.name and cfg.role then nm.Text=pl.Name.." ["..role.."]"
elseif cfg.name then nm.Text=pl.Name
elseif cfg.role then nm.Text=role
else nm.Text=pl.Name.." ASSASSINO" end
nm.Size=size
nm.Color=col
nm.Position=Vector2.new(hx,y)
nm.Transparency=op
nm.ZIndex=4
nm.Visible=true
y=y+size+2
elseif t.nameD then t.nameD.Visible=false end

if cfg.dist then
local dl=dText(t,"distD",1)
dl.Text=string.format("%dm",math.floor(dist/3))
dl.Size=math.max(8,size-2)
dl.Color=Color3.fromRGB(225,232,245)
dl.Position=Vector2.new(hx,y)
dl.Transparency=op
dl.ZIndex=4
dl.Visible=true
y=y+size
elseif t.distD then t.distD.Visible=false end

if cfg.hp then
local f=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
if not t.hpBgD then t.hpBgD=Drawing.new("Square"); t.hpBgD.Filled=true end
if not t.hpFgD then t.hpFgD=Drawing.new("Square"); t.hpFgD.Filled=true end
local bw=46
t.hpBgD.Size=Vector2.new(bw,4)
t.hpBgD.Position=Vector2.new(hx-bw/2,y)
t.hpBgD.Color=Color3.fromRGB(12,14,18)
t.hpBgD.Transparency=math.min(1,op*0.85)
t.hpBgD.ZIndex=3
t.hpBgD.Visible=true
t.hpFgD.Size=Vector2.new(math.max(1,bw*f),4)
t.hpFgD.Position=Vector2.new(hx-bw/2,y)
t.hpFgD.Color=Color3.fromRGB(255*(1-f),255*f,80)
t.hpFgD.Transparency=op
t.hpFgD.ZIndex=4
t.hpFgD.Visible=true
else
if t.hpBgD then t.hpBgD.Visible=false end
if t.hpFgD then t.hpFgD.Visible=false end
end
end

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
if cfg.only_murderer and role~="Murderer" and not hunted then
if t.bill then t.bill.Enabled=false end
if t.hl then t.hl.Enabled=false end
clearDrawing(t)
return
end
local showBill = cfg.name or cfg.role or cfg.dist or cfg.hp or hunted

if dist>cfg.maxdist and not hunted then
if t.bill then t.bill.Enabled=false end
if t.hl then t.hl.Enabled=false end
clearDrawing(t)
return
end

local col = hunted and cfg.col_murderer or espColor(role)
local op = espOp()

if HAS_DRAWING then
if t.bill then t.bill.Enabled=false end
if showBill then
drawTextESP(t,ch,pl,role,col,op,dist,hum,hunted)
else
for _,k in ipairs({"nameD","distD","tagD","hpBgD","hpFgD"}) do
if t[k] then t[k].Visible=false end
end
end
elseif showBill then
local bb=billboardFor(t,ch)
if bb then
bb.Enabled=true
bb.MaxDistance=cfg.maxdist*4
if t.nameL then
t.nameL.Visible=(cfg.name or cfg.role or hunted)
t.nameL.TextSize=cfg.text_size or 12
if hunted then
t.nameL.Text=pl.Name.."  ASSASSINO"
elseif cfg.name and cfg.role then
t.nameL.Text=pl.Name.." ["..role.."]"
elseif cfg.name then
t.nameL.Text=pl.Name
elseif cfg.role then
t.nameL.Text=role
else
t.nameL.Text=pl.Name.."  ASSASSINO"
end
t.nameL.TextColor3=col
t.nameL.TextTransparency=tr
t.nameL.TextStrokeTransparency=math.min(1,tr+0.3)
end
if t.distL then
t.distL.Visible=cfg.dist
t.distL.TextSize=math.max(8,(cfg.text_size or 12)-2)
t.distL.Text=string.format("%dm",math.floor(dist/3))
t.distL.TextTransparency=tr
end
if t.hpb then
t.hpb.Visible=cfg.hp
local f=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
t.hpf.Size=UDim2.new(f,0,1,0)
t.hpf.BackgroundColor3=Color3.fromRGB(255*(1-f),255*f,80)
t.hpb.BackgroundTransparency=math.min(1,tr+0.25)
end
if t.tag then t.tag.Text=hunted and "PERIGO" or "" end
STAT.bill=STAT.bill+1
end
elseif t.bill then
t.bill.Enabled=false
end

if cfg.chams or hunted then
if not t.hl or t.hl.Parent~=ch then
if t.hl then t.hl:Destroy() end
t.hl=Instance.new("Highlight")
t.hl.Parent=ch
t.hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
end
t.hl.FillColor=col; t.hl.OutlineColor=col
t.hl.FillTransparency=math.clamp((cfg.cham_alpha or 60)/100,0,1)
t.hl.OutlineTransparency=cfg.cham_outline and 0 or 1
t.hl.Enabled=true
elseif t.hl then
t.hl.Enabled=false
end

if t.boxAlt and HAS_DRAWING then t.boxAlt.Visible=false end
if not HAS_DRAWING then
if t.boxAlt then
local wantBox=(cfg.box~="none" or hunted)
if wantBox and showBill and t.bill then
t.boxAlt.Visible=true
t.boxAltStroke.Color=col
t.boxAltStroke.Transparency=math.min(1,1-op)
t.boxAltStroke.Thickness=math.max(cfg.thickness,1)
else
t.boxAlt.Visible=false
end
end
return
end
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

if cfg.boxfill then
if not t.boxFill then t.boxFill=Drawing.new("Square") end
t.boxFill.Position=Vector2.new(minx,miny)
t.boxFill.Size=Vector2.new(W,H)
t.boxFill.Color=col
t.boxFill.Filled=true
t.boxFill.Transparency=math.clamp(1-(cfg.boxfill_alpha or 80)/100,0,1)*op
t.boxFill.Thickness=0
t.boxFill.ZIndex=1
t.boxFill.Visible=true
elseif t.boxFill then
t.boxFill.Visible=false
end

if cfg.box~="none" or hunted then
if not t.box then t.box=Drawing.new("Square") end
t.box.Position=Vector2.new(minx,miny)
t.box.Size=Vector2.new(W,H)
t.box.Color=col
t.box.Thickness=hunted and 3 or cfg.thickness
t.box.Transparency=op
t.box.Filled=false
t.box.ZIndex=3
if t.corners then
for _,l in ipairs(t.corners) do l.Visible=false end
end
if cfg.box=="cantos" and not hunted then
t.box.Visible=false
local L=math.clamp(math.min(W,H)*0.25,6,40)
local segs={
{minx,miny,minx+L,miny},{minx,miny,minx,miny+L},
{maxx,miny,maxx-L,miny},{maxx,miny,maxx,miny+L},
{minx,maxy,minx+L,maxy},{minx,maxy,minx,maxy-L},
{maxx,maxy,maxx-L,maxy},{maxx,maxy,maxx,maxy-L},
}
if not t.corners then t.corners={} end
for i,s in ipairs(segs) do
if not t.corners[i] then t.corners[i]=Drawing.new("Line") end
local l=t.corners[i]
l.From=Vector2.new(s[1],s[2]); l.To=Vector2.new(s[3],s[4])
l.Color=col; l.Thickness=cfg.thickness; l.Transparency=op; l.ZIndex=3; l.Visible=true
end
else
t.box.Visible=true
end
STAT.box=STAT.box+1
end

if cfg.box=="3d" then
for i,e in ipairs(EDGES) do
if not t.edges[i] then t.edges[i]=Drawing.new("Line") end
local a,b=pt[e[1]],pt[e[2]]
local l=t.edges[i]
if a.on and b.on then
l.From=Vector2.new(a.x,a.y); l.To=Vector2.new(b.x,b.y)
l.Color=col; l.Thickness=cfg.thickness; l.Transparency=op; l.ZIndex=3; l.Visible=true
else
l.Visible=false
end
end
else
for _,l in ipairs(t.edges) do l.Visible=false end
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
l.Color=col; l.Thickness=cfg.skel_thick or cfg.thickness
l.Transparency=op; l.ZIndex=2; l.Visible=true
else l.Visible=false end
else l.Visible=false end
end
else
for _,l in ipairs(t.skel) do l.Visible=false end
end

if cfg.dot then
if not t.dot then t.dot=Drawing.new("Circle") end
local head=partOf(ch,"Head")
local hx,hy,hv=w2s(head.Position)
t.dot.Position=Vector2.new(hx,hy)
t.dot.Radius=cfg.dot_size or 4
t.dot.Thickness=1; t.dot.Color=col; t.dot.ZIndex=4
t.dot.Transparency=op; t.dot.Filled=true; t.dot.Visible=hv
elseif t.dot then
t.dot.Visible=false
end

if cfg.spline then
if not t.spline then t.spline=Drawing.new("Line") end
local sx,sy=Camera.ViewportSize.X/2,Camera.ViewportSize.Y
if cfg.spline_origin=="centro" then sy=Camera.ViewportSize.Y/2
elseif cfg.spline_origin=="topo" then sy=0 end
t.spline.From=Vector2.new(sx,sy)
t.spline.To=Vector2.new((minx+maxx)/2,maxy)
t.spline.Color=col; t.spline.Thickness=cfg.spline_thick or cfg.thickness
t.spline.Transparency=op; t.spline.ZIndex=2; t.spline.Visible=true
elseif t.spline then
t.spline.Visible=false
end
end

local espAcc=0
RunService.RenderStepped:Connect(function(dt)
if not running then return end
espAcc=espAcc+(dt or 0)
local hz=cfg.esp_hz or 0
if hz>0 and espAcc<1/hz then return end
espAcc=0
local okk,e=pcall(function()
Camera=Workspace.CurrentCamera
STAT.targets=0; STAT.bill=0; STAT.box=0
if not anyESP() then
if next(pool)~=nil then clearESP() end
return
end
local active={}
for _,pl in ipairs(Players:GetPlayers()) do
active[pl]=true
if pl~=LP then STAT.targets=STAT.targets+1 end
drawESP(pl)
end
for pl,t in pairs(pool) do
if not active[pl] then destroyEntry(t); pool[pl]=nil end
end
end)
if not okk then STAT.err=tostring(e) end
end)
-- ================================ MOVIMENTO
local flyBV=nil
local flyUp,flyDown=false,false

local function stopFly()
if flyBV then flyBV:Destroy(); flyBV=nil end
local _,_,hum=myChar()
if hum then
hum.PlatformStand=false
hum.AutoRotate=true
end
flyUp=false
flyDown=false
end

local function startFly()
local _,root,hum=myChar()
if not root then return end
if flyBV then flyBV:Destroy() end
if hum then hum.PlatformStand=true end
flyBV=Instance.new("BodyVelocity")
flyBV.MaxForce=Vector3.new(1e6,1e6,1e6)
flyBV.P=8000
flyBV.Velocity=Vector3.zero
flyBV.Parent=root
end

-- bomb jump: pula de novo no instante que encosta no chao
local function hookBombJump(hum)
if not hum then return end
hum.StateChanged:Connect(function(_,new)
if not running then return end
if cfg.bombjump and new==Enum.HumanoidStateType.Landed then
task.wait(0.02)
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end
end)
end

LP.CharacterAdded:Connect(function(ch)
local hum=ch:WaitForChild("Humanoid",10)
if hum then hookBombJump(hum) end
end)
do
local ch,_,hum=myChar()
if hum then hookBombJump(hum) end
end

-- wallhop: impulso vertical + horizontal quando pula encostado na parede
local function wallCheck()
local ch,root,hum=myChar()
if not ch or not root or not hum then return false end
if hum.FloorMaterial~=Enum.Material.Air then return false end
local params=RaycastParams.new()
params.FilterDescendantsInstances={ch}
params.FilterType=Enum.RaycastFilterType.Exclude
for _,dir in ipairs({root.CFrame.LookVector,-root.CFrame.LookVector,root.CFrame.RightVector,-root.CFrame.RightVector}) do
local hit=Workspace:Raycast(root.Position,dir*4,params)
if hit and hit.Instance and hit.Instance:IsA("BasePart") then
return true
end
end
return false
end

UIS.JumpRequest:Connect(function()
if not running then return end
local ch,root,hum=myChar()
if not hum then return end
if cfg.infjump then
hum:ChangeState(Enum.HumanoidStateType.Jumping)
end
if cfg.wallhop and root and wallCheck() then
local v=root.AssemblyLinearVelocity
root.AssemblyLinearVelocity=Vector3.new(v.X*0.5,math.max(v.Y,55),v.Z*0.5)
log("wallhop")
end
end)

task.spawn(function()
while running do
pcall(function()
local ch,root,hum=myChar()
if flyBV and (not cfg.fly or not root) then stopFly() end
if cfg.fly and root and hum then
if not flyBV then startFly() end
hum.AutoRotate=true
hum.WalkSpeed=0
local cam=Workspace.CurrentCamera
local look=cam.CFrame.LookVector
local move=Vector3.new(look.X,0,look.Z)
if move.Magnitude>0.01 then move=move.Unit else move=Vector3.zero end
local v=move*cfg.flyspeed
if flyUp then v=v+Vector3.yAxis*cfg.flyspeed end
if flyDown then v=v-Vector3.yAxis*cfg.flyspeed end
flyBV.Velocity=flyBV.Velocity:Lerp(v,0.4)
elseif hum and not cfg.fly and hum.PlatformStand then
hum.PlatformStand=false
hum.AutoRotate=true
hum.WalkSpeed=cfg.walkspeed
end
if hum and not cfg.fly then
hum.WalkSpeed=cfg.walkspeed
hum.UseJumpPower=true
hum.JumpPower=cfg.jumppower
end
if cfg.noclip and ch then
for _,p in ipairs(ch:GetDescendants()) do
if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end
end
end
if ch and cfg.ghost then
for _,p in ipairs(ch:GetDescendants()) do
if p:IsA("BasePart") then p.LocalTransparencyModifier=0.7 end
end
end
end)
task.wait(0.07)
end
end)

-- ================================ ANTI
local lastSafe=nil
local lastAFK=0

task.spawn(function()
while running do
pcall(function()
local ch,root,hum=myChar()
if root and hum then
-- anti void
if cfg.antivoid then
if hum.FloorMaterial~=Enum.Material.Air and root.Position.Y>-30 then
lastSafe=root.Position
end
if root.Position.Y < (cfg.undery-10) and lastSafe then
ch:PivotTo(CFrame.new(lastSafe+Vector3.new(0,4,0)))
log("anti-void: resgatado")
end
end
-- anti fling
if cfg.antifling then
local v=root.AssemblyLinearVelocity
if v.Magnitude>600 then
root.AssemblyLinearVelocity=Vector3.zero
root.AssemblyAngularVelocity=Vector3.zero
log("anti-fling: velocidade zerada")
end
end
end
-- anti afk
if cfg.antiafk and os.clock()-lastAFK>55 then
lastAFK=os.clock()
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
pcall(function() UIS:SendKeyEvent(true,Enum.KeyCode.Space,false,game) end)
end
end)
task.wait(0.5)
end
end)

LP.Idled:Connect(function()
if cfg.antiafk then
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
end
end)

-- ================================ COMBATE
task.spawn(function()
while running do
pcall(function()
local ch,root=myChar()
if not ch or not root then return end

if cfg.autoequip then
local bp=LP:FindFirstChild("Backpack")
if bp then
for _,t in ipairs(bp:GetChildren()) do
if t:IsA("Tool") then
local n=t.Name:lower()
if n:find("knife") or n:find("gun") or n:find("revolver") then
t.Parent=ch
log("equipou "..t.Name)
break
end
end
end
end
end

if cfg.autoswing then
local tool=nil
for _,t in ipairs(ch:GetChildren()) do
if t:IsA("Tool") then tool=t break end
end
if tool then
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character then
local bad=pl.Character:FindFirstChild("HumanoidRootPart")
if bad and getRole(pl)=="Murderer" and (bad.Position-root.Position).Magnitude<12 then
pcall(function() tool:Activate() end)
end
end
end
end
end

if cfg.escape then
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character then
local bad=pl.Character:FindFirstChild("HumanoidRootPart")
if bad and getRole(pl)=="Murderer" then
local d=(bad.Position-root.Position).Magnitude
if d<cfg.escape_radius then
local away=root.Position-bad.Position
away=Vector3.new(away.X,0,away.Z)
if away.Magnitude<0.5 then away=Vector3.new(1,0,1) end
away=away.Unit
ch:PivotTo(CFrame.new(root.Position+away*55+Vector3.new(0,5,0)))
log(string.format("fuga: assassino a %d",math.floor(d)))
end
end
end
end
end
end)
task.wait(0.3)
end
end)

-- ================================ ROLE (sheriff / assassino)
local lastFire=0

local function equippedTool(ch)
if not ch then return nil end
for _,t in ipairs(ch:GetChildren()) do
if t:IsA("Tool") then return t end
end
return nil
end

local function pickTarget(me)
local ch,root=myChar()
if not ch or not root then return nil end
local want
if me=="Murderer" then want="Innocent"
elseif me=="Sheriff" then want="Murderer"
else want="Murderer" end
local best,bt,bd=nil,nil,math.huge
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character then
local hr=pl.Character:FindFirstChild("HumanoidRootPart")
local r=getRole(pl)
local okr=(r==want) or (me=="Murderer" and r=="Sheriff")
if hr and okr then
local d=(hr.Position-root.Position).Magnitude
if d<bd then best,bt,bd=pl,hr.Position,d end
end
end
end
return best,bt,bd
end

task.spawn(function()
while running do
pcall(function()
local ch,root=myChar()
if not ch or not root then return end
local me=getRole(LP)
local cam=Workspace.CurrentCamera
local target,tpos,tdist=pickTarget(me)

if target and tpos then
local style=cfg.aimstyle or "Cabeca"
if cfg.headshot==false and style=="Cabeca" then style="Corpo" end
local tch=target.Character
local head=tch and partOf(tch,"Head")
local torso=tch and (partOf(tch,"UpperTorso") or partOf(tch,"Torso"))
local aimPos=tpos
if style=="Corpo" then
if torso then aimPos=torso.Position end
elseif style=="Auto" then
if tdist<=cfg.aimdist*0.5 and head then
aimPos=head.Position
elseif torso then
aimPos=torso.Position
end
else
if head then aimPos=head.Position end
end
local lerpAmt=0.5
if style=="Insta" then lerpAmt=1
elseif style=="Suave" then lerpAmt=math.clamp((cfg.aimsmooth or 50)/100,0.1,0.9) end
if tdist<=cfg.aimdist then LASTAIM=aimPos end
if cfg.aim and tdist<=cfg.aimdist then
local want=CFrame.new(cam.CFrame.Position,aimPos)
cam.CFrame=cam.CFrame:Lerp(want,lerpAmt)
end
if cfg.autofire and tdist<=cfg.aimdist then
local tool=equippedTool(ch)
if tool and os.clock()-lastFire>0.5 then
lastFire=os.clock()
if cfg.silent then
local oldCam=cam.CFrame
cam.CFrame=CFrame.new(cam.CFrame.Position,aimPos)
pcall(function() tool:Activate() end)
task.delay(0.07,function()
pcall(function() cam.CFrame=oldCam end)
end)
else
pcall(function() tool:Activate() end)
end
end
end
if cfg.autokill and tdist<=cfg.killdist and ((not cfg.autokill_onlymurderer) or getRole(target)=="Murderer") then
local tool=equippedTool(ch)
ch:PivotTo(CFrame.new(tpos+Vector3.new(0,2,0)))
if cfg.aim then
local want=CFrame.new(cam.CFrame.Position,aimPos)
cam.CFrame=cam.CFrame:Lerp(want,0.8)
end
if tool then pcall(function() tool:Activate() end) end
end
end

if cfg.fleesheriff and me=="Murderer" then
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character and getRole(pl)=="Sheriff" then
local hr=pl.Character:FindFirstChild("HumanoidRootPart")
if hr then
local d=(hr.Position-root.Position).Magnitude
if d<cfg.escape_radius then
local away=root.Position-hr.Position
away=Vector3.new(away.X,0,away.Z)
if away.Magnitude<0.5 then away=Vector3.new(1,0,1) end
ch:PivotTo(CFrame.new(root.Position+away.Unit*60+Vector3.new(0,5,0)))
log("fuga do xerife: "..math.floor(d))
end
end
end
end
end
end)
task.wait(0.06)
end
end)

-- ================================ CONFIG SAVE/LOAD
local CFG_FILE="night_cfg.txt"
local function encVal(v)
if type(v)=="string" then return '"'..v:gsub('"','')..'"' end
if type(v)=="boolean" or type(v)=="number" then return tostring(v) end
return "nil"
end

local function saveCfg()
if not writefile then log("sem writefile") return false end
local out={}
for k,v in pairs(cfg) do
if type(v)=="string" or type(v)=="boolean" or type(v)=="number" then
out[#out+1]=k.."="..encVal(v)
end
end
table.sort(out)
local ok=pcall(writefile,CFG_FILE,table.concat(out,"\n"))
log(ok and ("config salva ("..#out..")") or "falha ao salvar")
return ok
end

local function loadCfg()
if not (readfile and isfile and isfile(CFG_FILE)) then log("sem config salva") return false end
local ok,data=pcall(readfile,CFG_FILE)
if not ok or not data then log("falha ao ler") return false end
local n=0
for line in data:gmatch("[^\n]+") do
local k,v=line:match("^([%w_]+)=(.*)$")
if k and cfg[k]~=nil then
if v=="true" then cfg[k]=true
elseif v=="false" then cfg[k]=false
elseif tonumber(v) then cfg[k]=tonumber(v)
else cfg[k]=v:gsub('^"',''):gsub('"$','') end
n=n+1
end
end
log("config carregada ("..n..")")
return true
end

-- ================================ WATCHDOG DE MOVIMENTO
local function unlockChar()
local ch,root,hum=myChar()
if not ch then return false end
pcall(function() if hum then
hum.PlatformStand=false
hum.WalkSpeed=cfg.walkspeed
hum.JumpPower=cfg.jumppower
hum.JumpHeight=7.2
hum.Sit=false
end end)
pcall(function() if root then
root.Anchored=false
end end)
log("personagem destravado")
return true
end

task.spawn(function()
while running do
pcall(function()
if cfg.fly or cfg.autofarm then return end
local ch,root,hum=myChar()
if hum then
if hum.PlatformStand then hum.PlatformStand=false end
if hum.WalkSpeed<1 then hum.WalkSpeed=cfg.walkspeed end
end
if root and root.Anchored then root.Anchored=false end
end)
task.wait(1)
end
end)

-- ================================ UPDATE (auto reload)
local VERSION="6.6"
local REMOTE_URL="https://raw.githubusercontent.com/whesleydev/mm2-hub/main/main.lua"
local pendingUpdate=nil

local function fetchRemote()
local sep=string.find(REMOTE_URL,"?") and "&" or "?"
local ok,body=pcall(function() return game:HttpGet(REMOTE_URL..sep.."t="..tostring(os.time())) end)
if not ok or type(body)~="string" or #body<2000 then
return nil,tostring(body)
end
return body
end

local function remoteVersion(body)
return body:match('local VERSION="([^"]+)"')
end

local function toast(txt,color)
pcall(function()
local sg=NIGHT_GUI or espGui
if not sg then return end
local l=Instance.new("TextLabel")
l.Size=UDim2.new(1,-24,0,38)
l.Position=UDim2.new(0,12,0,60)
l.BackgroundColor3=color or Color3.fromRGB(26,30,38)
l.BackgroundTransparency=0.05
l.BorderSizePixel=0
l.Font=Enum.Font.Code
l.TextSize=11
l.TextWrapped=true
l.TextColor3=Color3.new(1,1,1)
l.Text="  "..txt
l.TextXAlignment=Enum.TextXAlignment.Left
l.Parent=sg
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=l
task.delay(6,function() if l then l:Destroy() end end)
end)
end

local function hardUnload()
running=false
pcall(function() if clearESP then clearESP() end end)
pcall(function() if clearCoins then clearCoins() end end)
pcall(function() if stopFly then stopFly() end end)
pcall(function() if unlockChar then unlockChar() end end)
pcall(function() if espGui then espGui:Destroy() end end)
pcall(function() if NIGHT_GUI then NIGHT_GUI:Destroy() end end)
pcall(function() if FLUENT_WINDOW then FLUENT_WINDOW:Destroy() end end)
pcall(function()
local b=Lighting:FindFirstChild("NightBlur")
if b then b:Destroy() end
end)
log("update: recursos antigos encerrados")
end

local function checkUpdate(quiet)
local body,err=fetchRemote()
if not body then
if not quiet then log("update: falha ao buscar ("..tostring(err)..")") toast("update: falha ao buscar",Color3.fromRGB(60,26,26)) end
return nil
end
local rv=remoteVersion(body)
log("versao local: "..VERSION.." | remota: "..tostring(rv))
if rv and rv~=VERSION then
pendingUpdate=body
if not quiet then
log("update disponivel: "..rv)
toast("nova versao "..rv.." disponivel - Config > Atualizar agora",Color3.fromRGB(30,58,40))
end
return rv
end
pendingUpdate=nil
if not quiet then log("sem atualizacao (ja na "..VERSION..")") toast("ja esta atualizado ("..VERSION..")") end
return nil
end

local function applyUpdate()
local body=pendingUpdate or fetchRemote()
if not body then log("update: nada para aplicar") return false end
log("update: aplicando...")
hardUnload()
task.wait(0.3)
local f,e=loadstring(body)
if not f then log("update: erro de compile: "..tostring(e)) return false end
local okk,err=pcall(f)
log(okk and "update: nova versao carregada" or ("update: erro ao executar: "..tostring(err)))
return okk
end
-- ================================ DUMP & SILENT HOOK
HOOK={on=false,silent=false,calls=0,installed=false}
local oldNamecall=nil

local function argStr(a)
local ty=typeof(a)
if ty=="Vector3" then return string.format("V3(%.1f,%.1f,%.1f)",a.X,a.Y,a.Z) end
if ty=="CFrame" then
local q=a.Position
return string.format("CF(%.1f,%.1f,%.1f)",q.X,q.Y,q.Z)
end
if ty=="Instance" then return a.ClassName..":"..a.Name end
if ty=="table" then local n=0 for _ in pairs(a) do n=n+1 end return "table("..n..")" end
if ty=="string" then
if #a>40 then return a:sub(1,40)..".." end
return a
end
return tostring(a)
end

_G.NIGHT_STATE={cfg=cfg,hook=HOOK,aim=function() return LASTAIM end}

local function installHook()
if HOOK.installed then return true end
if _G.NIGHT_HOOK_OK then
HOOK.installed=true
log("hook: reutilizando instancia existente")
return true
end
if not hookmetamethod or not getnamecallmethod then
log("hook: executor sem hookmetamethod")
return false
end
local ok=pcall(function()
oldNamecall=hookmetamethod(game,"__namecall",function(self,...)
local method=getnamecallmethod()
local st=_G.NIGHT_STATE
local hcfg=st and st.cfg or cfg
local hk=st and st.hook or HOOK
local aim=st and st.aim and st.aim() or LASTAIM
local okc,isRem=pcall(function() return self:IsA("RemoteEvent") end)
if method=="FireServer" and okc and isRem then
local args={...}
if hk.silent and aim and (hcfg.silent_remote=="*" or self.Name==hcfg.silent_remote) then
for i=1,#args do
local v=args[i]
if typeof(v)=="Vector3" then
args[i]=aim
elseif typeof(v)=="CFrame" then
args[i]=CFrame.lookAt(v.Position,aim)
end
end
hk.calls=hk.calls+1
end
if hk.on then
local parts={}
for i=1,#args do parts[i]=argStr(args[i]) end
log(">> "..self.Name.." ("..#args..") "..table.concat(parts,", "))
end
return oldNamecall(self,table.unpack(args))
end
return oldNamecall(self,...)
end)
end)
HOOK.installed=ok
_G.NIGHT_HOOK_OK=ok
log(ok and "hook instalado" or "hook falhou")
return ok
end

local function svcOf(n)
local ok,s=pcall(function() return game:GetService(n) end)
if not ok or typeof(s)~="Instance" then
s=game:FindFirstChild(n)
end
if typeof(s)=="Instance" then return s end
return nil
end

local function remoteList(filter)
local out={}
for _,svcName in ipairs({"ReplicatedStorage","Workspace","Players"}) do
local svc=svcOf(svcName)
if svc then
for _,d in ipairs(svc:GetDescendants()) do
if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
if filter=="" or string.find(string.lower(d.Name),string.lower(filter),1,true) then
out[#out+1]=d
end
end
end
end
end
return out
end

local function dumpRemotes(filter)
filter=filter or ""
local list=remoteList(filter)
log("=== REMOTES ("..#list..") filtro:'"..filter.."' ===")
for _,d in ipairs(list) do
log(d.ClassName.." | "..d:GetFullName())
end
if #list==0 then log("nada encontrado") end
return list
end

-- ================================ ESP DIAGNOSTICO
local function espReason(pl)
if pl==LP then return "eu" end
local ch=pl.Character
if not ch then return "sem Character" end
local hum=ch:FindFirstChildOfClass("Humanoid")
if not hum then return "sem Humanoid" end
if hum.Health<=0 then return "morto" end
local root=ch:FindFirstChild("HumanoidRootPart")
if not root then return "sem HumanoidRootPart" end
local head=partOf(ch,"Head")
if not head then return "sem Head" end
local d=(root.Position-Camera.CFrame.Position).Magnitude
if d>cfg.maxdist and not (cfg.reveal and getRole(pl)=="Murderer") then
return "longe ("..math.floor(d)..">"..cfg.maxdist..")"
end
return "ok ("..math.floor(d)..")"
end

local function espDebug()
log("=== ESP DEBUG | drawing:"..(HAS_DRAWING and "sim" or "nao").." ===")
for _,pl in ipairs(Players:GetPlayers()) do
log(pl.Name.." -> "..espReason(pl))
end
end

-- ================================ HITBOX / EXTRAS / FOLLOW
local travelToRef
local HB={orig={}}
local lastAura=0
local lastFling=0
local seenMurderer=false

local function hbParts(pl)
local t={}
local ch=pl.Character
if not ch then return t end
local mode=cfg.hitboxparts or "Cabeca"
if mode=="Cabeca" or mode=="Ambos" then
local h=partOf(ch,"Head")
if h then t[#t+1]=h end
end
if mode=="Corpo" or mode=="Ambos" then
local c=partOf(ch,"UpperTorso") or partOf(ch,"Torso")
if c then t[#t+1]=c end
end
return t
end

local function hbRestore()
for pt,sz in pairs(HB.orig) do
if pt and pt.Parent then
pcall(function() pt.Size=sz end)
end
end
HB.orig={}
end

task.spawn(function()
while running do
pcall(function()
if not cfg.hitboxex then
if next(HB.orig)~=nil then hbRestore() end
return
end
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character then
local hum=pl.Character:FindFirstChildOfClass("Humanoid")
local okRole=(not cfg.hitboxmurderer) or getRole(pl)=="Murderer"
if hum and hum.Health>0 and okRole then
for _,pt in ipairs(hbParts(pl)) do
if not HB.orig[pt] then HB.orig[pt]=pt.Size end
local want=HB.orig[pt]*cfg.hitboxscale
if (pt.Size-want).Magnitude>0.05 then
pcall(function() pt.Size=want end)
end
end
end
end
end
end)
task.wait(0.2)
end
end)

Players.PlayerRemoving:Connect(function()
task.defer(hbRestore)
end)

task.spawn(function()
while running do
pcall(function()
local ch,root=myChar()
if not ch or not root then return end
local me=getRole(LP)

if cfg.notifymurderer then
local mur=nil
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and getRole(pl)=="Murderer" then mur=pl break end
end
if mur and not seenMurderer then
seenMurderer=true
log("ASSASSINO: "..mur.Name)
pcall(function()
local s=Instance.new("Sound")
s.SoundId="rbxassetid://9118823101"
s.Volume=1
s.Parent=game:GetService("SoundService")
s:Play()
task.delay(3,function() if s then s:Destroy() end end)
end)
if Fluent then
pcall(function() Fluent:Notify({Title="PERIGO",Content="assassino: "..mur.Name,Duration=6}) end)
end
elseif not mur then
seenMurderer=false
end
end

if cfg.killaura then
local tool=equippedTool(ch)
local radius=cfg.killaura_radius*(cfg.reach and cfg.reach_size or 1)
if tool and os.clock()-lastAura>0.45 then
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character then
local hum=pl.Character:FindFirstChildOfClass("Humanoid")
local hr=pl.Character:FindFirstChild("HumanoidRootPart")
if hum and hum.Health>0 and hr and (hr.Position-root.Position).Magnitude<=radius then
lastAura=os.clock()
pcall(function() tool:Activate() end)
break
end
end
end
end
end

if cfg.flingmurderer and os.clock()-lastFling>1.2 then
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character and getRole(pl)=="Murderer" then
local hr=pl.Character:FindFirstChild("HumanoidRootPart")
if hr and (hr.Position-root.Position).Magnitude<18 then
lastFling=os.clock()
local dir=hr.Position-root.Position
if dir.Magnitude<0.5 then dir=Vector3.new(1,1,1) end
hr.AssemblyLinearVelocity=dir.Unit*80+Vector3.new(0,60,0)
log("fling -> "..pl.Name)
end
end
end
end

if cfg.autogun and not equippedTool(ch) then
local best,bd=nil,60
for _,d in ipairs(Workspace:GetDescendants()) do
if d:IsA("Tool") then
local h=d:FindFirstChildWhichIsA("BasePart",true)
if h then
local dist=(h.Position-root.Position).Magnitude
if dist<bd then best,bd=d,dist end
end
end
end
if best then
local h=best:FindFirstChildWhichIsA("BasePart",true)
local hum=ch:FindFirstChildOfClass("Humanoid")
if h and hum then
if travelToRef then travelToRef(h.Position,cfg.travel) end
pcall(function() hum:EquipTool(best) end)
log("pegou arma: "..best.Name)
end
end
end
end)
task.wait(0.15)
end
end)

task.spawn(function()
while running do
pcall(function()
if not cfg.follow then return end
local tgt=cfg.follow_target
local ch,root=myChar()
if not ch or not root then return end
if not tgt or not tgt.Parent or not tgt.Character then
cfg.follow=false
log("perseguir: alvo saiu")
return
end
local hum=tgt.Character:FindFirstChildOfClass("Humanoid")
local hr=tgt.Character:FindFirstChild("HumanoidRootPart")
if not hum or hum.Health<=0 or not hr then
cfg.follow=false
log("perseguir: alvo morreu")
return
end
local d=(hr.Position-root.Position).Magnitude
if d>8 and travelToRef then
travelToRef(hr.Position,cfg.travel)
end
end)
task.wait(0.25)
end
end)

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

-- ================================ FARM
local coinHL={}
local lastCollect=0

local function clearCoins()
for o,hl in pairs(coinHL) do
if hl and hl.Parent then hl:Destroy() end
coinHL[o]=nil
end
end

local function travelTo(pos,mode)
local ch,root,hum=myChar()
if not ch or not root or not pos then return end
mode=mode or cfg.travel or "tp"
local d=(pos-root.Position).Magnitude
if mode=="tp" then
if d>6 then
ch:PivotTo(CFrame.new(pos+Vector3.new(0,2.5,0)))
task.wait(0.06)
end
return
end
if mode=="fly" then
local hum=ch:FindFirstChildOfClass("Humanoid")
local bv=Instance.new("BodyVelocity")
bv.MaxForce=Vector3.new(1e6,1e6,1e6)
bv.P=9000
bv.Parent=root
if hum then
hum.PlatformStand=true
hum.WalkSpeed=0
end
local saved={}
for _,pp in ipairs(ch:GetDescendants()) do
if pp:IsA("BasePart") then
saved[pp]=pp.CanCollide
pp.CanCollide=false
end
end
local t0=os.clock()
local lim=math.clamp(cfg.flyspeed,20,45)
while running and (pos-root.Position).Magnitude>3 and os.clock()-t0<8 do
local dir=pos-root.Position
if dir.Magnitude>0.1 then
bv.Velocity=dir.Unit*math.min(lim,math.max(dir.Magnitude*3,8))
end
task.wait(0.04)
end
bv:Destroy()
for pp,cc in pairs(saved) do
if pp and pp.Parent then pp.CanCollide=cc end
end
if hum then
hum.PlatformStand=false
hum.WalkSpeed=cfg.walkspeed
end
return
end
if hum then
hum:MoveTo(pos)
local t0=os.clock()
while running and (pos-root.Position).Magnitude>6 and os.clock()-t0<6 do
task.wait(0.1)
end
end
end

travelToRef=travelTo

local function collectAt(part)
local ch,root=myChar()
if not ch or not root or not part then return end
travelTo(part.Position,cfg.travel)
if firetouchinterest then
pcall(firetouchinterest,part,root,0)
pcall(firetouchinterest,part,root,1)
end
end

local function goUnder(y)
local ch,root=myChar()
if not ch then return end
local x,z=0,0
if root then
x,z=root.Position.X,root.Position.Z
end
ch:PivotTo(CFrame.new(Vector3.new(x,(y or cfg.undery),z)))
end

-- ciclo do auto farm: subsolo -> espera moeda -> coleta tudo -> volta
task.spawn(function()
local state="idle"
while running do
pcall(function()
if not cfg.autofarm then
if state~="idle" then state="idle" end
return
end
local safe=true
if cfg.farmsafe then
local ch2,root2=myChar()
if root2 then
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP and pl.Character and getRole(pl)=="Murderer" then
local hr=pl.Character:FindFirstChild("HumanoidRootPart")
if hr and (hr.Position-root2.Position).Magnitude<cfg.farmhide_dist then
safe=false
break
end
end
end
end
end
if not safe then
if state~="hide" then
goUnder()
state="hide"
log("auto farm: assassino perto, escondendo")
end
task.wait(0.8)
return
end

local coins=allCoins()
if #coins==0 then
if state~="under" then
goUnder()
state="under"
log("auto farm: sem moeda, indo pro subsolo")
end
task.wait(0.6)
else
state="collect"
local ch,root=myChar()
if ch and root then
local nearest,best=nil,math.huge
for _,c in ipairs(coins) do
local d=(c.Position-root.Position).Magnitude
if d<best then nearest,best=c,d end
end
if nearest then
local d=(nearest.Position-root.Position).Magnitude
if d<=cfg.collect_dist then
if firetouchinterest and root then
pcall(firetouchinterest,nearest,root,0)
pcall(firetouchinterest,nearest,root,1)
end
else
collectAt(nearest)
end
end
end
task.wait(cfg.collect_delay or 0.2)
end
end)
task.wait(0.1)
end
end)

-- magnet: coleta por raio (sem encostar na moeda)
task.spawn(function()
while running do
pcall(function()
if not cfg.pickup then return end
local ch,root=myChar()
if not ch or not root then return end
local home=root.CFrame
local got=0
for _,c in ipairs(allCoins()) do
if (c.Position-home.Position).Magnitude<=cfg.pickup_radius then
ch:PivotTo(CFrame.new(c.Position+Vector3.new(0,2,0)))
if firetouchinterest then
pcall(firetouchinterest,c,root,0)
pcall(firetouchinterest,c,root,1)
end
got=got+1
if got>=3 then break end
end
end
if got>0 then
ch:PivotTo(home)
end
end)
task.wait(0.12)
end
end)

-- copy skin (visual, local)
local function copySkin(pl)
pcall(function()
local ch=myChar()
local tch=pl.Character
if not ch or not tch then return end
local tool=nil
for _,d in ipairs(tch:GetChildren()) do
if d:IsA("Tool") then tool=d end
end
if tool then
local old=ch:FindFirstChild("NightSkin")
if old then old:Destroy() end
local clone=tool:Clone()
clone.Name="NightSkin"
for _,d in ipairs(clone:GetDescendants()) do
if d:IsA("BasePart") then
d.CanCollide=false
d.Massless=true
end
if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
end
local hand=partOf(ch,"RightHand") or partOf(ch,"Right Arm")
local handle=clone:FindFirstChild("Handle")
if hand and handle then
clone.Parent=ch
local weld=Instance.new("Weld")
weld.Part0=hand
weld.Part1=handle
weld.C0=CFrame.new(0,-0.45,0)
weld.Parent=handle
log("skin copiada: "..tool.Name.." de "..pl.Name)
else
log("skin: sem handle/mao")
end
end
for _,acc in ipairs(tch:GetChildren()) do
if acc:IsA("Accessory") then
local c=acc:Clone()
c.Parent=ch
end
end
end)
end

-- esp/coleta de moeda
task.spawn(function()
while running do
pcall(function()
if not cfg.coin_esp and not cfg.autocollect then
if next(coinHL)~=nil then clearCoins() end
return
end
local ch,root=myChar()
local seen={}
local nearest,best=nil,math.huge
for _,o in ipairs(allCoins()) do
seen[o]=true
if cfg.coin_esp then
local hl=coinHL[o]
if not hl or hl.Parent~=o then
if hl then hl:Destroy() end
hl=Instance.new("Highlight")
hl.FillColor=Color3.fromRGB(255,215,0)
hl.OutlineColor=Color3.fromRGB(255,240,170)
hl.FillTransparency=0.3
hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent=o
coinHL[o]=hl
end
end
if cfg.autocollect and root then
local d=(o.Position-root.Position).Magnitude
if d<best then nearest,best=o,d end
end
end
for o,hl in pairs(coinHL) do
if not seen[o] then
if hl and hl.Parent then hl:Destroy() end
coinHL[o]=nil
end
end
if cfg.autocollect and nearest and best<=cfg.coinradius and os.clock()-lastCollect>0.2 then
lastCollect=os.clock()
collectAt(nearest)
end
end)
task.wait(0.15)
end
end)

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

-- ================================ IDIOMA
local LANG="pt"
local I18N={
en={["Alvos"]="Targets",["Mov"]="Move",["Anti"]="Anti",["Farm"]="Farm",["Combat"]="Combat",["Role"]="Role",["Player"]="Players",["Logs"]="Logs",["Config"]="Config",["Nomes"]="Names",["Caixa"]="Box",["Linhas"]="Lines",["Corpo"]="Body",["Perigo"]="Danger",["Ajuste"]="Tweaks",["Status"]="Status",["Velocidade"]="Speed",["Pulo"]="Jump",["Voo"]="Fly",["Outros"]="Others",["Teleporte"]="Teleport",["Protecao"]="Protection",["Info"]="Info",["Moeda"]="Coins",["Auto farm"]="Auto farm",["Acoes"]="Actions",["Arma"]="Weapon",["Fuga"]="Escape",["Ajuda por papel"]="Role helper",["Servidor"]="Server",["Terminal"]="Terminal",["Dump"]="Dump",["Sistema"]="System",["Tamanho"]="Size",["Tema"]="Theme",["Idioma"]="Language",["Nome"]="Name",["Role"]="Role",["Distancia"]="Distance",["Barra de vida"]="Health bar",["Esqueleto"]="Skeleton",["Snapline"]="Snapline",["Ponto na cabeca"]="Head dot",["Chams"]="Chams",["Cor por role"]="Color by role",["Revelar assassino"]="Reveal murderer",["Tipo de caixa"]="Box type",["Distancia maxima"]="Max distance",["Espessura"]="Thickness",["WalkSpeed"]="WalkSpeed",["JumpPower"]="JumpPower",["Pulo infinito"]="Infinite jump",["Auto bomb jump"]="Auto bomb jump",["Wallhop"]="Wallhop",["Voar (botoes na tela)"]="Fly (on-screen buttons)",["Velocidade do voo"]="Fly speed",["Noclip"]="Noclip",["Ghost"]="Ghost",["Anti AFK"]="Anti AFK",["Anti Void"]="Anti Void",["Anti Fling"]="Anti Fling",["Coin ESP"]="Coin ESP",["Auto coletar"]="Auto collect",["Raio de coleta"]="Collect radius",["Auto farm (subsolo)"]="Auto farm (underground)",["Altura do subsolo"]="Underground height",["Modo de movimento"]="Travel mode",["Farm seguro"]="Safe farm",["Raio de seguranca"]="Safety radius",["Auto equipar"]="Auto equip",["Auto golpe"]="Auto swing",["Fugir do assassino"]="Flee murderer",["Raio de fuga"]="Flee radius",["Aimbot cabeca (HS)"]="Aimbot head",["Auto mira"]="Auto aim",["Auto atirar / golpear"]="Auto shoot / swing",["Auto kill (teleporte + golpe)"]="Auto kill (tp + hit)",["Fugir do xerife (assassino)"]="Flee sheriff",["Alcance da mira"]="Aim range",["Alcance do auto kill"]="Kill range",["Pequeno"]="Small",["Medio"]="Medium",["Grande"]="Large",["Escuro"]="Dark",["Ametista"]="Amethyst",["Rosa"]="Rose",["Ciano"]="Aqua",["Claro"]="Light",["Escurissimo"]="Darker",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Unload all",["Copiar logs"]="Copy logs",["Limpar logs"]="Clear logs",["Logar lista"]="Log list",["Descobrir funcoes"]="Discover functions",["Lista de players"]="Player list"},
es={["Alvos"]="Objetivos",["Mov"]="Mov",["Anti"]="Anti",["Farm"]="Farmear",["Combat"]="Combate",["Role"]="Rol",["Player"]="Jugadores",["Logs"]="Registros",["Config"]="Ajustes",["Nomes"]="Nombres",["Caixa"]="Caja",["Linhas"]="Lineas",["Corpo"]="Cuerpo",["Perigo"]="Peligro",["Ajuste"]="Ajuste",["Status"]="Estado",["Velocidade"]="Velocidad",["Pulo"]="Salto",["Voo"]="Vuelo",["Outros"]="Otros",["Teleporte"]="Teletransporte",["Protecao"]="Proteccion",["Info"]="Info",["Moeda"]="Monedas",["Auto farm"]="Auto farmeo",["Acoes"]="Acciones",["Arma"]="Arma",["Fuga"]="Huida",["Ajuda por papel"]="Ayuda por rol",["Servidor"]="Servidor",["Terminal"]="Terminal",["Dump"]="Volcar",["Sistema"]="Sistema",["Tamanho"]="Tamano",["Tema"]="Tema",["Idioma"]="Idioma",["Nome"]="Nombre",["Distancia"]="Distancia",["Barra de vida"]="Vida",["Esqueleto"]="Esqueleto",["Ponto na cabeca"]="Punto cabeza",["Chams"]="Chams",["Cor por role"]="Color por rol",["Revelar assassino"]="Revelar asesino",["Tipo de caixa"]="Tipo de caja",["Distancia maxima"]="Distancia max",["Espessura"]="Grosor",["Pulo infinito"]="Salto infinito",["Voar (botoes na tela)"]="Volar (botones)",["Velocidade do voo"]="Velocidad vuelo",["Noclip"]="Atravesar",["Ghost"]="Fantasma",["Anti AFK"]="Anti AFK",["Anti Void"]="Anti vacio",["Anti Fling"]="Anti fling",["Coin ESP"]="ESP monedas",["Auto coletar"]="Auto recoger",["Raio de coleta"]="Radio",["Auto farm (subsolo)"]="Auto farm (bajo suelo)",["Altura do subsolo"]="Altura subsuelo",["Modo de movimento"]="Modo movimiento",["Farm seguro"]="Farm seguro",["Raio de seguranca"]="Radio seguro",["Auto equipar"]="Auto equipar",["Auto golpe"]="Auto golpe",["Fugir do assassino"]="Huir asesino",["Raio de fuga"]="Radio huida",["Aimbot cabeca (HS)"]="Aimbot cabeza",["Auto mira"]="Auto punteria",["Auto atirar / golpear"]="Auto disparar",["Auto kill (teleporte + golpe)"]="Auto kill (tp)",["Fugir do xerife (assassino)"]="Huir sheriff",["Alcance da mira"]="Alcance mira",["Alcance do auto kill"]="Alcance kill",["Pequeno"]="Pequeno",["Medio"]="Medio",["Grande"]="Grande",["Escuro"]="Oscuro",["Ametista"]="Amatista",["Rosa"]="Rosa",["Ciano"]="Aqua",["Claro"]="Claro",["Escurissimo"]="Muy oscuro",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Apagar todo",["Copiar logs"]="Copiar",["Limpar logs"]="Limpiar",["Logar lista"]="Registrar lista",["Descobrir funcoes"]="Descubrir funciones",["Lista de players"]="Lista jugadores"},
fr={["Alvos"]="Cibles",["Mov"]="Mouv",["Anti"]="Anti",["Farm"]="Farm",["Combat"]="Combat",["Role"]="Role",["Player"]="Joueurs",["Logs"]="Logs",["Config"]="Config",["Nomes"]="Noms",["Caixa"]="Boite",["Linhas"]="Lignes",["Corpo"]="Corps",["Perigo"]="Danger",["Ajuste"]="Reglages",["Status"]="Statut",["Velocidade"]="Vitesse",["Pulo"]="Saut",["Voo"]="Vol",["Outros"]="Autres",["Teleporte"]="Teleport",["Protecao"]="Protection",["Moeda"]="Pieces",["Auto farm"]="Auto farm",["Acoes"]="Actions",["Arma"]="Arme",["Fuga"]="Fuite",["Ajuda por papel"]="Aide par role",["Servidor"]="Serveur",["Terminal"]="Terminal",["Sistema"]="Systeme",["Tamanho"]="Taille",["Tema"]="Theme",["Idioma"]="Langue",["Nome"]="Nom",["Distancia"]="Distance",["Esqueleto"]="Squelette",["Ponto na cabeca"]="Point tete",["Cor por role"]="Couleur par role",["Revelar assassino"]="Reveler meurtrier",["Tipo de caixa"]="Type de boite",["Distancia maxima"]="Distance max",["Espessura"]="Epaisseur",["Pulo infinito"]="Saut infini",["Voar (botoes na tela)"]="Voler (boutons)",["Velocidade do voo"]="Vitesse vol",["Noclip"]="Noclip",["Ghost"]="Fantome",["Anti AFK"]="Anti AFK",["Anti Void"]="Anti vide",["Anti Fling"]="Anti fling",["Coin ESP"]="ESP pieces",["Auto coletar"]="Auto collecte",["Raio de coleta"]="Rayon",["Auto farm (subsolo)"]="Auto farm (sous-sol)",["Altura do subsolo"]="Hauteur sous-sol",["Modo de movimento"]="Mode deplacement",["Farm seguro"]="Farm sur",["Raio de seguranca"]="Rayon securite",["Auto equipar"]="Auto equiper",["Auto golpe"]="Auto frappe",["Fugir do assassino"]="Fuir le meurtrier",["Raio de fuga"]="Rayon fuite",["Aimbot cabeca (HS)"]="Aimbot tete",["Auto mira"]="Auto visee",["Auto atirar / golpear"]="Auto tir",["Auto kill (teleporte + golpe)"]="Auto kill (tp)",["Fugir do xerife (assassino)"]="Fuir le sherif",["Alcance da mira"]="Portee visee",["Alcance do auto kill"]="Portee kill",["Pequeno"]="Petit",["Medio"]="Moyen",["Grande"]="Grand",["Escuro"]="Sombre",["Ametista"]="Amethyste",["Rosa"]="Rose",["Claro"]="Clair",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Tout couper",["Copiar logs"]="Copier",["Limpar logs"]="Effacer",["Logar lista"]="Logger liste",["Descobrir funcoes"]="Decouvrir fonctions",["Lista de players"]="Liste joueurs"},
it={["Alvos"]="Bersagli",["Mov"]="Mov",["Anti"]="Anti",["Farm"]="Farm",["Combat"]="Combattimento",["Role"]="Ruolo",["Player"]="Giocatori",["Logs"]="Log",["Config"]="Config",["Nomes"]="Nomi",["Caixa"]="Riquadro",["Linhas"]="Linee",["Corpo"]="Corpo",["Perigo"]="Pericolo",["Ajuste"]="Regola",["Status"]="Stato",["Velocidade"]="Velocita",["Pulo"]="Salto",["Voo"]="Volo",["Outros"]="Altro",["Teleporte"]="Teletrasporto",["Protecao"]="Protezione",["Moeda"]="Monete",["Acoes"]="Azioni",["Arma"]="Arma",["Fuga"]="Fuga",["Servidor"]="Server",["Sistema"]="Sistema",["Tamanho"]="Dimensione",["Tema"]="Tema",["Idioma"]="Lingua",["Nome"]="Nome",["Distancia"]="Distanza",["Esqueleto"]="Scheletro",["Cor por role"]="Colore per ruolo",["Revelar assassino"]="Rivela assassino",["Tipo de caixa"]="Tipo riquadro",["Distancia maxima"]="Distanza max",["Espessura"]="Spessore",["Pulo infinito"]="Salto infinito",["Velocidade do voo"]="Velocita volo",["Auto coletar"]="Auto raccolta",["Farm seguro"]="Farm sicuro",["Aimbot cabeca (HS)"]="Aimbot testa",["Auto mira"]="Auto mira",["Pequeno"]="Piccolo",["Medio"]="Medio",["Grande"]="Grande",["Escuro"]="Scuro",["Rosa"]="Rosa",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Spegni tutto"},
zh={["Alvos"]="目标",["Mov"]="移动",["Anti"]="防护",["Farm"]="刷取",["Combat"]="战斗",["Role"]="角色",["Player"]="玩家",["Logs"]="日志",["Config"]="设置",["Nomes"]="名称",["Caixa"]="方框",["Linhas"]="线条",["Corpo"]="身体",["Perigo"]="危险",["Ajuste"]="调整",["Status"]="状态",["Velocidade"]="速度",["Pulo"]="跳跃",["Voo"]="飞行",["Outros"]="其他",["Teleporte"]="传送",["Protecao"]="保护",["Moeda"]="金币",["Acoes"]="操作",["Arma"]="武器",["Fuga"]="逃跑",["Servidor"]="服务器",["Sistema"]="系统",["Tamanho"]="大小",["Tema"]="主题",["Idioma"]="语言",["Nome"]="名字",["Distancia"]="距离",["Esqueleto"]="骨骼",["Ponto na cabeca"]="头部点",["Cor por role"]="按角色着色",["Revelar assassino"]="标记杀手",["Tipo de caixa"]="方框类型",["Distancia maxima"]="最大距离",["Espessura"]="粗细",["Pulo infinito"]="无限跳",["Velocidade do voo"]="飞行速度",["Auto coletar"]="自动收集",["Farm seguro"]="安全刷取",["Aimbot cabeca (HS)"]="爆头自瞄",["Auto mira"]="自动瞄准",["Pequeno"]="小",["Medio"]="中",["Grande"]="大",["Escuro"]="深色",["Rosa"]="粉色",["Reset ESP"]="重置ESP",["Desligar tudo"]="全部关闭"},
de={["Alvos"]="Ziele",["Mov"]="Bewegung",["Anti"]="Schutz",["Farm"]="Farmen",["Combat"]="Kampf",["Role"]="Rolle",["Player"]="Spieler",["Logs"]="Logs",["Config"]="Einstellungen",["Nomes"]="Namen",["Caixa"]="Box",["Linhas"]="Linien",["Corpo"]="Korper",["Perigo"]="Gefahr",["Ajuste"]="Feinjustierung",["Status"]="Status",["Velocidade"]="Tempo",["Pulo"]="Sprung",["Voo"]="Flug",["Outros"]="Andere",["Teleporte"]="Teleport",["Protecao"]="Schutz",["Moeda"]="Munzen",["Arma"]="Waffe",["Fuga"]="Flucht",["Servidor"]="Server",["Sistema"]="System",["Tamanho"]="Grosse",["Tema"]="Thema",["Idioma"]="Sprache",["Nome"]="Name",["Distancia"]="Distanz",["Esqueleto"]="Skelett",["Cor por role"]="Farbe nach Rolle",["Revelar assassino"]="Morder zeigen",["Distancia maxima"]="Max Distanz",["Espessura"]="Dicke",["Pulo infinito"]="Unendlich springen",["Velocidade do voo"]="Flugtempo",["Auto coletar"]="Auto sammeln",["Farm seguro"]="Sicheres Farmen",["Aimbot cabeca (HS)"]="Aimbot Kopf",["Auto mira"]="Auto Zielen",["Pequeno"]="Klein",["Medio"]="Mittel",["Grande"]="Gross",["Escuro"]="Dunkel",["Rosa"]="Rosa",["Reset ESP"]="ESP Reset",["Desligar tudo"]="Alles aus"},
ru={["Alvos"]="Цели",["Mov"]="Движение",["Anti"]="Защита",["Farm"]="Фарм",["Combat"]="Бой",["Role"]="Роль",["Player"]="Игроки",["Logs"]="Логи",["Config"]="Настройки",["Nomes"]="Имена",["Caixa"]="Бокс",["Linhas"]="Линии",["Corpo"]="Тело",["Perigo"]="Опасность",["Ajuste"]="Настройка",["Status"]="Статус",["Velocidade"]="Скорость",["Pulo"]="Прыжок",["Voo"]="Полет",["Outros"]="Прочее",["Teleporte"]="Телепорт",["Protecao"]="Защита",["Moeda"]="Монеты",["Arma"]="Оружие",["Fuga"]="Побег",["Servidor"]="Сервер",["Sistema"]="Система",["Tamanho"]="Размер",["Tema"]="Тема",["Idioma"]="Язык",["Nome"]="Имя",["Distancia"]="Дистанция",["Esqueleto"]="Скелет",["Cor por role"]="Цвет по роли",["Revelar assassino"]="Показать убийцу",["Distancia maxima"]="Макс дистанция",["Espessura"]="Толщина",["Pulo infinito"]="Бесконечный прыжок",["Velocidade do voo"]="Скорость полета",["Auto coletar"]="Авто сбор",["Farm seguro"]="Безопасный фарм",["Aimbot cabeca (HS)"]="Аимбот в голову",["Auto mira"]="Автоприцел",["Pequeno"]="Малый",["Medio"]="Средний",["Grande"]="Большой",["Escuro"]="Темная",["Rosa"]="Роза",["Reset ESP"]="Сброс ESP",["Desligar tudo"]="Выключить все"},
}
local I18N_EXTRA={
en={["MIRA"]="AIM",["Estilo de mira"]="Aim style",["Suavidade"]="Smoothness",["HITBOX INIMIGO"]="ENEMY HITBOX",["Expandir hitbox"]="Expand hitbox",["Tamanho da hitbox"]="Hitbox size",["Parte da hitbox"]="Hitbox part",["Cabeca"]="Head",["Auto"]="Auto",["Suave"]="Smooth",["Insta"]="Instant",["Ambos"]="Both",["So no assassino"]="Murderer only",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Kill Aura range",["Reach (x raio)"]="Reach (x range)",["Reach x"]="Reach x",["Notificador de assassino"]="Murderer notifier",["Fling no assassino"]="Fling murderer",["Auto pegar arma caida"]="Auto pick dropped gun",["PERSEGUIR"]="FOLLOW",["Perseguir alvo"]="Follow target",["Alvo"]="Target",["Hitbox do inimigo"]="Enemy hitbox"},
es={["MIRA"]="PUNTERIA",["Estilo de mira"]="Estilo de punteria",["Suavidade"]="Suavidad",["HITBOX INIMIGO"]="HITBOX ENEMIGO",["Expandir hitbox"]="Expandir hitbox",["Tamanho da hitbox"]="Tamano hitbox",["Parte da hitbox"]="Parte hitbox",["Cabeca"]="Cabeza",["Auto"]="Auto",["Suave"]="Suave",["Insta"]="Insta",["Ambos"]="Ambos",["So no assassino"]="Solo asesino",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Radio Kill Aura",["Reach (x raio)"]="Reach (x radio)",["Reach x"]="Reach x",["Notificador de assassino"]="Aviso de asesino",["Fling no assassino"]="Fling al asesino",["Auto pegar arma caida"]="Auto recoger arma",["PERSEGUIR"]="SEGUIR",["Perseguir alvo"]="Seguir objetivo",["Alvo"]="Objetivo",["Hitbox do inimigo"]="Hitbox del enemigo"},
fr={["MIRA"]="VISEE",["Estilo de mira"]="Style de visee",["Suavidade"]="Douceur",["HITBOX INIMIGO"]="HITBOX ENNEMI",["Expandir hitbox"]="Agrandir hitbox",["Tamanho da hitbox"]="Taille hitbox",["Parte da hitbox"]="Partie hitbox",["Cabeca"]="Tete",["Auto"]="Auto",["Suave"]="Doux",["Insta"]="Instant",["Ambos"]="Les deux",["So no assassino"]="Meurtrier seul",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Portee Kill Aura",["Reach (x raio)"]="Reach (x portee)",["Reach x"]="Reach x",["Notificador de assassino"]="Alerte meurtrier",["Fling no assassino"]="Fling meurtrier",["Auto pegar arma caida"]="Prendre arme tombee",["PERSEGUIR"]="SUIVRE",["Perseguir alvo"]="Suivre la cible",["Alvo"]="Cible",["Hitbox do inimigo"]="Hitbox ennemi"},
it={["MIRA"]="MIRA",["Estilo de mira"]="Stile di mira",["Suavidade"]="Morbidezza",["HITBOX INIMIGO"]="HITBOX NEMICO",["Expandir hitbox"]="Espandi hitbox",["Tamanho da hitbox"]="Dimensione hitbox",["Parte da hitbox"]="Parte hitbox",["Cabeca"]="Testa",["Auto"]="Auto",["Suave"]="Morbido",["Insta"]="Istantaneo",["Ambos"]="Entrambi",["So no assassino"]="Solo assassino",["EXTRAS"]="EXTRA",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Raggio Kill Aura",["Reach (x raio)"]="Reach (x raggio)",["Reach x"]="Reach x",["Notificador de assassino"]="Avviso assassino",["Fling no assassino"]="Fling assassino",["Auto pegar arma caida"]="Raccogli arma",["PERSEGUIR"]="SEGUIRE",["Perseguir alvo"]="Segui bersaglio",["Alvo"]="Bersaglio",["Hitbox do inimigo"]="Hitbox nemico"},
de={["MIRA"]="ZIELEN",["Estilo de mira"]="Zielstil",["Suavidade"]="Glaette",["HITBOX INIMIGO"]="GEGNER HITBOX",["Expandir hitbox"]="Hitbox vergroessern",["Tamanho da hitbox"]="Hitbox Groesse",["Parte da hitbox"]="Hitbox Teil",["Cabeca"]="Kopf",["Auto"]="Auto",["Suave"]="Sanft",["Insta"]="Sofort",["Ambos"]="Beide",["So no assassino"]="Nur Moerder",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Kill Aura Radius",["Reach (x raio)"]="Reach (x Radius)",["Reach x"]="Reach x",["Notificador de assassino"]="Moerder Alarm",["Fling no assassino"]="Moerder Fling",["Auto pegar arma caida"]="Waffe aufheben",["PERSEGUIR"]="FOLGEN",["Perseguir alvo"]="Ziel folgen",["Alvo"]="Ziel",["Hitbox do inimigo"]="Gegner Hitbox"},
ru={["MIRA"]="ПРИЦЕЛ",["Estilo de mira"]="Стиль прицела",["Suavidade"]="Плавность",["HITBOX INIMIGO"]="ХИТБОКС ВРАГА",["Expandir hitbox"]="Увеличить хитбокс",["Tamanho da hitbox"]="Размер хитбокса",["Parte da hitbox"]="Часть хитбокса",["Cabeca"]="Голова",["Auto"]="Авто",["Suave"]="Плавно",["Insta"]="Мгновенно",["Ambos"]="Оба",["So no assassino"]="Только убийца",["EXTRAS"]="ДОПОЛНИТЕЛЬНО",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Радиус Kill Aura",["Reach (x raio)"]="Reach (x радиус)",["Reach x"]="Reach x",["Notificador de assassino"]="Оповещение об убийце",["Fling no assassino"]="Флинг убийцы",["Auto pegar arma caida"]="Подобрать оружие",["PERSEGUIR"]="СЛЕДОВАТЬ",["Perseguir alvo"]="Следовать за целью",["Alvo"]="Цель",["Hitbox do inimigo"]="Хитбокс врага"},
zh={["MIRA"]="瞄准",["Estilo de mira"]="瞄准风格",["Suavidade"]="平滑度",["HITBOX INIMIGO"]="敌人碰撞箱",["Expandir hitbox"]="扩大碰撞箱",["Tamanho da hitbox"]="碰撞箱大小",["Parte da hitbox"]="碰撞箱部位",["Cabeca"]="头部",["Auto"]="自动",["Suave"]="平滑",["Insta"]="立即",["Ambos"]="两者",["So no assassino"]="仅杀手",["EXTRAS"]="额外",["Kill Aura"]="范围攻击",["Raio do Kill Aura"]="范围攻击半径",["Reach (x raio)"]="延长范围",["Reach x"]="延长倍率",["Notificador de assassino"]="杀手提示",["Fling no assassino"]="弹飞杀手",["Auto pegar arma caida"]="自动拾取武器",["PERSEGUIR"]="跟随",["Perseguir alvo"]="跟随目标",["Alvo"]="目标",["Hitbox do inimigo"]="敌人碰撞箱"},
}
for lang,d in pairs(I18N_EXTRA) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

local I18N_EXTRA2={
en={["Silent aim"]="Silent aim",["Auto kill so assassino"]="Prioritize murderers",["Raio de coleta (magnet)"]="Pickup radius (magnet)",["Raio do magnet"]="Magnet radius",["Diagnostico ESP"]="ESP diagnostics",["Skin"]="Skin",["Combo vitoria"]="Win combo",["Dump remotes"]="Dump remotes"},
es={["Silent aim"]="Punteria silenciosa",["Auto kill so assassino"]="Priorizar asesino",["Raio de coleta (magnet)"]="Radio de recogida (iman)",["Raio do magnet"]="Radio del iman",["Diagnostico ESP"]="Diagnostico ESP",["Skin"]="Aspecto",["Combo vitoria"]="Combo victoria",["Dump remotes"]="Volcar remotos"},
fr={["Silent aim"]="Visee silencieuse",["Auto kill so assassino"]="Prioriser meurtrier",["Raio de coleta (magnet)"]="Rayon de collecte (aimant)",["Raio do magnet"]="Rayon aimant",["Diagnostico ESP"]="Diagnostic ESP",["Skin"]="Apparence",["Combo vitoria"]="Combo victoire",["Dump remotes"]="Dump remotes"},
it={["Silent aim"]="Mira silenziosa",["Auto kill so assassino"]="Priorita assassino",["Raio de coleta (magnet)"]="Raggio raccolta (magnete)",["Raio do magnet"]="Raggio magnete",["Diagnostico ESP"]="Diagnostica ESP",["Skin"]="Skin",["Combo vitoria"]="Combo vittoria",["Dump remotes"]="Dump remoti"},
de={["Silent aim"]="Stilles Zielen",["Auto kill so assassino"]="Moerder bevorzugen",["Raio de coleta (magnet)"]="Sammelradius (Magnet)",["Raio do magnet"]="Magnetradius",["Diagnostico ESP"]="ESP Diagnose",["Skin"]="Skin",["Combo vitoria"]="Sieg Combo",["Dump remotes"]="Remotes dumpen"},
ru={["Silent aim"]="Тихий прицел",["Auto kill so assassino"]="Приоритет убийце",["Raio de coleta (magnet)"]="Радиус сбора (магнит)",["Raio do magnet"]="Радиус магнита",["Diagnostico ESP"]="Диагностика ESP",["Skin"]="Скин",["Combo vitoria"]="Комбо победы",["Dump remotes"]="Дамп ремоутов"},
zh={["Silent aim"]="静默自瞄",["Auto kill so assassino"]="优先杀手",["Raio de coleta (magnet)"]="拾取半径（磁铁）",["Raio do magnet"]="磁铁半径",["Diagnostico ESP"]="ESP诊断",["Skin"]="皮肤",["Combo vitoria"]="胜利连招",["Dump remotes"]="导出远程"},
}
for lang,d in pairs(I18N_EXTRA2) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

local I18N_EXTRA3={
en={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remotes",["Filtro"]="Filter",["Listar remotes"]="List remotes",["Copiar lista"]="Copy list",["Hook: logar FireServer"]="Hook: log FireServer",["Remote do silent (ou *)"]="Silent remote (or *)",["Silent remoto ON"]="Remote silent ON",["Status do hook"]="Hook status",["Limpar logs"]="Clear logs"},
es={["DUMP"]="VOLCAR",["Dump"]="Volcar",["Remotes"]="Remotos",["Filtro"]="Filtro",["Listar remotes"]="Listar remotos",["Copiar lista"]="Copiar lista",["Hook: logar FireServer"]="Hook: registrar FireServer",["Remote do silent (ou *)"]="Remote silent (o *)",["Silent remoto ON"]="Silent remoto ON",["Status do hook"]="Estado hook",["Limpar logs"]="Limpiar logs"},
fr={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remotes",["Filtro"]="Filtre",["Listar remotes"]="Lister remotes",["Copiar lista"]="Copier liste",["Hook: logar FireServer"]="Hook: log FireServer",["Remote do silent (ou *)"]="Remote silent (ou *)",["Silent remoto ON"]="Remote silent ON",["Status do hook"]="Etat hook",["Limpar logs"]="Effacer logs"},
it={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remoti",["Filtro"]="Filtro",["Listar remotes"]="Elenca remoti",["Copiar lista"]="Copia lista",["Hook: logar FireServer"]="Hook: log FireServer",["Remote do silent (ou *)"]="Remote silent (o *)",["Silent remoto ON"]="Silent remoto ON",["Status do hook"]="Stato hook",["Limpar logs"]="Pulisci log"},
de={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remotes",["Filtro"]="Filter",["Listar remotes"]="Remotes listen",["Copiar lista"]="Liste kopieren",["Hook: logar FireServer"]="Hook: FireServer loggen",["Remote do silent (ou *)"]="Silent Remote (oder *)",["Silent remoto ON"]="Remote silent AN",["Status do hook"]="Hook Status",["Limpar logs"]="Logs leeren"},
ru={["DUMP"]="ДАМП",["Dump"]="Дамп",["Remotes"]="Ремоуты",["Filtro"]="Фильтр",["Listar remotes"]="Список ремоутов",["Copiar lista"]="Копировать список",["Hook: logar FireServer"]="Хук: лог FireServer",["Remote do silent (ou *)"]="Ремоут silent (или *)",["Silent remoto ON"]="Silent ремоут ВКЛ",["Status do hook"]="Статус хука",["Limpar logs"]="Очистить логи"},
zh={["DUMP"]="导出",["Dump"]="导出",["Remotes"]="远程",["Filtro"]="筛选",["Listar remotes"]="列出远程",["Copiar lista"]="复制列表",["Hook: logar FireServer"]="钩子：记录FireServer",["Remote do silent (ou *)"]="静默远程（或*）",["Silent remoto ON"]="远程静默开",["Status do hook"]="钩子状态",["Limpar logs"]="清空日志"},
}
local I18N_EXTRA4={
en={["Exploits"]="Exploits",["Atualizacao"]="Update",["Buscar atualizacao"]="Check for update",["Atualizar agora"]="Update now",["Checar ao abrir"]="Check on launch",["Auto pegar arma caida"]="Auto pick gun"},
es={["Exploits"]="Exploits",["Atualizacao"]="Actualizacion",["Buscar atualizacao"]="Buscar actualizacion",["Atualizar agora"]="Actualizar ahora",["Checar ao abrir"]="Revisar al abrir",["Auto pegar arma caida"]="Auto recoger arma"},
fr={["Exploits"]="Exploits",["Atualizacao"]="Mise a jour",["Buscar atualizacao"]="Verifier MAJ",["Atualizar agora"]="Mettre a jour",["Checar ao abrir"]="Verifier au lancement",["Auto pegar arma caida"]="Auto ramasser arme"},
it={["Exploits"]="Exploits",["Atualizacao"]="Aggiornamento",["Buscar atualizacao"]="Cerca aggiornamenti",["Atualizar agora"]="Aggiorna ora",["Checar ao abrir"]="Controlla all'avvio",["Auto pegar arma caida"]="Auto raccogli arma"},
de={["Exploits"]="Exploits",["Atualizacao"]="Update",["Buscar atualizacao"]="Update suchen",["Atualizar agora"]="Jetzt updaten",["Checar ao abrir"]="Beim Start prufen",["Auto pegar arma caida"]="Waffe auto aufheben"},
ru={["Exploits"]="Эксплойты",["Atualizacao"]="Обновление",["Buscar atualizacao"]="Проверить обновление",["Atualizar agora"]="Обновить сейчас",["Checar ao abrir"]="Проверять при запуске",["Auto pegar arma caida"]="Авто подбор оружия"},
zh={["Exploits"]="漏洞",["Atualizacao"]="更新",["Buscar atualizacao"]="检查更新",["Atualizar agora"]="立即更新",["Checar ao abrir"]="启动时检查",["Auto pegar arma caida"]="自动捡枪"},
}
for lang,d in pairs(I18N_EXTRA4) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

for lang,d in pairs(I18N_EXTRA3) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

local LBLREG={}
local T
local function regText(obj,key,upper,pad)
LBLREG[#LBLREG+1]={obj=obj,key=key,upper=upper,pad=pad}
obj.Text=(pad or "")..(upper and string.upper(T(key)) or T(key))
end
T=function(txt)
local d=I18N[LANG]
if d and d[txt] then return d[txt] end
return txt
end
local CANVASBIND={}
local KEYS={}
for _,lang in pairs(I18N) do
for k in pairs(lang) do KEYS[k]=true end
end
for _,d in pairs(I18N_EXTRA) do
for k in pairs(d) do KEYS[k]=true end
end

local TXTORIG=setmetatable({},{__mode="k"})

local function matchKey(txt)
if KEYS[txt] then return txt end
local trimmed=txt:match("^%s*(.-)%s*$") or txt
if KEYS[trimmed] then return trimmed end
for k in pairs(KEYS) do
if string.upper(k)==string.upper(trimmed) then return k end
end
return nil
end

local function translateTree(root)
if not root then return end
for _,d in ipairs(root:GetDescendants()) do
if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
pcall(function()
local orig=TXTORIG[d]
if not orig then
local k=matchKey(d.Text)
if k then
orig=k
TXTORIG[d]=k
end
end
if orig then
local tr=T(orig)
if d:IsA("TextLabel") and d.Text:sub(1,2)=="  " then
d.Text="  "..string.upper(tr)
else
d.Text=tr
end
end
end)
end
end
end

local function applyLang()
if FLUENT_OK and FLUENT_WINDOW and FLUENT_WINDOW.GUI then
pcall(translateTree,FLUENT_WINDOW.GUI)
end
local cg=NIGHT_GUI
if cg then pcall(translateTree,cg) end
for _,fn in ipairs(CANVASBIND) do pcall(fn) end
end

print("[NIGHT] fluent_ok="..tostring(FLUENT_OK))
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
tagline.Text="mm2 - mobile · v"..(_G.NIGHT_VERSION or "?")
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
local function sec(t,name,right)
if not t then return nil end
local okk,res=pcall(function() return t:AddSection(T(name)) end)
if okk and res then return res end
local fn=right and "AddRightGroupbox" or "AddLeftGroupbox"
local ok2,res2=pcall(function() return t[fn](t,T(name)) end)
if ok2 and res2 then return res2 end
return t
end
local function g(t,name) return sec(t,name,false) end
local function gR(t,name) return sec(t,name,true) end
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

local function cpick(group,key,title,def)
if not group then return end
local info={
Title=T(title),
Default=def or cfg[key] or Color3.new(1,1,1),
Callback=function(c)
cfg[key]=c
log(title..": "..tostring(c))
end,
}
local el
local okk=pcall(function() el=group:AddColorPicker(key,info) end)
if not okk then pcall(function() el=group:AddColorPicker(info) end) end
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
T.EXP=addTab("Exploits","flask-conical")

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
local eC=g(T.ESP,"Cores por papel")
tog(eC,"byrole","Cor por role",cfg.byrole)
cpick(eC,"col_murderer","Assassino",cfg.col_murderer)
cpick(eC,"col_sheriff","Xerife",cfg.col_sheriff)
cpick(eC,"col_innocent","Inocente",cfg.col_innocent)
cpick(eC,"color","Cor unica",cfg.color)
local eS=g(T.ESP,"Estilo")
sld(eS,"thickness","Espessura da caixa",1,5,cfg.thickness)
sld(eS,"skel_thick","Espessura osso",1,4,cfg.skel_thick)
sld(eS,"spline_thick","Espessura rastro",1,4,cfg.spline_thick)
sld(eS,"dot_size","Tamanho do ponto",1,10,cfg.dot_size)
sld(eS,"text_size","Tamanho do texto",8,20,cfg.text_size)
sld(eS,"esp_trans","Transparencia",0,100,cfg.esp_trans)
tog(eS,"boxfill","Preencher caixa",cfg.boxfill)
sld(eS,"boxfill_alpha","Alpha do fundo",0,100,cfg.boxfill_alpha)
tog(eS,"cham_outline","Contorno chams",cfg.cham_outline)
sld(eS,"cham_alpha","Transparencia chams",0,100,cfg.cham_alpha)
tog(eS,"only_murderer","So assassino",cfg.only_murderer)
sld(eS,"esp_hz","Taxa (0 = max)",0,120,cfg.esp_hz)
drop(eS,"spline_origin","Origem do rastro",{"baixo","centro","topo"},cfg.spline_origin,function(v)
cfg.spline_origin=v
log("rastro: "..v)
end)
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
local cH=g(T.EXP,"Hitbox do inimigo")
tog(cH,"hitboxex","Expandir hitbox",cfg.hitboxex,function(v)
if not v then hbRestore() end
end)
sld(cH,"hitboxscale","Tamanho da hitbox",1,10,cfg.hitboxscale)
drop(cH,"hitboxparts","Parte da hitbox",{"Cabeca","Corpo","Ambos"},cfg.hitboxparts,function(v) cfg.hitboxparts=v end)
tog(cH,"hitboxmurderer","So no assassino",cfg.hitboxmurderer)
local cX=g(T.EXP,"Extras (agressivo)")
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

local u1=g(T.CONFIG,"Atualizacao")
lbl(u1,"versao local: "..NIGHT_VER)
lbl(u1,"Buscar = baixa o main.lua e compara VERSION")
tog(u1,"autoupdate","Checar ao abrir",cfg.autoupdate)
btn(u1,"Buscar atualizacao",function()
local ver=checkUpdate()
if not ver then
log("update: sem resposta (veja o log)")
pcall(function() Fluent:Notify({Title="NIGHT",Content="update: sem resposta",Duration=4}) end)
return
end
if ver~=VERSION then
log("nova versao: "..ver.." (local "..VERSION..")")
pcall(function() Fluent:Notify({Title="NIGHT",Content="versao "..ver.." disponivel",Duration=6}) end)
else
log("ja atualizado ("..VERSION..")")
pcall(function() Fluent:Notify({Title="NIGHT",Content="ja atualizado",Duration=4}) end)
end
end)
btn(u1,"Atualizar agora",function()
applyUpdate()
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

if cfg.autoupdate then
task.spawn(function()
task.wait(8)
pcall(checkUpdate,true)
end)
end

log("place: "..tostring(game.PlaceId))
log("drawing: "..(HAS_DRAWING and "sim" or "nao"))
log("players: "..#Players:GetPlayers())
log("versao: "..NIGHT_VER)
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
