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

