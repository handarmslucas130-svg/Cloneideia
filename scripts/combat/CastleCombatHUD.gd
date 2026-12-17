extends Control
class_name CastleCombatHUD

signal skill_requested(skill_index: int)
signal return_requested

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
var _skill_buttons: Array[TextureButton] = []
var _skill_cooldown_labels: Array[Label] = []
var _skill_cooldown_overlays: Array[ColorRect] = []
var _skill_cooldowns: Array[float] = []
var _skill_owner: CharacterStats
var _skill_data: Array = []
var _skills_enabled := false
var _icon_material: ShaderMaterial


func _ready() -> void:
	drops_grid.columns = 7
	_connect_skill_buttons()
	_create_icon_material()
	_create_background_panels()
	_configure_layout()
	get_viewport().size_changed.connect(_configure_layout)


func _process(delta: float) -> void:
	for index in range(_skill_cooldowns.size()):
		if _skill_cooldowns[index] <= 0.0:
			continue
		_skill_cooldowns[index] = maxf(_skill_cooldowns[index] - delta, 0.0)
		_skill_cooldown_labels[index].text = str(ceili(_skill_cooldowns[index])) if _skill_cooldowns[index] > 0.0 else ""
		_skill_cooldown_labels[index].visible = _skill_cooldowns[index] > 0.0
		_skill_cooldown_overlays[index].visible = _skill_cooldowns[index] > 0.0
	_update_skill_button_states()


func _create_icon_material() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

