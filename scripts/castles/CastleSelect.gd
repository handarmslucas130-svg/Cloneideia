extends Area2D

@export var popup_path: NodePath
@export var castle_name_path: NodePath
@export var level_path: NodePath
@export var owner_path: NodePath
@export var defense_path: NodePath
@export var resources_path: NodePath
@export var icon_path: NodePath
@export var close_button_path: NodePath

# Valores próprios desta instância do castelo.
@export var castle_name := "Castelo do Norte"
@export var castle_level := 3
@export var castle_owner := "Neutro"
@export var castle_defense := 1200
@export var castle_resources := "Minério"
@export var castle_icon: Texture2D

var hold_timer: Timer
var holding := false
var popup: Control
var popup_tween: Tween
var bot_team: Array[Dictionary] = []
var bot_portrait: TextureRect
var bot_details: Label
var challenge_button: Button


func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_castle_input)

	hold_timer = Timer.new()
	hold_timer.wait_time = 2.0
	hold_timer.one_shot = true
	hold_timer.timeout.connect(_on_hold_timer_timeout)
	add_child(hold_timer)

	popup = get_node_or_null(popup_path) as Control
	if popup:
		popup.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		popup.offset_left = -370.0
		popup.offset_top = -108.0
		popup.offset_right = 370.0
		popup.offset_bottom = 108.0
		popup.custom_minimum_size = Vector2(740.0, 217.0)
		popup.size = Vector2(740.0, 217.0)
		popup.hide()
		_layout_popup()
		bot_team = GameSession.get_random_team(4, GameSession.team_ids)
		_create_bot_details()
		_create_challenge_button()
		_update_popup()

	var close_button := get_node_or_null(close_button_path) as BaseButton
	if close_button:
		close_button.pressed.connect(_close_popup)


func _on_castle_input(
	_viewport: Viewport,
	event: InputEvent,
	_shape_index: int
) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_start_hold()
	elif event is InputEventScreenTouch and event.pressed:
		_start_hold()


# Também detecta a soltura se o ponteiro sair do castelo.
func _input(event: InputEvent) -> void:
	if not holding:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_cancel_hold()
	elif event is InputEventScreenTouch and not event.pressed:
		_cancel_hold()


func _start_hold() -> void:
	if popup == null or popup.visible:
		return

	holding = true
	hold_timer.start()


func _cancel_hold() -> void:
	holding = false
	if hold_timer:
		hold_timer.stop()


func _on_hold_timer_timeout() -> void:
	if not holding or popup == null:
		return

	holding = false
	_update_popup()
	popup.show()

	popup.pivot_offset = popup.size / 2.0
	popup.scale = Vector2(0.92, 0.92)
	popup.modulate.a = 0.0

	popup_tween = create_tween()
	popup_tween.set_parallel(true)
	popup_tween.set_trans(Tween.TRANS_BACK)
	popup_tween.set_ease(Tween.EASE_OUT)
	popup_tween.tween_property(popup, "scale", Vector2.ONE, 0.18)
	popup_tween.tween_property(popup, "modulate:a", 1.0, 0.18)


func _update_popup() -> void:
	_set_label(castle_name_path, castle_name)
	_set_label(level_path, "NÍVEL: %d" % castle_level)
	var bot_name := String(bot_team[0].get("nome", "Bot NPC")) if not bot_team.is_empty() else "Bot NPC"
	_set_label(owner_path, "BOT: %s" % bot_name)
	_set_label(defense_path, "DEFESA: %d" % castle_defense)
	_set_label(resources_path, "RECURSOS: %s" % castle_resources)

	var icon := get_node_or_null(icon_path) as TextureRect
	if icon and castle_icon:
		icon.texture = castle_icon
	if bot_portrait and not bot_team.is_empty():
		bot_portrait.texture = load(String(bot_team[0].get("portrait_path", ""))) as Texture2D
	if bot_details:
		var details := PackedStringArray(["EQUIPE DO BOT"])
		for character: Dictionary in bot_team:
			details.append("%s — %s" % [String(character.nome), String(character.classe)])
		if not bot_team.is_empty():
			var skills: Array = bot_team[0].get("habilidades", [])
			var skill_names := PackedStringArray()
			for index in range(mini(3, skills.size())):
				skill_names.append(String(skills[index].get("nome", "Habilidade")))
			details.append("")
			details.append("IA usa: " + ", ".join(skill_names))
		bot_details.text = "\n".join(details)


