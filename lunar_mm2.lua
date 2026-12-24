-- NIGHT v4 | MM2 | Android
-- loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/USER/mm2-hub@main/lunar_mm2.lua"))()

local ok, err = pcall(function()

local Players   = game:GetService("Players")
local RunService= game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local Lighting  = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")

local Fluent=nil
local FLUENT_WINDOW=nil
local FLUENT_ERR=""
do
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
SubTitle="mm2 - mobile",
TabWidth=150,
Size=UDim2.fromOffset(470,340),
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
local FLUENT_OK=(Fluent~=nil and FLUENT_WINDOW~=nil)

local t0=os.clock()
while not Players.LocalPlayer and os.clock()-t0<10 do task.wait(0.1) end
local LP=Players.LocalPlayer
if not LP then error("LocalPlayer nulo") end
local Camera=Workspace.CurrentCamera

local running=true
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
autofarm=false,undery=-55,
-- combat
autoequip=false,autoswing=false,escape=false,escape_radius=45,
aim=false,autofire=false,autokill=false,fleesheriff=false,aimdist=250,killdist=16,headshot=true,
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
   skel={},edges={},box=nil,dot=nil,spline=nil}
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

local function clearDrawing(t)
for _,l in ipairs(t.skel) do pcall(function() l:Remove() end) end
t.skel={}
for _,l in ipairs(t.edges) do pcall(function() l:Remove() end) end
t.edges={}
if t.box then pcall(function() t.box:Remove() end); t.box=nil end
if t.dot then pcall(function() t.dot:Remove() end); t.dot=nil end
if t.spline then pcall(function() t.spline:Remove() end); t.spline=nil end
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
local head=partOf(ch,"Head")
if not head then return nil end
if t.bill and t.bill.Adornee==head then return t.bill end
if t.bill then t.bill:Destroy() end

local bb=Instance.new("BillboardGui")
bb.Name="NightESP"
bb.Adornee=head
bb.Size=UDim2.fromOffset(200,52)
bb.StudsOffsetWorldSpace=Vector3.new(0,1.7,0)
bb.AlwaysOnTop=true
bb.LightInfluence=0
bb.MaxDistance=8000
bb.ResetOnSpawn=false
bb.Parent=espGui

local nm=Instance.new("TextLabel")
nm.BackgroundTransparency=1; nm.Size=UDim2.new(1,0,0,15)
nm.Font=Enum.Font.GothamBold; nm.TextSize=12; nm.TextColor3=Color3.new(1,1,1)
nm.TextStrokeTransparency=0.35; nm.Text=""; nm.Parent=bb

local dl=Instance.new("TextLabel")
dl.BackgroundTransparency=1; dl.Size=UDim2.new(1,0,0,13); dl.Position=UDim2.fromOffset(0,15)
dl.Font=Enum.Font.Gotham; dl.TextSize=10; dl.TextColor3=Color3.fromRGB(206,214,230)
dl.TextStrokeTransparency=0.45; dl.Text=""; dl.Parent=bb

local hb=Instance.new("Frame")
hb.BorderSizePixel=0; hb.BackgroundColor3=Color3.fromRGB(16,16,20)
hb.Size=UDim2.new(0.8,0,0,4); hb.Position=UDim2.new(0.1,0,0,31)
hb.Visible=false; hb.Parent=bb
local hf=Instance.new("Frame")
hf.BorderSizePixel=0; hf.BackgroundColor3=Color3.fromRGB(118,225,152)
hf.Size=UDim2.new(1,0,1,0); hf.Parent=hb

local tg=Instance.new("TextLabel")
tg.BackgroundTransparency=1; tg.Size=UDim2.new(1,0,0,13); tg.Position=UDim2.fromOffset(0,36)
tg.Font=Enum.Font.GothamBold; tg.TextSize=10; tg.TextColor3=Color3.fromRGB(255,110,110)
tg.TextStrokeTransparency=0.3; tg.Text=""; tg.Parent=bb

