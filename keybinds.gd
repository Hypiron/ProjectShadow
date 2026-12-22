extends RefCounted
## Mapa central de teclas, no padrão ergonômico de Path of Exile 2.
##
## Para mudar um atalho, troque a tecla aqui: nada mais no projeto precisa saber
## qual tecla faz o quê. Cada ação aceita uma lista, então uma ação pode ter
## tecla principal e alternativa (por exemplo, interagir em F ou V).
##
## Uso:
##     if Keybinds.is_action(k,"dodge"): ...
##     var slot := Keybinds.skill_slot(k)   # -1 quando a tecla não é de técnica

# --- movimento ---------------------------------------------------------------
const MOVE_UP: Array = [KEY_W]
const MOVE_DOWN: Array = [KEY_S]
const MOVE_LEFT: Array = [KEY_A]
const MOVE_RIGHT: Array = [KEY_D]

# --- ações de combate --------------------------------------------------------
## Ordem fixa: a posição na lista é o índice do slot no HUD e em combat.gd.
## 0 ataque básico (botão esquerdo), 1 Q, 2 E, 3 R, 4 esquiva, 5 tônico.
const SKILL_SLOTS: Array = [
	[],                      # slot 0: botão esquerdo do mouse, tratado à parte
	[KEY_Q],
	[KEY_E],
	[KEY_R],
	[KEY_SPACE],
	[KEY_F],
]

## Barra secundária: Ctrl + a mesma tecla. Reservada para a próxima leva de técnicas.
const SECONDARY_MODIFIER: Key = KEY_CTRL
const SECONDARY_SLOTS: Array = [[KEY_Q], [KEY_E], [KEY_R], [KEY_T]]

# --- itens de acesso rápido --------------------------------------------------
## Frascos em 1 a 5. Hoje o jogo tem um tônico só, então 1 e F fazem o mesmo.
const QUICK_SLOTS: Array = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]

# --- mundo -------------------------------------------------------------------
const INTERACT: Array = [KEY_V, KEY_F]
const PICKUP: Array = [KEY_G]
const HIGHLIGHT: Array = [KEY_ALT]

# --- janelas -----------------------------------------------------------------
const PANEL_INVENTORY: Array = [KEY_I]
const PANEL_CHARACTER: Array = [KEY_C]
const PANEL_PASSIVES: Array = [KEY_P, KEY_T]
const PANEL_SKILLS: Array = [KEY_G]
const PANEL_MAP: Array = [KEY_M, KEY_U]
const PANEL_JOURNAL: Array = [KEY_J]
const MAP_OVERLAY: Array = [KEY_TAB]
const CLOSE: Array = [KEY_ESCAPE]
const CONFIRM: Array = [KEY_ENTER, KEY_SPACE]

# --- sistema -----------------------------------------------------------------
const FULLSCREEN: Array = [KEY_F11]
const MUTE: Array = [KEY_F10]
const ZOOM_IN: Array = [KEY_EQUAL, KEY_KP_ADD]
const ZOOM_OUT: Array = [KEY_MINUS, KEY_KP_SUBTRACT]

## Nome da ação (minúsculo) para a lista de teclas, usado por is_action.
const ACTIONS: Dictionary = {
	"interact": INTERACT,
	"pickup": PICKUP,
	"highlight": HIGHLIGHT,
	"inventory": PANEL_INVENTORY,
	"character": PANEL_CHARACTER,
	"passives": PANEL_PASSIVES,
	"skills": PANEL_SKILLS,
	"map": PANEL_MAP,
	"journal": PANEL_JOURNAL,
	"map_overlay": MAP_OVERLAY,
	"close": CLOSE,
	"confirm": CONFIRM,
	"fullscreen": FULLSCREEN,
	"mute": MUTE,
	"zoom_in": ZOOM_IN,
	"zoom_out": ZOOM_OUT,
	"dodge": [KEY_SPACE],
}


## Verdadeiro quando a tecla pertence à ação. Ação desconhecida devolve false
## em vez de quebrar, para um atalho removido não derrubar o jogo.
static func is_action(key: int, action: String) -> bool:
	var keys: Array = ACTIONS.get(action, [])
	return key in keys


## Índice do slot de técnica da tecla, ou -1. O slot 0 (ataque básico) fica
## com o mouse e nunca é devolvido aqui.
static func skill_slot(key: int) -> int:
	for i in range(1, SKILL_SLOTS.size()):
		if key in SKILL_SLOTS[i]:
			return i
	return -1


## Índice do frasco (0 a 4) da tecla, ou -1.
static func quick_slot(key: int) -> int:
	return QUICK_SLOTS.find(key)


## Rótulo curto da tecla para desenhar no canto do slot do HUD.
static func label_for(key: int) -> String:
	match key:
		KEY_SPACE: return "ESP"
		KEY_ESCAPE: return "ESC"
		KEY_TAB: return "TAB"
		KEY_CTRL: return "CTRL"
		KEY_ALT: return "ALT"
		_: return OS.get_keycode_string(key)


## Rótulo do slot de técnica, já pronto para o HUD.
static func slot_label(slot: int) -> String:
	if slot == 0:
		return "M1"
	var keys: Array = SKILL_SLOTS[slot] if slot < SKILL_SLOTS.size() else []
	return label_for(keys[0]) if not keys.is_empty() else ""
