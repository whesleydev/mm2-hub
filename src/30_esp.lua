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
