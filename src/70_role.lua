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

