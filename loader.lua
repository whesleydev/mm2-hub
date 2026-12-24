-- NIGHT loader (multi-mirror)
local urls={
"https://tinyurl.com/nightmm2",
}
for _,u in ipairs(urls) do
local ok,src=pcall(function() return game:HttpGet(u) end)
if ok and type(src)=="string" and #src>20000 then
local f=assert(loadstring(src))
task.spawn(f)
print("[NIGHT] carregado de "..u)
return
end
print("[NIGHT] falhou: "..u.." ("..tostring(src)..")")
end
warn("[NIGHT] nenhum espelho respondeu")
