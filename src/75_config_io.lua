-- ================================ CONFIG SAVE/LOAD
local CFG_FILE="night_cfg.txt"
local function encVal(v)
if type(v)=="string" then return '"'..v:gsub('"','')..'"' end
if type(v)=="boolean" or type(v)=="number" then return tostring(v) end
return "nil"
end

local function saveCfg()
if not writefile then log("sem writefile") return false end
local out={}
for k,v in pairs(cfg) do
if type(v)=="string" or type(v)=="boolean" or type(v)=="number" then
out[#out+1]=k.."="..encVal(v)
end
end
table.sort(out)
local ok=pcall(writefile,CFG_FILE,table.concat(out,"\n"))
log(ok and ("config salva ("..#out..")") or "falha ao salvar")
return ok
end

local function loadCfg()
if not (readfile and isfile and isfile(CFG_FILE)) then log("sem config salva") return false end
local ok,data=pcall(readfile,CFG_FILE)
if not ok or not data then log("falha ao ler") return false end
local n=0
for line in data:gmatch("[^\n]+") do
local k,v=line:match("^([%w_]+)=(.*)$")
if k and cfg[k]~=nil then
if v=="true" then cfg[k]=true
elseif v=="false" then cfg[k]=false
elseif tonumber(v) then cfg[k]=tonumber(v)
else cfg[k]=v:gsub('^"',''):gsub('"$','') end
n=n+1
end
end
log("config carregada ("..n..")")
return true
end

