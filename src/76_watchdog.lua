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