t.bill=bb; t.nameL=nm; t.distL=dl; t.hpb=hb; t.hpf=hf; t.tag=tg
return bb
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
local showBill = cfg.name or cfg.role or cfg.dist or cfg.hp or hunted

if dist>cfg.maxdist and not hunted then
if t.bill then t.bill.Enabled=false end
if t.hl then t.hl.Enabled=false end
clearDrawing(t)
return
end

local col = cfg.byrole and roleColor(role) or cfg.color
if hunted then col=Color3.fromRGB(255,55,55) end

if showBill then
local bb=billboardFor(t,ch)
if bb then
bb.Enabled=true
if t.nameL then
t.nameL.Visible=(cfg.name or cfg.role or hunted)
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
t.hl.FillTransparency=0.6
t.hl.OutlineTransparency=0
end
t.hl.FillColor=col; t.hl.OutlineColor=col; t.hl.Enabled=true
elseif t.hl then
t.hl.Enabled=false
end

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
if cfg.box=="cantos" and not hunted then
t.box.Visible=false
local L=math.clamp(math.min(W,H)*0.25,6,40)
local segs={
{minx,miny,minx+L,miny},{minx,miny,minx,miny+L},
{maxx,miny,maxx-L,miny},{maxx,miny,maxx,miny+L},
{minx,maxy,minx+L,maxy},{minx,maxy,minx,maxy-L},
{maxx,maxy,maxx-L,maxy},{maxx,maxy,maxx,maxy-L},
}
for i,s in ipairs(segs) do
if not t.edges[i] then t.edges[i]=Drawing.new("Line") end
local l=t.edges[i]
l.From=Vector2.new(s[1],s[2]); l.To=Vector2.new(s[3],s[4])
l.Color=col; l.Thickness=cfg.thickness; l.Visible=true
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
t.dot.Position=Vector2.new(hx,hy); t.dot.Radius=4
t.dot.Thickness=1; t.dot.Color=col; t.dot.Filled=true; t.dot.Visible=hv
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
end
if hum then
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
local aimPos=tpos
if cfg.headshot and target.Character then
local hd=target.Character:FindFirstChild("Head")
if hd and hd:IsA("BasePart") then aimPos=hd.Position end
end
if cfg.aim and tdist<=cfg.aimdist then
local want=CFrame.new(cam.CFrame.Position,aimPos)
cam.CFrame=cam.CFrame:Lerp(want,0.5)
end
if cfg.autofire and tdist<=cfg.aimdist then
local tool=equippedTool(ch)
if tool and os.clock()-lastFire>0.5 then
lastFire=os.clock()
pcall(function() tool:Activate() end)
end
end
if cfg.autokill and tdist<=cfg.killdist then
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

-- ================================ FARM
local coinHL={}
local lastCollect=0

local function clearCoins()
for o,hl in pairs(coinHL) do
if hl and hl.Parent then hl:Destroy() end
coinHL[o]=nil
end
end

local function collectAt(part)
local ch,root=myChar()
if not ch or not root or not part then return end
local d=(part.Position-root.Position).Magnitude
if d>6 then
ch:PivotTo(CFrame.new(part.Position+Vector3.new(0,2.5,0)))
task.wait(0.06)
end
if firetouchinterest then
pcall(firetouchinterest,part,root,0)
pcall(firetouchinterest,part,root,1)
end
end

local function goUnder()
local ch=myChar()
if not ch then return end
ch:PivotTo(CFrame.new(Vector3.new(0,cfg.undery,0)))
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
collectAt(nearest)
end
end
task.wait(cfg.collect_delay or 0.2)
end
end)
task.wait(0.1)
end
end)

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

-- ================================ UI
if not FLUENT_OK then
local blur=Instance.new("BlurEffect")
blur.Name="NightBlur"; blur.Size=20; blur.Enabled=false; blur.Parent=Lighting

