-- ================================ DUMP & SILENT HOOK
HOOK={on=false,silent=false,calls=0,installed=false}
local oldNamecall=nil

local function argStr(a)
local ty=typeof(a)
if ty=="Vector3" then return string.format("V3(%.1f,%.1f,%.1f)",a.X,a.Y,a.Z) end
if ty=="CFrame" then
local q=a.Position
return string.format("CF(%.1f,%.1f,%.1f)",q.X,q.Y,q.Z)
end
if ty=="Instance" then return a.ClassName..":"..a.Name end
if ty=="table" then local n=0 for _ in pairs(a) do n=n+1 end return "table("..n..")" end
if ty=="string" then
if #a>40 then return a:sub(1,40)..".." end
return a
end
return tostring(a)
end

_G.NIGHT_STATE={cfg=cfg,hook=HOOK,aim=function() return LASTAIM end}

local function installHook()
if HOOK.installed then return true end
if _G.NIGHT_HOOK_OK then
HOOK.installed=true
log("hook: reutilizando instancia existente")
return true
end
if not hookmetamethod or not getnamecallmethod then
log("hook: executor sem hookmetamethod")
return false
end
local ok=pcall(function()
oldNamecall=hookmetamethod(game,"__namecall",function(self,...)
local method=getnamecallmethod()
local st=_G.NIGHT_STATE
local hcfg=st and st.cfg or cfg
local hk=st and st.hook or HOOK
local aim=st and st.aim and st.aim() or LASTAIM
local okc,isRem=pcall(function() return self:IsA("RemoteEvent") end)
if method=="FireServer" and okc and isRem then
local args={...}
if hk.silent and aim and (hcfg.silent_remote=="*" or self.Name==hcfg.silent_remote) then
for i=1,#args do
local v=args[i]
if typeof(v)=="Vector3" then
args[i]=aim
elseif typeof(v)=="CFrame" then
args[i]=CFrame.lookAt(v.Position,aim)
end
end
hk.calls=hk.calls+1
end
if hk.on then
local parts={}
for i=1,#args do parts[i]=argStr(args[i]) end
log(">> "..self.Name.." ("..#args..") "..table.concat(parts,", "))
end
return oldNamecall(self,table.unpack(args))
end
return oldNamecall(self,...)
end)
end)
HOOK.installed=ok
_G.NIGHT_HOOK_OK=ok
log(ok and "hook instalado" or "hook falhou")
return ok
end

local function svcOf(n)
local ok,s=pcall(function() return game:GetService(n) end)
if not ok or typeof(s)~="Instance" then
s=game:FindFirstChild(n)
end
if typeof(s)=="Instance" then return s end
return nil
end

local function remoteList(filter)
local out={}
for _,svcName in ipairs({"ReplicatedStorage","Workspace","Players"}) do
local svc=svcOf(svcName)
if svc then
for _,d in ipairs(svc:GetDescendants()) do
if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
if filter=="" or string.find(string.lower(d.Name),string.lower(filter),1,true) then
out[#out+1]=d
end
end
end
end
end
return out
end

local function dumpRemotes(filter)
filter=filter or ""
local list=remoteList(filter)
log("=== REMOTES ("..#list..") filtro:'"..filter.."' ===")
for _,d in ipairs(list) do
log(d.ClassName.." | "..d:GetFullName())
end
if #list==0 then log("nada encontrado") end
return list
end

