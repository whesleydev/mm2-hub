-- NIGHT v4 | MM2 | Android
-- loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/USER/mm2-hub@main/lunar_mm2.lua"))()

print("[NIGHT] v5 iniciando")

local ok, err = pcall(function()

local Players   = game:GetService("Players")
local RunService= game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local Lighting  = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")

local USE_FLUENT=false
local Fluent=nil
local FLUENT_WINDOW=nil
local FLUENT_ERR=""
do
if USE_FLUENT then
print("[NIGHT] carregando fluent...")
local urls={
"https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua",
"https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Fluent.lua",
"https://raw.githubusercontent.com/dawid-scripts/Fluent/main/Fluent.lua",
}
for _,u in ipairs(urls) do
if not Fluent then
local okk,res=pcall(function()
return loadstring(game:HttpGet(u))()
end)
if okk and type(res)=="table" and res.CreateWindow then
Fluent=res
else
FLUENT_ERR=FLUENT_ERR.."| "..tostring(res):sub(1,70).." "
end
end
end
if Fluent then
local okw,werr=pcall(function()
FLUENT_WINDOW=Fluent:CreateWindow({
Title="NIGHT",
SubTitle="mm2 - mobile",
TabWidth=150,
Size=UDim2.fromOffset(470,340),
Acrylic=false,
Theme="Dark",
MinimizeKey=Enum.KeyCode.RightControl,
Transparency=0.15,
})
end)
if not okw then
FLUENT_WINDOW=nil
FLUENT_ERR=FLUENT_ERR.."| CreateWindow: "..tostring(werr)
end
end
end
end
local FLUENT_OK=(USE_FLUENT and Fluent~=nil and FLUENT_WINDOW~=nil)

local t0=os.clock()
while not Players.LocalPlayer and os.clock()-t0<10 do task.wait(0.1) end
local LP=Players.LocalPlayer
if not LP then error("LocalPlayer nulo") end
local Camera=Workspace.CurrentCamera

local running=true
_G.NIGHT_VERSION="6.4"
local LOGS={}
local function log(msg)
local s=tostring(msg)
local t=os.date("*t")
LOGS[#LOGS+1]=string.format("%02d:%02d:%02d  %s",t.hour,t.min,t.sec,s)
if #LOGS>1200 then table.remove(LOGS,1) end
print("[NIGHT] "..s)
end
local function try(f,...)
local okk,e=pcall(f,...)
if not okk then log("erro: "..tostring(e)) end
return okk,e
end

