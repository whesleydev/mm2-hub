# Night — plano estruturado

## Fase 0 — base (feito)
- [x] fonte modular + build determinístico + validador Lua real
- [x] UI própria (Fluent off) com abas, escala, i18n por travessia
- [x] config save/load
- [x] watchdog de movimento + destravar

## Fase 1 — confiabilidade (agora)
- [ ] ESP: rodar `Diagnóstico ESP` em servidor cheio, corrigir casos "sem Character"
- [ ] farm: validar magnet (raio) sem teleporte visível
- [ ] fly: soltar botão não pode deixar `WalkSpeed=0`
- [ ] aceite: 10 min de uso sem erro no F9

## Fase 2 — silent aim real
- [ ] capturar nome+assinatura do remote de dano (aba Dump → hook log)
- [ ] mapear args (Vector3/CFrame/Instance) e escrever `FireServer` correto
- [ ] fallback: se assinatura mudar, cair no silent de câmera
- [ ] aceite: acerto sem mover a câmera, sem erro no console

## Fase 3 — combat por papel
- [ ] sheriff: auto-tiro no assassino (com lead de movimento)
- [ ] assassino: auto-faca em innocent mais próximo (sem TP visível)
- [ ] innocent: fuga + farm seguro
- [ ] aceite: cada papel tem 1 preset testado

## Fase 4 — polimento
- [ ] toasts de feedback (substituir dependência de log)
- [ ] temas (6) aplicados também nos strokes
- [ ] reduce de alocação no loop de ESP (cache de billboard)
