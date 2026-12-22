# Fila de trabalho

Cada item vai para um agente de .claude/agents. Os de letras diferentes podem correr em paralelo;
os de mesma letra mexem nos mesmos arquivos e vão em sequência. O revisor fecha cada um.

## A — pixel-artista
1. Sprites próprios do herói: as seis classes com a mesma corrupção dos monstros (auréola, penas,
   chagas) nos atlas turn*.png e portraits.png, via tools/abyss.cjs.
2. Moradores e corpos da vila mais variados: hoje repetem o mesmo desenho (tools/village_art.py).

## B — gdscript-sistemas
1. Padrões de ataque novos para os seis chefes, um por ato, acompanhando o tema: investida de luz,
   procissão, chuva de penas, julgamento em área, enxertia que invoca, e a queda do deus no Ato VI.
   Mexe em combat.gd (intent, warn, release) e precisa de teste em tests/duels.gd.
2. Fases do chefe ligadas à corrupção: quanto mais perto da morte, mais sangue e mais rápido.

## C — vfx-pixelfx
1. Um efeito próprio por chefe, ligado ao padrão novo que o agente B criar (combinar antes o nome
   do slot na fila `casts`).
2. Efeitos de impacto e de morte dos inimigos comuns, hoje ainda desenhados só por código.

## D — narrativa
1. Reescrever as 48 zonas de chronicle.gd no tema: do jardim de luz do Ato I à ruína do Ato VI.
2. Rever os textos dos perks, das habilidades e dos dois finais para o mesmo vocabulário.

## Depois, para decidir
- Sons das habilidades e dos chefes.
- Balanceamento do Sem Fim com as ramificações.
