# Night — arquitetura

Fonte modular em `src/`, artefato único gerado em `lunar_mm2.lua` (é o que o executor carrega).
`python3 build.py` concatena os módulos **em ordem de nome**; a saída é byte-idêntica à soma
das partes (concatenação pura, sem bundler), então todo `local` continua no mesmo escopo.

## Módulos (ordem = dependência)

| arquivo | responsabilidade |
|---|---|
| `00_boot` | serviços, loader do Fluent (desligado), tabela `cfg`, helpers de log/pcall |
| `10_theme` | paletas, `THEME` |
| `20_util` | `partOf/myChar/getRole/roleLine/allCoins/w2s/bodyLimits`, pool de ESP, billboards |
| `30_esp` | loop de ESP (Drawing + fallback Billboard), highlights |
| `40_movement` | fly (BodyVelocity + PlatformStand), noclip, ghost, jump |
| `50_anti` | anti-AFK, anti-void, anti-fling |
| `60_combat` | auto equip/swing, fuga, kill loop (mira, autofire, silent, autokill) |
| `70_role` | loop de role (alvo por papel, hitbox de mira, LASTAIM) |
| `75_config_io` | `saveCfg/loadCfg` (writefile/readfile) |
| `76_watchdog` | destrava personagem (PlatformStand/WalkSpeed/Anchored) |
| `77_update` | VERSION, check/apply update (hard unload + reload), toast |
| `80_dump` | `svcOf/remoteList/dumpRemotes`, hook `__namecall` (log + silent remoto) |
| `81_espdiag` | `espReason/espDebug` (por que um player não aparece) |
| `82_hitbox_extras` | hitbox, kill aura, reach, notifier, fling, autogun, follow |
| `83_players` | lista de players, modal (TP/ver/seguir/skin), descobrir funções |
| `84_farm` | auto farm, magnet de coleta, copy skin, coin ESP |
| `85_flypad` | pad SUBIR/DESCER |
| `90_i18n` | `I18N`, `I18N_EXTRA*`, `T`, `translateTree`, `applyLang` |
| `95_ui` | UI própria (abas, widgets, loop, boot) + bloco Fluent opcional + handler fatal |

## Contratos

- `cfg` é a única fonte de estado (persistida em `night_cfg.txt`).
- Loops de feature são `task.spawn` com `while running do pcall(...) end`; nada pode
  bloquear o loop principal (0.06–1s por iteração).
- UI só escreve em `cfg` e chama `log`; feature lê `cfg` — sem acoplamento direto.
- `LASTAIM` = posição da cabeça do alvo atual, usada pelo hook de silent.
- Nenhum efeito colateral em callback de criação (Fluent dispara `Default` no boot).

## ESP (aba Alvos)

`cfg` keys: `name role dist hp` (billboard), `box` (none/corpo/cantos/3d), `thickness`,
`boxfill boxfill_alpha`, `skeleton skel_thick`, `spline spline_origin spline_thick`,
`dot dot_size`, `chams cham_alpha cham_outline`, `maxdist`, `only_murderer`, `esp_hz`,
`text_size`, `esp_trans`, `byrole`, `col_murderer col_sheriff col_innocent color`.

- Cor por role: `espColor(role)`; assassino revelado sempre usa `col_murderer`.
- `esp_trans` vira `Drawing.Transparency` (0-100 → 0-1) em todas as primitivas.
- Sem `Drawing`: caixa/texto via BillboardGui + UIStroke (`boxAlt`).
- `esp_hz>0` limita o redraw (throttle por `dt` acumulado).

## Pesquisa aplicada (Drawing + Luau)

**Drawing** (docs sUNC / argon / Lynx / Apex):
- tipos: `Line, Square, Circle, Text, Image, Quad, Triangle`
- comum: `Visible Color Transparency ZIndex` + `:Remove()` / `:Destroy()`
- **`Transparency` é OPACIDADE** (1 = sólido) nos executores modernos — o inverso do Roblox.
  nosso `cfg.esp_trans` (0 = sólido) vira `op = 1 - v/100`.
- `Text`: `Text, Position, Size, Center, Outline, OutlineColor, Font(Drawing.Fonts), TextBounds`
- `Square`: `Position, Size, Filled, Thickness` (+`Rounding` em alguns)
- objetos nascem **invisíveis**; `Remove()` é obrigatório (não são Instances, não são GC'd)

**Luau** (docs oficiais): 200 locais/função, 200 upvalues, 255 registros, 2^23 constantes.
`table.clear` e `bit32` existem. Foi por isso que a UI em módulo único estourou 200 —
hoje cada aba vive em bloco `do..end`.

## Update

- `VERSION` em `src/77_update.lua` é a fonte de verdade; `_G.NIGHT_VERSION` espelha.
- `Buscar atualizacao` baixa `REMOTE_URL`, extrai `local VERSION="..."` e compara.
- `Atualizar agora`: `running=false` → limpa ESP/moedas/voo → destrói GUIs/blur →
  `loadstring(novo)` em thread nova. Hook `__namecall` é **reaproveitado** via
  `_G.NIGHT_HOOK_OK` + `_G.NIGHT_STATE` (cfg/hook/aim apontam para a instância nova).
- **Regra:** toda mudança de comportamento sobe `VERSION` (senão não detecta update).

## Build / validação

```
python3 build.py       # gera lunar_mm2.lua e compila com Lua real (lupa)
python3 tests/check.py # build + compile + invariantes
```

Regra: **só commitar se `tests/check.py` passar**. `continue` (Luau) não passa no
validador Lua 5.5 — evitar ou isolar.
