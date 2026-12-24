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

