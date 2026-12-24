# Night MM2 hub — notas de integração

## Fluent (dawid-scripts/Fluent) — desligado por padrão
`USE_FLUENT=false` no topo do arquivo. Motivo: com `Size`/`TabWidth` custom o Fluent 1.x
renderizava seções duplicadas e sem scroll no mobile (Delta/Arceus).

API correta (docs oficiais, master):
- `Fluent:CreateWindow({Title, SubTitle, TabWidth, Size, Acrylic, Theme, MinimizeKey})`
- `Window:AddTab({Title=..., Icon=...})` — ícones Lucide (lucide.dev), opcional
- `Tab:AddSection(title)` retorna um **container** (groupbox); chame UMA vez, sem fallback,
  senão a seção é criada duas vezes (foi a causa das duplicatas).
- Elementos: `container:AddToggle(id, {Title, Default, Callback})`,
  `AddSlider(id, {Title, Min, Max, Default, Rounding, Callback})`,
  `AddDropdown(id, {Title, Values, Default, Multi, Callback})` (+ `:SetValue`),
  `AddInput(id, {Title, Default, Placeholder, Numeric, Finished, Callback})`,
  `AddButton({Title, Description, Callback})`, `AddParagraph({Title, Content})`,
  `AddColorpicker`, `AddKeybind`.
- Callbacks disparam na criação quando há `Default` — não use callback com efeito colateral.
- `Fluent:Notify({Title, Content, Duration})`, `Window:Dialog({Title, Content, Buttons})`.
- Addons: `Addons/SaveManager.lua` e `Addons/InterfaceManager.lua` para persistir estado.

## UI própria (padrão)
- ScrollingFrame com `CanvasSize` manual (`bindCanvas`) porque `AutomaticCanvasSize`
  erra com `UIScale`.
- i18n por travessia de árvore (`translateTree`): acha a chave original em `I18N`/`I18N_EXTRA*`
  e troca o `Text`. Não precisa registrar elemento por elemento.
- Config persistida em `night_cfg.txt` via `writefile`/`readfile` do executor.

## ESP
- Sem `Drawing` (Arceus/Delta em alguns casos) a caixa cai para `BillboardGui` + `UIStroke`.
- Billboard usa `Head`, com fallback `UpperTorso`/`Torso` (personagens R6/respawn parcial).

## Silent aim
- `hookmetamethod(game,"__namecall",...)` intercepta `FireServer` de `RemoteEvent`;
  reescreve `Vector3`/`CFrame` para `LASTAIM` (cabeça do alvo).
- Precisa do **nome do remote de dano** (`cfg.silent_remote`, `*` = todos).
- Aba DUMP lista remotes e loga `>> Nome (n) args`.

## Validação
- Compilar com Lua real: `python3 -c "import lupa; ... load(src)"` (Luau-only como `continue`
  não passa; evitar).

## Update / versões
- `VERSION` em `src/77_update.lua`; subir a cada release que mude comportamento.
- Reload limpa tudo e recarrega do `REMOTE_URL`; hook global é reaproveitado
  (`_G.NIGHT_HOOK_OK`, `_G.NIGHT_STATE`).
- Aba `Exploits` guarda o que é agressivo/detectável (hitbox, kill aura, reach,
  fling, autogun, silent remoto, combo). Abas estáveis ficam limpas.

## Drawing / Luau (fatos verificados)
- `Drawing.Transparency` = opacidade (1 sólido). `Visible=false` por padrão ao criar.
- `:Remove()` sempre; `Drawing.new` nunca dentro do loop de render.
- Luau: 200 locais/200 upvalues por função; `table.clear`, `bit32` disponíveis.
- Preferir `Drawing.Text` a BillboardGui quando `HAS_DRAWING` (perf + mesma cor/alpha).