local function corner(o,r)
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 10); c.Parent=o
return c
end

local gui=Instance.new("ScreenGui")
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

local sidebar=Instance.new("Frame")
sidebar.Size=UDim2.new(0,80,1,-46)
sidebar.Position=UDim2.fromOffset(0,46)
sidebar.BackgroundTransparency=1
sidebar.Parent=main
local sl=Instance.new("UIListLayout")
sl.Padding=UDim.new(0,3)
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

local function newPage(id)
local sf=Instance.new("ScrollingFrame")
sf.Size=UDim2.new(1,0,1,0)
sf.BackgroundTransparency=1
sf.BorderSizePixel=0
sf.ScrollBarThickness=3
sf.ScrollBarImageColor3=THEME.line
sf.CanvasSize=UDim2.new()
sf.AutomaticCanvasSize=Enum.AutomaticSize.Y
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
l.Text="  "..string.upper(txt)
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
l.Text=label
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
l.Text=label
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
b.Text=label
b.Font=Enum.Font.GothamBold
b.TextSize=12
b.TextColor3=THEME.text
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

local TABS={
{"ESP","Alvos"},
{"MOV","Mov"},
{"ANTI","Anti"},
{"FARM","Farm"},
{"COMBAT","Combat"},
{"ROLE","Role"},
{"PLAYER","Player"},
{"LOGS","Logs"},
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
b.Size=UDim2.new(1,0,0,36)
b.BackgroundColor3=Color3.fromRGB(29,32,39)
b.BorderSizePixel=0
b.Text=t[2]
b.Font=Enum.Font.GothamBold
b.TextSize=10
b.TextColor3=THEME.sub
b.LayoutOrder=i
b.Parent=sidebar
corner(b,8)
b.Activated:Connect(function() selectTab(t[1]) end)
end

-- ========== ESP
local pgE=newPage("ESP")
section(pgE,"NOMES")
toggle(pgE,"Nome","name")
toggle(pgE,"Role","role")
toggle(pgE,"Distancia","dist")
toggle(pgE,"HP Bar","hp")
section(pgE,"CAIXA")
local boxLbl=Instance.new("TextLabel")
boxLbl.Size=UDim2.new(1,0,0,14)
boxLbl.BackgroundTransparency=1
boxLbl.Font=Enum.Font.Gotham
boxLbl.TextSize=10
boxLbl.TextColor3=THEME.sub
boxLbl.TextXAlignment=Enum.TextXAlignment.Left
boxLbl.Text="  atual: "..cfg.box
boxLbl.Parent=pgE
local boxRow=Instance.new("Frame")
boxRow.Size=UDim2.new(1,0,0,30)
boxRow.BackgroundTransparency=1
boxRow.Parent=pgE
local bx=0
for _,m in ipairs({{"none","Off"},{"corpo","Corpo"},{"cantos","Cantos"},{"3d","3D"}}) do
local b=Instance.new("TextButton")
b.Size=UDim2.fromOffset(74,28)
b.Position=UDim2.fromOffset(bx,0)
b.BackgroundColor3=Color3.fromRGB(39,45,59)
b.BorderSizePixel=0
b.Text=m[2]
b.Font=Enum.Font.GothamBold
b.TextSize=10
b.TextColor3=THEME.text
b.Parent=boxRow
corner(b,7)
b.Activated:Connect(function()
cfg.box=m[1]
boxLbl.Text="  atual: "..m[1]
log("caixa: "..m[1])
end)
bx=bx+78
end
section(pgE,"LINHAS")
toggle(pgE,"Esqueleto","skeleton")
toggle(pgE,"Snapline","spline")
toggle(pgE,"Ponto na cabeca","dot")
section(pgE,"CORPO")
toggle(pgE,"Chams","chams")
toggle(pgE,"Cor por role","byrole")
section(pgE,"PERIGO")
toggle(pgE,"Revelar assassino","reveal")
section(pgE,"AJUSTE")
slider(pgE,"Distancia maxima","maxdist",200,4000,100)
slider(pgE,"Espessura","thickness",1,5,1)
section(pgE,"STATUS")
local statL=Instance.new("TextLabel")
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
button(pgE,"TESTE: renderiza NIGHT OK",function()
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
end,Color3.fromRGB(50,72,52))

-- ========== MOV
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

-- ========== ANTI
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

-- ========== FARM
local pgF=newPage("FARM")
section(pgF,"MOEDA")
toggle(pgF,"Coin ESP","coin_esp")
toggle(pgF,"Auto coletar","autocollect")
slider(pgF,"Raio de coleta","coinradius",20,600,20)
section(pgF,"AUTO FARM")
toggle(pgF,"Auto farm (subsolo)","autofarm")
slider(pgF,"Altura do subsolo","undery",-200,0,5)
section(pgF,"INFO")
local farmL=Instance.new("TextLabel")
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

-- ========== COMBAT
local pgC=newPage("COMBAT")
section(pgC,"ARMA")
toggle(pgC,"Auto equipar","autoequip")
toggle(pgC,"Auto golpe","autoswing")
section(pgC,"FUGA")
toggle(pgC,"Fugir do assassino","escape")
slider(pgC,"Raio de fuga","escape_radius",10,200,5)
section(pgC,"INFO")
local combL=Instance.new("TextLabel")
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

-- ========== ROLE
local pgR=newPage("ROLE")
section(pgR,"AJUDA POR PAPEL")
toggle(pgR,"Aimbot cabeca (HS)","headshot")
toggle(pgR,"Auto mira","aim")
toggle(pgR,"Auto atirar / golpear","autofire")
toggle(pgR,"Auto kill (TP + golpe)","autokill")
toggle(pgR,"Fugir do xerife","fleesheriff")
section(pgR,"AJUSTE")
slider(pgR,"Alcance da mira","aimdist",30,600,30)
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

-- ========== PLAYER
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
button(pgP,"Logar lista",function()
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
end)

-- ========== LOGS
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

-- ========== CONFIG
local pgS=newPage("CONFIG")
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
TweenService:Create(scale,TweenInfo.new(0.25,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Scale=target}):Play()
log("escala do menu: "..target)
end)
sx2=sx2+94
end

