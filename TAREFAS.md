# Fila de trabalho

Cada item vai para um agente de .claude/agents. Os de letras diferentes podem correr em paralelo;
os de mesma letra mexem nos mesmos arquivos e vão em sequência. O revisor fecha cada um.

Os contratos do guia (escala, telegraph acima do HUD, podridão por ato, ato I travado)
já estão no código e no AGENTS.md. O que segue é o que falta deles.

## A — pixel-artista
1. Sprites próprios do herói: as seis classes com a mesma corrupção dos monstros (auréola, penas,
   chagas) nos atlas turn*.png e portraits.png, via tools/abyss.cjs.
3. O Ostensório: elite de arquétipo próprio do ato I, silhueta radial e flutuante, custódia aberta
   no peito, auréola partida. Silhueta nova em fauna.cjs, não recolorização de outro papel.
2. ~~Moradores e corpos da vila variados~~ — feito.

## B — gdscript-sistemas
1. ~~Segundo golpe por regente na fase 3~~ — feito (`late()` em combat.gd, tests/bosses.gd).
2. Fases do chefe ligadas à corrupção: quanto mais perto da morte, mais sangue e mais rápido.

## C — vfx-pixelfx
1. Um efeito próprio por regente, ligado ao golpe de `late()` (hoje todos usam `vfx.BOSS`).
3. Rebalancear: as técnicas novas encurtaram os duelos de 10-24 s para 6-17 s (tests/duels.gd).
2. ~~Impacto crítico e morte dos inimigos~~ — feito (vfx.CRIT e vfx.DEATH, slots -1 e -2).

## E — gdscript-sistemas (contratos do guia)
1. Zona do ato I em 120 s: ajustar o grafo de land.gd para 10 salas e validar o pacing
   (96 a 144 s, 7 a 9 encontros, no máximo dois elites seguidos).
2. Validador de contrato de zona, no espírito do ZoneContractValidator do documento:
   recusa afixo fora do bioma ou do tier antes de carregar, e cai no mapa de fallback.

## D — narrativa
1. Reescrever as 48 zonas de chronicle.gd no tema: do jardim de luz do Ato I à ruína do Ato VI.
2. Rever os textos dos perks, das habilidades e dos dois finais para o mesmo vocabulário.

## Depois, para decidir
- Sons das habilidades e dos chefes.
- Balanceamento do Sem Fim com as ramificações.
