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

## Efeitos das habilidades (pixelfx)
Plugin `pixelfx` (patch-gg/pixelfx, MIT), instalado com
`/plugin marketplace add patch-gg/pixelfx` e `/plugin install pixelfx@pixelfx`.
A partir daqui, TODA habilidade nova usa esta base. Como funciona:
clonar `git clone https://github.com/patch-gg/pixelfx`; `node tools/list.mjs <palavra>` procura
entre os 244 efeitos prontos; `node tools/render.mjs <id> --sheet --opts '{"palette":[...]}'` gera
a folha PNG e o JSON em `records/<id>/`. Método: procurar um efeito pronto antes de criar,
recolorir pela paleta no lugar de editar código, e julgar sempre pelo contact.png, nunca pelo texto.
Para criar um novo: `docs/AUTHORING.md`, `node tools/new.mjs`, três rodadas de render e correção,
e `node tools/check.mjs <id>` no fim.

No jogo: `vfx.gd` toca as folhas de `art/vfx` (SHEETS tem quadros, tamanho, colunas, fps e pivô;
BY_JOB liga Q/E/R de cada classe a um efeito). combat.gd enfileira em `casts` quando a técnica sai,
main.gd consome a fila por quadro e display.gd desenha depois de `draw_set_transform(Vector2.ZERO)`,
nunca sob o deslocamento da câmera. Para acrescentar um efeito: exportar a folha para art/vfx,
registrar em SHEETS com os números que o JSON informa e apontar em BY_JOB.
As seis classes têm efeito em Q, E e R, e os chefes tocam `vfx.BOSS` ao liberar o ataque
(combat.gd enfileira slot 0 em release()). Paletas em uso: dourada (sagrado), sangue,
pálida (gelo) e podridão. Licença MIT em art/vfx.

## Contratos do guia (documento do estúdio)
Decisões travadas no documento de design, já no código:
- **Corrupção** = `act / 5`, uma curva só para paleta, podridão, auréolas e vila.
- **Escala**: comum 0,86x; elite 1,18x; chefe 1,7x do jogador (display.gd, `world()`).
  Props de cobertura nunca passam de 132 px, senão escondem o jogador.
- **Telegraph acima do HUD**: aviso de raio > 2 tiles (160 px) baixa o HUD para 55% e é
  redesenhado por cima (`big_warning`, `telegraph_over_hud`, `HUD_DIMMED` em display.gd).
  Ouro é cor de UI; vermelho saturado é cor de perigo. Nunca troque.
- **Podridão por ato**: `ROT_PER_100` em land.gd traz props por 100 tiles (0, 6, 12, 19, 25, 31).
- **Ato I travado**: zona de 120 s, 10 salas, pool completo de afixos desde o tier 1,
  e elite de arquétipo próprio (o Ostensório).
- **Pacing**: 96 a 144 s por zona, 7 a 9 encontros, no máximo dois elites seguidos.

## Passivas e talentos
Passivas de classe: `CLASS_PASSIVES` em forge.gd, três por classe, liberadas nos níveis 3, 12 e 22.
Cada uma empurra um mod `p_<chave>` para `result.mods`; combat.gd lê esses mods em `hit` e no abate.
Para criar uma, acrescente a linha e trate a chave nos dois lugares.
Aba de talentos (main.gd, `talents`): tudo vive dentro de `TREE_RECT`. Linhas passam por
`clip_line` (Liang-Barsky) e nós fora do retângulo são descartados, então nada invade as abas nem o
painel lateral. Arraste com o botão esquerdo ou do meio, roda amplia centrada no cursor
(`zoom_tree(step,foco)`), e `clamp_pan` impede o jogador de se perder longe do centro.
Hierarquia: atributo (círculo simples + glifo vetorial em `glyph`), notável (círculo ornamentado
com pontas) e pedra-chave (losango com aura quando alocada), decidida por `node_tier`.
Dados em talents.gd: glifos, pedras-chave (nome, bônus, restrição, lore, chave mecânica) e lore das
notáveis. A UI nunca escreve texto de talento: pede a `Talents.node_view`.
As seis pedras-chave são a última coroa de cada ramo; o efeito entra por `Talents.keystone_mod`,
que forge.gd empurra para `result.mods` como `k_iron`, `k_flesh`, `k_eye`, `k_void`, `k_pulse` e
`k_orbit`, lidos em combat.gd.

## Atalhos
Todo atalho vive em keybinds.gd, no padrão de Path of Exile 2: WASD anda, Espaço esquiva,
Q/E/R são técnicas, 1 e F usam o tônico, I bolsa, C vocação, P passivas, B inscrições,
J crônica, M mapa, Tab sobrepõe o minimapa, Esc fecha, F11 tela cheia, F10 silencia.
`Keybinds.is_action(tecla,"acao")`, `skill_slot`, `quick_slot` e `slot_label` são a interface;
main.gd não cita tecla nenhuma. Para remapear, troque só a lista em keybinds.gd, e o rótulo
no slot do HUD acompanha sozinho.

