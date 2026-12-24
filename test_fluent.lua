-- NIGHT | teste isolado do Fluent (sem o resto do script)
print("[TESTE] carregando fluent...")
local ok,F=pcall(function()
return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not F then print("[TESTE] fluent falhou:",F) return end
print("[TESTE] fluent ok, versao",F.Version)
local W=F:CreateWindow({Title="TESTE",SubTitle="so fluent",TabWidth=120,
Size=UDim2.fromOffset(360,300),Acrylic=false,Theme="Dark"})
local T=W:AddTab({Title="T",Icon="home"})
T:AddToggle("a",{Title="toggle teste",Default=false,Callback=function(v) print("[TESTE] toggle:",v) end})
T:AddSlider("b",{Title="slider teste",Default=50,Min=0,Max=100,Rounding=0,Callback=function(v) print("[TESTE] slider:",v) end})
T:AddButton({Title="botao teste",Callback=function() print("[TESTE] botao ok") end})
print("[TESTE] ui montada - mexa no jogo AGORA e diga se travou")
