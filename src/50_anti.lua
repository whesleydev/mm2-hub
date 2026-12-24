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

