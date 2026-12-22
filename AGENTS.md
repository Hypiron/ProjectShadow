# Nadir • A Fome do Firmamento — guia para agentes e colaboradores

ARPG 2D em GDScript (Godot 4.8, renderer gl_compatibility, 1280x720). Idioma do jogo: português.
Tema: **santidade corrompida**. Deuses encobertos por luz; a cada ato surgem mácula, sangue, cadáveres e ruína.

## Mapa do código
Herança: forge.gd → journey.gd → display.gd → main.gd (cena main.tscn).
- forge.gd: classes, habilidades, itens (roll/attributes), salvamento (user://pilgrims.dat)
- journey.gd: estados de tela (page), progresso (h.zone, h.top), Sem Fim (h.depth, h.col, h.open)
- display.gd: mundo, HUD, tooltip, auréola/asas dos inimigos (sanctity)
- main.gd: menus, vila (walk/sanctuary), mapa dos atos (atlas), entrada
- village.gd: vila isométrica, luz, sombras, VFX. Sprites em art/village (sufixo _0 puro, _1 corrompido)
- relics.gd: perks (Seráfico tem 1, Divindade Caída tem 2) e Poder do item
- combat.gd, land.gd, motion.gd, chronicle.gd: combate, mapas, animação, textos

## Metodologia
1. Sincronizar (git pull) antes de mudar.
2. Mudanças pequenas e jogáveis; preservar saves antigos (usar h.get / o.get com padrão).
3. Rodar os testes: `godot --headless --import .` e `godot --headless --script tests/<nome>.gd`
   (arsenal, depths, directions, domains, duels, motion, pilgrimage, relics, smoke, story, terrain).
4. Mudanças visuais: rodar com janela (ou xvfb) e conferir uma captura.
5. Atualizar este arquivo.

## Indentação (causa de falhas no passado)
Cada arquivo usa um só estilo. chronicle, combat e land usam Tab; main, forge, journey e village usam espaços.
display.gd usa espaços. Nunca misturar no mesmo arquivo.

## Arte
Pixel art com contorno escuro, 3 tons e luz pela esquerda. Gerar com `python3 tools/village_art.py` (Pillow).
Projeção do mundo: iso(p) = (x, y * 0.55). Filtro nearest.

## Skills consultadas
Pacote: `npx skills add gamedev-skills/awesome-gamedev-agent-skills`. Revisar antes de usar.
Consultada diretamente: game-ui-ux (HUD e menus, parcial).
Úteis para as próximas etapas (instaladas, ainda não aplicadas a fundo): godot-gdscript,
godot-gdscript-headless-testing, godot-shaders, godot-animation, godot-ui-control,
game-visuals, game-feel, rpg, roguelike, procedural-gen.

## Feito
Atos I–VI no mapa, Sem Fim ramificado, vila jogável, perks e tooltip, nomes de classes,
habilidades, itens e chefes, auréolas/asas/corrupção nos inimigos, aviso de vida baixa.

## Pendente
- Sprites próprios para heróis, monstros e chefes (hoje: arte original com efeitos por cima)
- Novas habilidades e padrões de chefe (só os nomes mudaram)
- Textos de missões e narrativa no tema
- Cadáveres e podridão nos mapas de combate
- Moradores e corpos da vila mais variados
