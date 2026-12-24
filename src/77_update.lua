-- ================================ UPDATE (auto reload)
local VERSION="6.2"
local REMOTE_URL="https://raw.githubusercontent.com/whesleydev/mm2-hub/main/lunar_mm2.lua"
local pendingUpdate=nil

local function fetchRemote()
local sep=string.find(REMOTE_URL,"?") and "&" or "?"
local ok,body=pcall(function() return game:HttpGet(REMOTE_URL..sep.."t="..tostring(os.time())) end)
if not ok or type(body)~="string" or #body<2000 then
return nil,tostring(body)
end
return body
end

local function remoteVersion(body)
return body:match('local VERSION="([^"]+)"')
end

local function toast(txt,color)
pcall(function()
local sg=NIGHT_GUI or espGui
if not sg then return end
local l=Instance.new("TextLabel")
l.Size=UDim2.new(1,-24,0,38)
l.Position=UDim2.new(0,12,0,60)
l.BackgroundColor3=color or Color3.fromRGB(26,30,38)
l.BackgroundTransparency=0.05
l.BorderSizePixel=0
l.Font=Enum.Font.Code
l.TextSize=11
l.TextWrapped=true
l.TextColor3=Color3.new(1,1,1)
l.Text="  "..txt
l.TextXAlignment=Enum.TextXAlignment.Left
l.Parent=sg
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=l
task.delay(6,function() if l then l:Destroy() end end)
end)
end

local function hardUnload()
running=false
pcall(function() if clearESP then clearESP() end end)
pcall(function() if clearCoins then clearCoins() end end)
pcall(function() if stopFly then stopFly() end end)
pcall(function() if unlockChar then unlockChar() end end)
pcall(function() if espGui then espGui:Destroy() end end)
pcall(function() if NIGHT_GUI then NIGHT_GUI:Destroy() end end)
pcall(function() if FLUENT_WINDOW then FLUENT_WINDOW:Destroy() end end)
pcall(function()
local b=Lighting:FindFirstChild("NightBlur")
if b then b:Destroy() end
end)
log("update: recursos antigos encerrados")
end

local function checkUpdate(quiet)
local body,err=fetchRemote()
if not body then
if not quiet then log("update: falha ao buscar ("..tostring(err)..")") toast("update: falha ao buscar",Color3.fromRGB(60,26,26)) end
return nil
end
local rv=remoteVersion(body)
log("versao local: "..VERSION.." | remota: "..tostring(rv))
if rv and rv~=VERSION then
pendingUpdate=body
if not quiet then
log("update disponivel: "..rv)
toast("nova versao "..rv.." disponivel - Config > Atualizar agora",Color3.fromRGB(30,58,40))
end
return rv
end
pendingUpdate=nil
if not quiet then log("sem atualizacao (ja na "..VERSION..")") toast("ja esta atualizado ("..VERSION..")") end
return nil
end

local function applyUpdate()
local body=pendingUpdate or fetchRemote()
if not body then log("update: nada para aplicar") return false end
log("update: aplicando...")
hardUnload()
task.wait(0.3)
local f,e=loadstring(body)
if not f then log("update: erro de compile: "..tostring(e)) return false end
local okk,err=pcall(f)
log(okk and "update: nova versao carregada" or ("update: erro ao executar: "..tostring(err)))
return okk
end
