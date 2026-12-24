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

