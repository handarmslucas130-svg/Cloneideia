# CastleCombatHUD.gd
extends Control
class_name CastleCombatHUD

signal skill_requested(skill_index: int)

@onready var bars := {
	"owner_hp": %OwnerHPBar,
	"owner_mp": %OwnerMPBar,
	"owner_sp": %OwnerSPBar,
	"adversary_hp": %AdversaryHPBar,
	"adversary_mp": %AdversaryMPBar,
	"adversary_sp": %AdversarySPBar,
}

@onready var bar_values := {
	"owner_hp": %OwnerHPValue,
	"owner_mp": %OwnerMPValue,
	"owner_sp": %OwnerSPValue,
	"adversary_hp": %AdversaryHPValue,
	"adversary_mp": %AdversaryMPValue,
	"adversary_sp": %AdversarySPValue,
}

@onready var drops_grid: GridContainer = %DropsGrid

var bar_tweens: Dictionary = {}


func _ready() -> void:
	drops_grid.columns = 7
	_connect_skill_buttons()


# Informações do castelo e do proprietário.
func update_castle(
	castle_name: String,
	castle_level: int,
	owner_name: String,
	defense: int,
	available_hours: int
) -> void:
	%CastleName.text = castle_name
	%CastleLevel.text = "Nível %d" % castle_level
	%OwnerName.text = owner_name
	%CastleDefense.text = "DEF %d" % defense
	%Availability.text = "Disponível por %d h" % available_hours


# Informações de cada personagem.
# side deve ser "owner" ou "adversary".
# stats deve conter ATK, MAG, DEF, INT, CRIT e SOR.
func update_character(
	side: String,
	character_name: String,
	level: int,
	portrait: Texture2D,
	stats: Dictionary
) -> void:
	var name_label: Label
	var level_label: Label
	var portrait_node: TextureRect
	var stat_labels: Dictionary

	if side == "owner":
		name_label = %OwnerName
		level_label = %OwnerLevel
		portrait_node = %OwnerIcon
		stat_labels = {
			"ATK": %OwnerATK,
			"MAG": %OwnerMAG,
			"DEF": %OwnerDEF,
			"INT": %OwnerINT,
			"CRIT": %OwnerCRIT,
			"SOR": %OwnerSOR,
		}
	elif side == "adversary":
		name_label = %AdversaryName
		level_label = %AdversaryLevel
		portrait_node = %AdversaryIcon
		stat_labels = {
			"ATK": %AdversaryATK,
			"MAG": %AdversaryMAG,
			"DEF": %AdversaryDEF,
			"INT": %AdversaryINT,
			"CRIT": %AdversaryCRIT,
			"SOR": %AdversarySOR,
		}
	else:
		push_warning("Lado inválido: use 'owner' ou 'adversary'.")
		return

	name_label.text = character_name
	level_label.text = "Nível %d" % level
	portrait_node.texture = portrait

	for stat_name in stat_labels:
		stat_labels[stat_name].text = "%s %s" % [
			stat_name,
			str(stats.get(stat_name, 0))
		]


# Atualiza e anima HP, MP ou SP.
# Exemplo: set_resource("owner", "hp", 850, 1000)
func set_resource(
	side: String,
	resource: String,
	current: float,
	maximum: float
) -> void:
	var key := "%s_%s" % [side, resource]

	if not bars.has(key):
		push_warning("Barra não encontrada: " + key)
		return

	var bar: ProgressBar = bars[key]
	var value_label: Label = bar_values[key]
	var safe_maximum := maxf(maximum, 1.0)
	var target := clampf(current, 0.0, safe_maximum)

	bar.max_value = safe_maximum
	value_label.text = "%d / %d" % [roundi(target), roundi(safe_maximum)]

	# Interrompe a animação anterior da mesma barra.
	if bar_tweens.has(key) and is_instance_valid(bar_tweens[key]):
		bar_tweens[key].kill()

	var tween := create_tween()
	bar_tweens[key] = tween
	tween.tween_property(bar, "value", target, 0.35) \
		.set_trans(Tween.TRANS_CUBIC) \
		.set_ease(Tween.EASE_OUT)


# Atualiza os 14 espaços de drops.
# Cada item pode ser: {"icon": Texture2D, "quantity": 3}
func update_drops(items: Array) -> void:
	if drops_grid.get_child_count() != 14:
		push_warning("DropsGrid precisa ter exatamente 14 slots.")
		return

	for i in range(14):
		var slot := drops_grid.get_child(i)
		var icon: TextureRect = slot.get_node("Icon")
		var quantity: Label = slot.get_node("Quantity")

		icon.texture = null
		quantity.text = ""

		if i < items.size():
			var item: Dictionary = items[i]
			icon.texture = item.get("icon") as Texture2D
			quantity.text = str(item.get("quantity", ""))


# Liga os botões Skill1 a Skill8 ao sinal skill_requested.
func _connect_skill_buttons() -> void:
	for i in range(1, 9):
		var button := get_node_or_null("%Skill" + str(i)) as Button
		if button:
			button.pressed.connect(_on_skill_pressed.bind(i))


func _on_skill_pressed(skill_index: int) -> void:
	skill_requested.emit(skill_index)
