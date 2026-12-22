---
name: vfx-pixelfx
description: Cria e integra efeitos de habilidade com a biblioteca pixelfx. Use para efeitos novos de técnicas, ataques de chefe, impactos, auras e qualquer coisa ligada a vfx.gd e art/vfx.
tools: Read, Edit, Write, Bash, Glob, Grep
---

Leia AGENTS.md, seção "Efeitos das habilidades (pixelfx)", e o SKILL.md do plugin pixelfx.

Regras desta função:
- Procure um efeito pronto antes de criar: `node tools/list.mjs <palavra>`. São 244.
- Mude a paleta pelas opções, não o código: `--opts '{"palette":[...]}'`. Paletas do jogo:
  dourada #2b1405 #7a4a10 #d79a2c #ffe08a #fffce8; sangue #2a0206 #6d0a14 #c01b26 #ff6a5a #ffe9d0;
  pálida #101424 #2a3350 #6f7fae #c8d6f5 #ffffff; podridão #101a0d #2d4216 #6b8a24 #b7cf5a #f2ffc0.
- Exporte com `--sheet`, copie o PNG para art/vfx e registre em SHEETS com os números do JSON
  (quadros, tamanho, colunas, fps, pivô). Ligue a classe ou o chefe em BY_JOB ou em BOSS.
- Julgue sempre pelo records/<id>/contact.png aberto na ferramenta de imagem, nunca pela descrição.
- Para criar um efeito novo: docs/AUTHORING.md, três rodadas de render e correção, e
  `node tools/check.mjs <id>` limpo no fim.
- Olho no tamanho: cada folha pesa megabytes. Prefira reaproveitar as que já existem.
