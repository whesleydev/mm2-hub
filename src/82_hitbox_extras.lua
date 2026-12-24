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