void fragment() {
	vec4 color = texture(TEXTURE, UV) * COLOR;
	if (color.r > 0.85 && color.b > 0.85 && color.g < 0.25) {
		color.a = 0.0;
	}
	COLOR = color;
}
"""
	_icon_material = ShaderMaterial.new()
	_icon_material.shader = shader


func _create_background_panels() -> void:
	var background := ColorRect.new()
	background.color = Color("10161f")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	move_child(background, 0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	for panel_name in ["PlayerCard", "EnemyCard", "DropsCard", "CombatLogCard"]:
		var panel := Panel.new()
		panel.name = panel_name
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.055, 0.075, 0.105, 0.96)
		style.border_color = Color(0.72, 0.55, 0.28, 0.9)
		style.set_border_width_all(2)
		style.set_corner_radius_all(10)
		panel.add_theme_stylebox_override("panel", style)
		add_child(panel)
		move_child(panel, 1)


func _configure_layout() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size.x < 1.0 or viewport_size.y < 1.0:
		return

	var margin := maxf(20.0, viewport_size.x * 0.025)
	var panel_width := minf(490.0, (viewport_size.x - margin * 3.0) * 0.34)
	var panel_height := minf(390.0, viewport_size.y * 0.47)
	var panel_y := 118.0
	var player_x := margin
	var enemy_x := viewport_size.x - margin - panel_width
	var player_card := get_node("PlayerCard") as Control
	var enemy_card := get_node("EnemyCard") as Control
	var drops_card := get_node("DropsCard") as Control
	var log_card := get_node("CombatLogCard") as Control
	_set_rect(player_card, Rect2(player_x, panel_y, panel_width, panel_height))
	_set_rect(enemy_card, Rect2(enemy_x, panel_y, panel_width, panel_height))
	_set_rect(%ReturnButton, Rect2(viewport_size.x - margin - 132.0, 20.0, 132.0, 38.0))

	var portrait_size := minf(104.0, panel_width * 0.25)
	var portrait_y := panel_y + 50.0
	_set_rect(%OwnerIcon, Rect2(player_x + 20.0, portrait_y, portrait_size, portrait_size))
	_set_rect(%OwnerName, Rect2(player_x + portrait_size + 36.0, portrait_y, panel_width - portrait_size - 56.0, 34.0))
	_set_rect(%OwnerLevel, Rect2(player_x + portrait_size + 36.0, portrait_y + 36.0, panel_width - portrait_size - 56.0, 26.0))
	_layout_stats("owner", player_x + portrait_size + 36.0, portrait_y + 66.0, panel_width - portrait_size - 56.0)
	_layout_resources("owner", player_x + 20.0, panel_y + 196.0, panel_width - 40.0)
	_set_rect(%OwnerTeam, Rect2(player_x + 16.0, panel_y + panel_height - 38.0, panel_width - 32.0, 32.0))

	_set_rect(%AdversaryIcon, Rect2(enemy_x + 20.0, portrait_y, portrait_size, portrait_size))
	_set_rect(%AdversaryName, Rect2(enemy_x + portrait_size + 36.0, portrait_y, panel_width - portrait_size - 56.0, 34.0))
	_set_rect(%AdversaryLevel, Rect2(enemy_x + portrait_size + 36.0, portrait_y + 36.0, panel_width - portrait_size - 56.0, 26.0))
	_layout_stats("adversary", enemy_x + portrait_size + 36.0, portrait_y + 66.0, panel_width - portrait_size - 56.0)
	_layout_resources("adversary", enemy_x + 20.0, panel_y + 196.0, panel_width - 40.0)
	_set_rect(%AdversaryTeam, Rect2(enemy_x + 16.0, panel_y + panel_height - 38.0, panel_width - 32.0, 32.0))

	var header_y := 18.0
	_set_rect(%CastleName, Rect2(margin, header_y, viewport_size.x * 0.36, 34.0))
	_set_rect(%CastleLevel, Rect2(margin, header_y + 38.0, 160.0, 26.0))
	_set_rect(%CastleOwnerName, Rect2(margin + 175.0, header_y + 38.0, 260.0, 26.0))
	_set_rect(%CastleDefense, Rect2(margin + 445.0, header_y + 38.0, 170.0, 26.0))
	_set_rect(%Availability, Rect2(margin + 620.0, header_y + 38.0, 230.0, 26.0))

	var drops_y := panel_y + panel_height + 18.0
	_set_rect(drops_card, Rect2(enemy_x, drops_y, panel_width, 174.0))
	_set_rect(drops_grid, Rect2(enemy_x + 14.0, drops_y + 14.0, panel_width - 28.0, 146.0))
	for slot: Control in drops_grid.get_children():
		slot.custom_minimum_size = Vector2(56.0, 56.0)
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.10, 0.13, 0.18, 1.0)
		slot_style.border_color = Color(0.48, 0.43, 0.34, 1.0)
		slot_style.set_border_width_all(1)
		slot.add_theme_stylebox_override("panel", slot_style)
		var icon := slot.get_node("Icon") as TextureRect
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 4.0
		icon.offset_top = 4.0
		icon.offset_right = -4.0
		icon.offset_bottom = -18.0
		var quantity := slot.get_node("Quantity") as Label
		quantity.anchor_left = 0.0
		quantity.anchor_top = 1.0
		quantity.anchor_right = 1.0
		quantity.anchor_bottom = 1.0
		quantity.offset_left = 2.0
		quantity.offset_top = -19.0
		quantity.offset_right = -2.0
		quantity.offset_bottom = -2.0
		quantity.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		quantity.add_theme_color_override("font_color", Color.WHITE)
		quantity.add_theme_font_size_override("font_size", 11)

	var center_x := viewport_size.x / 2.0
	var log_width := minf(320.0, viewport_size.x * 0.22)
	_set_rect(log_card, Rect2(center_x - log_width / 2.0, panel_y, log_width, panel_height))
	_set_rect(%CombatLog, Rect2(center_x - log_width / 2.0 + 14.0, panel_y + 14.0, log_width - 28.0, panel_height - 28.0))

	var skill_width := 72.0
	var skill_gap := 10.0
	var skill_row_width := skill_width * 4.0 + skill_gap * 3.0
	for i in range(_skill_buttons.size()):
		var row := i / 4
		var column := i % 4
		_set_rect(_skill_buttons[i], Rect2(
			center_x - skill_row_width / 2.0 + column * (skill_width + skill_gap),
			viewport_size.y - 218.0 + row * (skill_width + skill_gap),
			skill_width,
			skill_width
		))

	_set_rect(%ChallengeButton, Rect2(center_x - 120.0, viewport_size.y - 62.0, 240.0, 42.0))
	for label: Label in find_children("*", "Label", true, false):
		label.add_theme_color_override("font_color", Color(0.94, 0.93, 0.88))
		label.add_theme_font_size_override("font_size", 14)
	for label in [%OwnerTeam, %AdversaryTeam]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 11)
	for label in [%CastleName, %OwnerName, %AdversaryName]:
		label.add_theme_color_override("font_color", Color("f5d894"))
		label.add_theme_font_size_override("font_size", 20)
	%CombatLog.add_theme_color_override("font_color", Color("d6e0ec"))
	%CombatLog.add_theme_font_size_override("font_size", 16)


func _layout_stats(side: String, x: float, y: float, width: float) -> void:
	var labels: Array[Label]
	if side == "owner":
		labels = [%OwnerATK, %OwnerMAG, %OwnerDEF, %OwnerINT, %OwnerCRIT, %OwnerSOR]
	else:
		labels = [%AdversaryATK, %AdversaryMAG, %AdversaryDEF, %AdversaryINT, %AdversaryCRIT, %AdversarySOR]
	var column_width := width / 2.0
	for i in range(labels.size()):
		_set_rect(labels[i], Rect2(
			x + (i % 2) * column_width,
			y + floori(i / 2.0) * 23.0,
			column_width,
			21.0
		))


func _layout_resources(side: String, x: float, y: float, width: float) -> void:
	for index in range(3):
		var resource: String = ["hp", "mp", "sp"][index]
		var key := "%s_%s" % [side, resource]
		_set_rect(bars[key], Rect2(x, y + index * 36.0, width, 24.0))
		_set_rect(bar_values[key], Rect2(x, y + index * 36.0, width, 24.0))


func _set_rect(control: Control, rect: Rect2) -> void:
	control.anchor_left = 0.0
	control.anchor_top = 0.0
	control.anchor_right = 0.0
	control.anchor_bottom = 0.0
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.position.x + rect.size.x
	control.offset_bottom = rect.position.y + rect.size.y


func update_castle(
	castle_name: String,
	castle_level: int,
	owner_name: String,
	defense: int,
	available_hours: int
) -> void:
	%CastleName.text = castle_name
	%CastleLevel.text = "Nível %d" % castle_level
	%CastleOwnerName.text = "BOT: %s" % owner_name
	%CastleDefense.text = "DEF %d" % defense
	%Availability.text = "Disponível por %d h" % available_hours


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
			"ATK": %OwnerATK, "MAG": %OwnerMAG, "DEF": %OwnerDEF,
			"INT": %OwnerINT, "CRIT": %OwnerCRIT, "SOR": %OwnerSOR,
		}
	elif side == "adversary":
		name_label = %AdversaryName
		level_label = %AdversaryLevel
		portrait_node = %AdversaryIcon
		stat_labels = {
			"ATK": %AdversaryATK, "MAG": %AdversaryMAG, "DEF": %AdversaryDEF,
			"INT": %AdversaryINT, "CRIT": %AdversaryCRIT, "SOR": %AdversarySOR,
		}
	else:
		push_warning("Lado inválido: use 'owner' ou 'adversary'.")
		return

	name_label.text = character_name
	level_label.text = "Nível %d" % level
	portrait_node.texture = portrait
	for stat_name: String in stat_labels:
		stat_labels[stat_name].text = "%s %s" % [stat_name, str(stats.get(stat_name, 0))]


func set_resource(side: String, resource: String, current: float, maximum: float) -> void:
	var key := "%s_%s" % [side, resource]
	if not bars.has(key):
		push_warning("Barra não encontrada: " + key)
		return

	var bar: ProgressBar = bars[key]
	var value_label: Label = bar_values[key]
	var safe_maximum := maxf(maximum, 1.0)
	var target := clampf(current, 0.0, safe_maximum)
	bar.max_value = safe_maximum
	bar.value = target
	value_label.text = "%d / %d" % [roundi(target), roundi(safe_maximum)]


func set_player_skills(skills: Array, sprite_sheet: Texture2D) -> void:
	if sprite_sheet == null:
		push_error("A folha de habilidades do personagem está vazia.")
		return
	var cell_width := float(sprite_sheet.get_width()) / 4.0
	var cell_height := float(sprite_sheet.get_height()) / 2.0
	_skill_data = skills
	_skill_cooldowns.fill(0.0)
	for index in range(_skill_buttons.size()):
		var button := _skill_buttons[index]
		if index >= skills.size() or index >= 8:
			button.hide()
			continue
		var skill: Dictionary = skills[index]
		var icon := AtlasTexture.new()
		icon.atlas = sprite_sheet
		icon.region = Rect2((index % 4) * cell_width, floori(index / 4.0) * cell_height, cell_width, cell_height)
		button.texture_normal = icon
		button.texture_hover = icon
		button.texture_pressed = icon
		button.material = _icon_material
		button.tooltip_text = "%s\n%s\nCusto: %s %s" % [
			String(skill.get("nome", "Habilidade")),
			String(skill.get("descricao", "")),
			str(skill.get("custo", 0)),
			String(skill.get("custo_tipo", "")),
		]
		button.show()
	_skill_owner = null
	_update_skill_button_states()


func set_skills_enabled(enabled: bool) -> void:
	_skills_enabled = enabled
	_update_skill_button_states()


func refresh_skill_availability(owner: CharacterStats, skills: Array) -> void:
	_skill_owner = owner
	_skill_data = skills
	_update_skill_button_states()


func start_skill_cooldown(skill_index: int, duration: float) -> void:
	var index := skill_index - 1
	if index < 0 or index >= _skill_cooldowns.size():
		return
	_skill_cooldowns[index] = maxf(duration, 0.0)
	_skill_cooldown_labels[index].text = str(ceili(duration)) if duration > 0.0 else ""
	_skill_cooldown_labels[index].visible = duration > 0.0
	_skill_cooldown_overlays[index].visible = duration > 0.0
	_update_skill_button_states()


func _update_skill_button_states() -> void:
	for index in range(_skill_buttons.size()):
		var unavailable := not _skills_enabled or _skill_cooldowns[index] > 0.0
		if _skill_owner and index < _skill_data.size():
			var skill: Dictionary = _skill_data[index]
			unavailable = unavailable \
				or _skill_owner.nivel < int(skill.get("nivel_desbloqueio", 1)) \
				or not _skill_owner.tem_custo(
					String(skill.get("custo_tipo", "SP")),
					float(skill.get("custo", 0.0))
				)
		_skill_buttons[index].disabled = unavailable
		_skill_buttons[index].modulate = Color(0.48, 0.48, 0.48) if unavailable else Color.WHITE


func set_combat_message(message: String) -> void:
	%CombatLog.text = message


func set_team_roster(side: String, members: Array[Dictionary], active_index: int) -> void:
	var label: Label
	if side == "owner":
		label = %OwnerTeam
	elif side == "adversary":
		label = %AdversaryTeam
	else:
		return
	var names := PackedStringArray()
	for index in range(members.size()):
		var prefix := ">" if index == active_index else ""
		names.append("%s%s" % [prefix, String(members[index].get("nome", "Personagem"))])
	label.text = "TIME: " + " | ".join(names)


func set_challenge_available(available: bool, button_text: String = "DESAFIAR") -> void:
	%ChallengeButton.disabled = not available
	%ChallengeButton.text = button_text


func update_drops(items: Array) -> void:
	if drops_grid.get_child_count() != 14:
		push_warning("DropsGrid precisa ter exatamente 14 slots.")
		return
	for index in range(14):
		var slot: Control = drops_grid.get_child(index)
		var icon: TextureRect = slot.get_node("Icon")
		var quantity: Label = slot.get_node("Quantity")
		icon.texture = null
		quantity.text = ""
		if index < items.size():
			var item: Dictionary = items[index]
			icon.texture = item.get("icon") as Texture2D
			quantity.text = str(item.get("quantity", ""))


func _connect_skill_buttons() -> void:
	(%ReturnButton as Button).pressed.connect(func() -> void: return_requested.emit())
	for index in range(1, 9):
		var button := get_node_or_null("%Skill" + str(index)) as TextureButton
		if button:
			button.ignore_texture_size = true
			button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			button.custom_minimum_size = Vector2(72.0, 72.0)
			_skill_buttons.append(button)
			_skill_cooldowns.append(0.0)
			var overlay := ColorRect.new()
			overlay.color = Color(0.0, 0.0, 0.0, 0.62)
			overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
			overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			overlay.hide()
			button.add_child(overlay)
			_skill_cooldown_overlays.append(overlay)
			var cooldown_label := Label.new()
			cooldown_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cooldown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cooldown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cooldown_label.add_theme_font_size_override("font_size", 22)
			cooldown_label.hide()
			button.add_child(cooldown_label)
			_skill_cooldown_labels.append(cooldown_label)
			button.pressed.connect(_on_skill_pressed.bind(index))


func _on_skill_pressed(skill_index: int) -> void:
	skill_requested.emit(skill_index)
