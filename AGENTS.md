# Night (mm2-hub)

Repo = **um arquivo**: `main.lua`. Não existe build, não existe `src/`. Editar direto.

## Regras
- Luau: 200 locais / 200 upvalues por função → páginas da UI em blocos `do..end`.
- `Drawing.Transparency` = **opacidade** (1 = sólido). `:Remove()` sempre.
- `local X` declarado **antes** de qualquer função que o use (bug do `T` em `regText`).
- `VERSION` (topo de main.lua) sobe a cada release; `_G.NIGHT_VERSION` espelha; o
  header mostra `vX.Y` — é como confirmar qual build está rodando.
- `REMOTE_URL` aponta para `.../main/main.lua` (usado pelo "Buscar atualizacao").
- `USE_FLUENT=false` — UI é a própria (menu NIGHT), Fluent é só fallback legado.

## Link
`https://tinyurl.com/nightmm2v2` → raw `main/main.lua` (cache CDN 5 min).
