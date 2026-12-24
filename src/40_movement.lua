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