func _create_bot_details() -> void:
	bot_portrait = TextureRect.new()
	bot_portrait.name = "BotPortrait"
	bot_portrait.position = Vector2(624.0, 24.0)
	bot_portrait.size = Vector2(88.0, 88.0)
	bot_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bot_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bot_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	popup.add_child(bot_portrait)

	bot_details = Label.new()
	bot_details.name = "BotDetails"
	bot_details.position = Vector2(310.0, 28.0)
	bot_details.size = Vector2(300.0, 125.0)
	bot_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bot_details.add_theme_font_size_override("font_size", 13)
	bot_details.add_theme_color_override("font_color", Color("f5e9cf"))
	popup.add_child(bot_details)


func _create_challenge_button() -> void:
	challenge_button = Button.new()
	challenge_button.name = "ChallengeButton"
	challenge_button.text = "DESAFIAR"
	challenge_button.position = Vector2(462.0, 168.0)
	challenge_button.size = Vector2(142.0, 38.0)
	challenge_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	challenge_button.pressed.connect(_on_challenge_pressed)
	popup.add_child(challenge_button)


func _layout_popup() -> void:
	var background := popup.get_node_or_null("Background") as Control
	if background:
		_set_popup_rect(background, Rect2(Vector2.ZERO, Vector2(740.0, 217.0)))
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var label_rects := {
		castle_name_path: Rect2(20.0, 12.0, 280.0, 28.0),
		level_path: Rect2(20.0, 44.0, 260.0, 24.0),
		owner_path: Rect2(20.0, 74.0, 280.0, 24.0),
		defense_path: Rect2(20.0, 104.0, 250.0, 24.0),
		resources_path: Rect2(20.0, 134.0, 250.0, 24.0),
	}
	for path: NodePath in label_rects:
		var label := get_node_or_null(path) as Label
		if label:
			_set_popup_rect(label, label_rects[path])
			label.add_theme_color_override("font_color", Color("f5e9cf"))
			label.add_theme_font_size_override("font_size", 15)
	var title := get_node_or_null(castle_name_path) as Label
	if title:
		title.add_theme_color_override("font_color", Color("f5d894"))
		title.add_theme_font_size_override("font_size", 20)
	var close_button := get_node_or_null(close_button_path) as Control
	if close_button:
		_set_popup_rect(close_button, Rect2(620.0, 168.0, 100.0, 38.0))


func _set_popup_rect(control: Control, rect: Rect2) -> void:
	control.anchor_left = 0.0
	control.anchor_top = 0.0
	control.anchor_right = 0.0
	control.anchor_bottom = 0.0
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.position.x + rect.size.x
	control.offset_bottom = rect.position.y + rect.size.y


func _on_challenge_pressed() -> void:
	if bot_team.is_empty():
		bot_team = GameSession.get_random_team(4, GameSession.team_ids)
	_update_popup()
	var current_scene := get_tree().current_scene
	if current_scene:
		var player := current_scene.get_node_or_null("Mundo/Player") as Node2D
		if player:
			GameSession.save_world_player_position(player.global_position)
	GameSession.set_selected_castle({
		"name": castle_name,
		"level": castle_level,
		"owner": "Bot",
		"defense": castle_defense,
		"resources": castle_resources,
		"available_hours": 24,
	}, bot_team)
	var result := get_tree().change_scene_to_file("res://scenes/combat/castle_combat.tscn")
	if result != OK:
		push_error("Não foi possível abrir a cena de combate: %s" % error_string(result))


func _set_label(path: NodePath, value: String) -> void:
	var label := get_node_or_null(path) as Label
	if label:
		label.text = value


func _close_popup() -> void:
	if popup == null or not popup.visible:
		return

	if popup_tween and popup_tween.is_running():
		popup_tween.kill()

	popup_tween = create_tween()
	popup_tween.tween_property(popup, "modulate:a", 0.0, 0.12)
	popup_tween.tween_callback(popup.hide)
