# Night (mm2-hub) — memória do projeto

Repo = **um arquivo**: `main.lua`. Sem build, sem `src/`. Editar direto.

## UI — REGRA FIXA
- **Fluent é a UI oficial e permanece** até o He mandar trocar. Não desligar, não
  "simplificar pra UI própria", não sugerir migração sem pedido explícito.
- `USE_FLUENT=true` sempre.
- A UI própria (menu NIGHT caseiro) existe **apenas** como fallback automático
  quando o download do Fluent falha — não é opção estética.
- Seções: `AddSection` → `AddLeftGroupbox` → `AddRightGroupbox` (nessa ordem de
  tentativa). Se as três falharem, o elemento vai no próprio tab.
- Elementos: `AddToggle(id,{Title,Default,Callback})`, `AddSlider(id,{...,Min,Max,Rounding})`,
  `AddDropdown(id,{Title,Values,Default})`, `AddInput`, `AddButton({Title,Description,Callback})`,
  `AddColorPicker(id,{Title,Default,Callback})`, `AddParagraph`.
- `Fluent.Options.<id>:OnChanged(fn)` / `:SetValue(v)`; `Fluent:Notify({...})`.
- Janela responsiva via `Camera.ViewportSize`; `Acrylic=false` no mobile.

## Regras de código
- Luau: 200 locais / 200 upvalues por função → blocos `do..end` por página.
- `local X` **antes** de qualquer função que use X (bug do `T` em `regText`).
- `Drawing.Transparency` = **opacidade** (1 = sólido); `:Remove()` sempre;
  `Drawing.new` nunca dentro do render loop.
- Preferir `Drawing.Text`/`Square` a BillboardGui quando `HAS_DRAWING`.

## Versão / update
- `NIGHT_VER` no topo, `local VERSION` no módulo de update, `_G.NIGHT_VERSION`
  espelhando. Subir os três a cada release.
- Header/subtítulo mostra `vX.Y` — é como confirmar qual build está rodando.
- `REMOTE_URL` = `.../mm2-hub/main/main.lua`.

## Link
`https://tinyurl.com/nightmm2v2` → raw `main/main.lua` (cache CDN 5 min).
