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

