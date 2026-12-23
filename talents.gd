extends RefCounted
## Dados das Constelações, separados da renderização.
##
## main.gd desenha; aqui ficam nomes, tipos, ícones, bônus, restrições e lore.
## Para criar ou mexer num talento, edite só este arquivo.

# Tipos de nó, na hierarquia do gênero.
enum { MINOR, NOTABLE, KEYSTONE }

const TYPE_NAME: Array = ["ATRIBUTO", "NOTÁVEL", "PEDRA-CHAVE"]
const TYPE_COLOR: Array = ["a9b4c6", "c9a357", "d2543f"]

## Glifo de cada atributo, no lugar das siglas de duas letras.
## Índice igual ao de STAT em forge.gd:
## 0 Poder, 1 Vigor, 2 Crítico, 3 Têmpera, 4 Canal, 5 Alcance, 6 Preparo, 7 Movimento.
const GLYPH: Array = ["espada", "coracao", "mira", "escudo", "orbe", "arco", "ampulheta", "bota"]

## Pedras-chave, uma por ramo. Poder grande com um preço real.
## [nome, bônus, restrição, lore, chave mecânica]
const KEYSTONES: Array = [
	[
		"Couraça Votiva",
		"Mais 25% de vida máxima. A armadura conta em dobro contra golpes de perto.",
		"Você não causa acertos críticos.",
		"Vestiram o santo de ferro para que não fugisse do próprio milagre.",
		"k_iron",
	],
	[
		"Carne Sacramental",
		"Regenera 2% da vida máxima por segundo, sem parar.",
		"Tônicos não curam mais nada.",
		"A ferida que não fecha é a única que nunca precisa ser aberta de novo.",
		"k_flesh",
	],
	[
		"Olho Distante",
		"Mais 35% de dano contra alvos a mais de 260 unidades.",
		"Menos 30% de dano contra alvos a menos de 140 unidades.",
		"O serafim cego mirava pelo som. Nunca errou o que estava longe.",
		"k_eye",
	],
	[
		"Hemorragia do Vazio",
		"35% do dano recebido vira sangramento lento em vez de golpe imediato.",
		"Sua redução de dano por armadura cai pela metade.",
		"A morte não foi cancelada. Foi parcelada.",
		"k_void",
	],
	[
		"Pulso Contínuo",
		"Em movimento, suas técnicas não custam éter.",
		"Parado, elas custam o dobro e a recarga anda 40% mais devagar.",
		"A procissão não para. Quem para é enterrado onde parou.",
		"k_pulse",
	],
	[
		"Órbita Estreita",
		"Mais 45% de dano em área.",
		"O alcance de todas as áreas encolhe 30%.",
		"Rezaram tão perto do altar que a bênção só pegou em quem estava ajoelhado.",
		"k_orbit",
	],
]

## Lore curta das notáveis (as coroas), na ordem de CROWNS em forge.gd.
const CROWN_FLAVOR: Array = [
	"A lança é só uma oração com pressa.",
	"Toda couraça tem uma fresta: a do santo fica no peito.",
	"O aço lembra quem o dobrou.",
	"Duelar com um deus é duelar com a própria voz.",
	"O último fôlego é o mais honesto.",
	"Sangue frio é só sangue que já desistiu de gritar.",
	"Nasceu de novo dentro da própria armadura.",
	"Pagaram o enterro com a moeda que ele tinha na boca.",
	"A primeira luz do dia também cega.",
	"Fio de prata costura o que a fé rasgou.",
	"Quem não se mexe vira estátua, e estátuas enxergam tudo.",
	"A cicatriz é o nome que o corpo escolheu.",
	"O que apodrece devagar apodrece melhor.",
	"Cantaram a missa inteira sem respirar.",
	"O eclipse interno dura o que a dúvida durar.",
	"Nem toda vela acesa é oferenda: algumas são aviso.",
	"Trocaram as mãos pelas asas e esqueceram de descer.",
	"A pena cai mais devagar que o corpo.",
	"Mediu a distância pelo tempo que o grito leva.",
	"A corda do arco tem o mesmo som do sino rachado.",
	"Girar é a forma mais lenta de fugir.",
	"O compasso não aponta o norte, aponta a fome.",
	"Todo círculo fechado é uma cela.",
	"Dançaram ao redor do poço até o poço responder.",
]


## Dados de exibição do nó, já no formato que a UI desenha.
## kind vem de passive(i): [-2,coroa] coroa, [-1,runa] inscrição, [atributo,valor].
static func node_view(kind: Array, crowns: Array, runes: Array, infos: Array, stat_names: Array, bonus_text: String) -> Dictionary:
	if kind[0] == -2:
		var crown_id: int = kind[1]
		var branch: int = crown_id >> 2
		# A última coroa de cada ramo é a pedra-chave daquele ramo.
		if crown_id % 4 == 3 and branch < KEYSTONES.size():
			var k: Array = KEYSTONES[branch]
			return {
				type = KEYSTONE,
				name = k[0],
				bonus = k[1],
				penalty = k[2],
				flavor = k[3],
				mod = k[4],
			}
		return {
			type = NOTABLE,
			name = crowns[crown_id][0],
			bonus = crowns[crown_id][1],
			penalty = "",
			flavor = CROWN_FLAVOR[crown_id] if crown_id < CROWN_FLAVOR.size() else "",
			mod = "",
		}
	if kind[0] == -1:
		return {
			type = NOTABLE,
			name = runes[kind[1]],
			bonus = infos[kind[1]],
			penalty = "",
			flavor = "",
			mod = "",
		}
	return {
		type = MINOR,
		name = stat_names[kind[0]],
		bonus = bonus_text,
		penalty = "",
		flavor = "",
		mod = "",
	}


## Mod mecânico de uma coroa, ou string vazia quando ela não é pedra-chave.
static func keystone_mod(crown_id: int) -> String:
	if crown_id % 4 == 3 and (crown_id >> 2) < KEYSTONES.size():
		return KEYSTONES[crown_id >> 2][4]
	return ""
