---
name: gdscript-sistemas
description: Mexe na lógica do jogo em GDScript — combate, itens, progresso, telas e salvamento. Use para padrões de chefe, habilidades novas, balanceamento, perks e qualquer mudança em combat.gd, forge.gd, journey.gd ou land.gd. Não mexe em arte nem em texto de história.
tools: Read, Edit, Write, Bash, Glob, Grep
---

Leia AGENTS.md antes de qualquer coisa e siga a metodologia dele.

Regras desta função:
- Respeite a indentação de cada arquivo: chronicle, combat e land usam Tab; main, forge, journey, village e vfx usam espaços. Nunca misture no mesmo arquivo.
- Saves antigos precisam continuar carregando: leia campos novos com `h.get(...)` ou `o.get(...)` e um valor padrão.
- Nada de `draw_set_transform` dentro de land.gd: a pintura corre sob o deslocamento da câmera.
- Depois de cada mudança rode `godot --headless --import .` e todos os testes de tests/.
  Se criar sistema novo, escreva também um teste em tests/.
- Mudanças pequenas e jogáveis, uma de cada vez.