## HUD
A faixa inferior não tem fundo: o cenário aparece atrás, e o cabeçalho do ato e o rótulo das
técnicas usam `outlined()` (texto com contorno preto) em vez de caixa. No lugar da lista de
atalhos há um botão de menu compacto no centro. `CAM_ZOOM` em display.gd afasta a câmera (0,82).
Estilo PoE 2: orbe de vida à esquerda (com o anel de guarda por fora),
orbe de éter à direita, seis slots quadrados ao centro com moldura de bronze velho (#8c6d3f),
tecla no canto, custo de éter no rodapé e varredura radial de recarga (`sweep`). Os orbes usam
`orb()`, com líquido que oscila e aro ornamentado. Tooltip do slot nasce centralizado acima da
barra, com filete e joia. O centro da tela fica livre. O telegraph grande continua atenuando tudo isso para 55%.

## História
`PROLOGUE` em chronicle.gd traz um parágrafo por ato, mostrado na entrada da primeira zona de cada
ato. Os finais e as duas escolhas foram reescritos no tema. Os textos das 48 zonas ainda são os
antigos: essa reescrita continua na trilha D de TAREFAS.md.

## Habilidades
Cada classe tem mecânica própria em Q (combat.gd, `skill_q`), um rastro próprio em E e pulsos
em R (`pulses`). O rastro de E e os pulsos vivem em `match job` dentro de `skill_e` e `pulses`;
acrescente a classe ali em vez de criar função nova.
Q por classe: corrente que puxa e fratura (Templário), espinho que estilhaça em três lascas
(Sibila), corte que abre feridas e devolve vida (Flagelante), flecha que perfura e marca
(Caça-Serafins), cone que amaldiçoa e drena os já amaldiçoados (Coveiro), açoite que deixa o
chão em chamas (Inquisidora).
Cada uma das 18 técnicas aponta para um efeito em `vfx.BY_JOB`. Teste: tests/skills.gd, que
roda Q, E e R das seis classes e exige dano e efeito registrado.

## Chefes
`signature()` em combat.gd escolhe o golpe do regente (`stats.regent`, 0 a 5 = ato). Até a fase 2
sai o golpe de abertura; da fase 3 em diante, `late()`, mais longo e mais denso. Os nomes ficam em
`RITE_NAMES` (cuidado: já existe um `NAMES` de status no mesmo arquivo). Todo golpe novo avisa antes
pelo `warn()`, com pelo menos 0,45 s de antecedência, e `tests/bosses.gd` confere isso.

## Interface
`panel()` em display.gd é a base de toda caixa: cantos chanfrados, filete de ouro e brilho no topo.
`btn()` e `frame()` já usam. Para qualquer painel novo use `panel`, nunca `box` cru, e mantenha
texto em IVORY sobre fundo escuro, GOLD só para destaque e títulos.

## Skills consultadas
Pacote: `npx skills add gamedev-skills/awesome-gamedev-agent-skills`. Revisar antes de usar.
Consultada diretamente: game-ui-ux e frontend-design (interface) e pixelfx (efeitos; ver acima).
Úteis para as próximas etapas (instaladas, ainda não aplicadas a fundo): godot-gdscript,
godot-gdscript-headless-testing, godot-shaders, godot-animation, godot-ui-control,
game-visuals, game-feel, rpg, roguelike, procedural-gen.

## Arte dos inimigos
tools/fauna.cjs gera art/fauna0..6 (7 habitats x 5 papéis x 48 quadros); tools/abyss.cjs gera
art/pilgrims.png (chefes, ids 0-5 = regente do ato) e o cenário. Rodar da pasta ACIMA de Nadir/:
`node Nadir/tools/fauna.cjs` (precisa de @napi-rs/canvas). As funções halo/plume/stigma (fauna)
e regent (abyss) desenham auréola, asas e sangue, e a corrupção cresce com o índice do ato.
Os geradores conferem que nada sai da célula de 224x160, então mantenha as sobreposições dentro.

## Feito
Segundo golpe de cada regente na fase final,
Interface refeita (painel chanfrado, botões e molduras), moradores e corpos da vila variados,
efeito de crítico e de morte dos inimigos,
efeitos de pixelfx em Q, E e R das seis classes e no ataque dos chefes,
sangue e corpos no chão dos mapas de combate (land.gd, `_rot`, crescendo por ato),
Auréolas, asas rasgadas e chagas nos monstros e chefes (no atlas, com sangue animado no jogo),
Atos I–VI no mapa, Sem Fim ramificado, vila jogável, perks e tooltip, nomes de classes,
habilidades, itens e chefes, auréolas/asas/corrupção nos inimigos, aviso de vida baixa.

## Chão dos mapas
`_rot` em land.gd desenha poças e corpos por célula do piso, com quantidade ligada ao ato
(`_biome`). Nada ali pode usar `draw_set_transform`: a pintura corre sob o deslocamento da
câmera e qualquer reset desloca o resto da cena. Use polígonos, como `_pool`.

## Pendente
- Sprites próprios do herói (os monstros e chefes já têm auréola, asas e chagas no atlas)
- Padrões e ataques novos de chefe
- Textos de missões e narrativa no tema