section(pgS,"SISTEMA")
button(pgS,"Reset ESP",function() clearESP(); clearCoins(); log("reset") end,Color3.fromRGB(70,50,50))
button(pgS,"Desligar tudo",function()
running=false
pcall(clearESP); pcall(clearCoins); pcall(stopFly)
pcall(function() gui:Destroy() end)
pcall(function() espGui:Destroy() end)
pcall(function() if blur then blur:Destroy() end end)
end,Color3.fromRGB(120,44,44))

-- ========== FLUTUANTE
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
log("Night v4 carregado")
log("place: "..tostring(game.PlaceId))
log("drawing: "..(HAS_DRAWING and "sim" or "nao"))
log("players: "..#Players:GetPlayers())
end

if FLUENT_OK then
local W=FLUENT_WINDOW
local function sec(t,name)
if not t then return nil end
local okk,res=pcall(function() return t:AddSection(name) end)
if okk and res then return res end
local okk2,res2=pcall(function() return t:AddSection(name,nil) end)
if okk2 then return res2 end
local okk3,res3=pcall(function() return t:AddLeftGroupbox(name) end)
if okk3 then return res3 end
return nil
end
local g=sec
local gR=sec
local function tog(group,key,title,def,cb)
if not group then return end
local info={
Title=title,
Default=def or false,
Callback=function(v)
cfg[key]=v
log(title..": "..tostring(v))
if cb then cb(v) end
end,
}
local okk=pcall(function() group:AddToggle(key,info) end)
if not okk then pcall(function() group:AddToggle(info) end) end
end
local function sld(group,key,title,minv,maxv,def,cb)
if not group then return end
local info={
Title=title,
Default=def or minv,
Min=minv,
Max=maxv,
Rounding=0,
Callback=function(v)
cfg[key]=v
if cb then cb(v) end
end,
}
local okk=pcall(function() group:AddSlider(key,info) end)
if not okk then pcall(function() group:AddSlider(info) end) end
end
local function btn(group,title,cb)
if not group then return end
local info={
Title=title,
Callback=function()
local okk,e=pcall(cb)
if not okk then log("erro: "..tostring(e)) end
end,
}
local okk=pcall(function() group:AddButton(title,info) end)
if not okk then pcall(function() group:AddButton(info) end) end
end
local function lbl(group,text)
if not group then return end
local okk=pcall(function() group:AddParagraph(text) end)
if not okk then
pcall(function() group:AddParagraph({Title=text,Content=""}) end)
end
if not okk then pcall(function() group:AddLabel(text) end) end
end
local function drop(group,key,title,values,def,cb)
if not group then return end
local info={
Title=title,
Values=values,
Default=def,
Multi=false,
Callback=function(v)
if cb then cb(v) end
end,
}
local okk=pcall(function() group:AddDropdown(key,info) end)
if not okk then pcall(function() group:AddDropdown(info) end) end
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
for _,pl in ipairs(Players:GetPlayers()) do
if pl~=LP then
local target=pl
btn(m5R,"TP: "..pl.Name,function()
local ch=myChar()
local tgt=target.Character and target.Character:FindFirstChild("HumanoidRootPart")
if ch and tgt then
ch:PivotTo(CFrame.new(tgt.Position+Vector3.new(0,4,0)))
log("tp -> "..target.Name)
end
end)
end
end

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
sld(f1,"coinradius","Raio de coleta",20,600,cfg.coinradius)
local f2=g(T.FARM,"Auto farm")
tog(f2,"autofarm","Auto farm (subsolo)",cfg.autofarm)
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
local c2=g(T.COMBAT,"Fuga")
tog(c2,"escape","Fugir do assassino",cfg.escape)
sld(c2,"escape_radius","Raio de fuga",10,200,cfg.escape_radius)

-- ROLE
local r1=g(T.ROLE,"Ajuda por papel")
lbl(r1,"deteccao automatica: se voce for sheriff mira no assassino, se for assassino mira em innocent/sheriff")
tog(r1,"headshot","Aimbot cabeca (HS)",cfg.headshot)
tog(r1,"aim","Auto mira",cfg.aim)
tog(r1,"autofire","Auto atirar / golpear",cfg.autofire)
tog(r1,"autokill","Auto kill (teleporte + golpe)",cfg.autokill)
tog(r1,"fleesheriff","Fugir do xerife (assassino)",cfg.fleesheriff)
local r2=g(T.ROLE,"Ajuste")
sld(r2,"aimdist","Alcance da mira",30,600,cfg.aimdist)
sld(r2,"killdist","Alcance do auto kill",5,60,cfg.killdist)
btn(r2,"Logar meu papel",function()
log("meu papel: "..getRole(LP))
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
end)

-- PLAYER
local p1=g(T.PLAYER,"Servidor")
lbl(p1,"clique em logar pra ver nome/role/tools")
btn(p1,"Logar lista",function()
for _,pl in ipairs(Players:GetPlayers()) do log(roleLine(pl)) end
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

-- CONFIG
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
btn(s3R,"Pequeno",function() setUIScale(0.8) end)
btn(s3R,"Medio",function() setUIScale(1) end)
btn(s3R,"Grande",function() setUIScale(1.15) end)

local s2R=gR(T.CONFIG,"Tema")
btn(s2R,"Escuro",function() pcall(function() Fluent:SetTheme("Dark") end) end)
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
