extends Control

@export var player_path: NodePath
@export var joystick_path: NodePath

@export var mine_button_path: NodePath
@export var attack_button_path: NodePath
@export var jump_button_path: NodePath
@export var interact_button_path: NodePath
@export var inventory_button_path: NodePath
@export var map_button_path: NodePath
@export var shield_button_path: NodePath
@export var potion_button_path: NodePath
@export var pause_button_path: NodePath

@export var inventory_panel_path: NodePath
@export var pause_panel_path: NodePath

@export var extra_button_paths: Array[NodePath] = []
@export var extra_player_methods: Array[StringName] = []

var player: Node
var button_tweens: Dictionary = {}
var _map_view_active := false


const BASE_SIZE := Vector2(1600.0, 900.0)

func _ready() -> void:
	add_to_group("hud")
	player = get_node_or_null(player_path)
	var vp := get_viewport()
	if vp:
		vp.size_changed.connect(_update_scale)
	_update_scale()

	_bind_pressed(attack_button_path, &"attack")
	var attack_button := get_node_or_null(attack_button_path) as BaseButton
	if attack_button:
		attack_button.pressed.connect(_award_xp_attack)
	_bind_pressed(jump_button_path, &"jump")
	_bind_pressed(interact_button_path, &"interact")
	_bind_pressed(potion_button_path, &"use_potion")

	_bind_hold(mine_button_path, &"start_mining", &"stop_mining")
	var mine_button := get_node_or_null(mine_button_path) as BaseButton
	if mine_button:
		mine_button.button_up.connect(_award_xp_mine)
	_bind_hold(shield_button_path, &"start_defending", &"stop_defending")

	_bind_panel(inventory_button_path, inventory_panel_path)
	var map_button := get_node_or_null(map_button_path) as BaseButton
	if map_button:
		map_button.pressed.connect(_toggle_map_view)
	_bind_panel(pause_button_path, pause_panel_path)

	var joystick := get_node_or_null(joystick_path)
	if joystick and joystick.has_signal("moved"):
		joystick.moved.connect(_on_joystick_moved)
		joystick.released.connect(_on_joystick_released)

	var all_button_paths: Array[NodePath] = [
		mine_button_path,
		attack_button_path,
		jump_button_path,
		interact_button_path,
		inventory_button_path,
		map_button_path,
		shield_button_path,
		potion_button_path,
		pause_button_path
	]
	all_button_paths.append_array(extra_button_paths)

	for path in all_button_paths:
		_setup_button_animation(path)

	var count := mini(extra_button_paths.size(), extra_player_methods.size())
	for i in range(count):
		_bind_pressed(extra_button_paths[i], extra_player_methods[i])


func _bind_pressed(path: NodePath, method: StringName) -> void:
	var button := get_node_or_null(path) as BaseButton
	if button:
		button.pressed.connect(_call_player.bind(method))


func _bind_hold(
	path: NodePath,
	start_method: StringName,
	stop_method: StringName
) -> void:
	var button := get_node_or_null(path) as BaseButton
	if button:
		button.button_down.connect(_call_player.bind(start_method))
		button.button_up.connect(_call_player.bind(stop_method))


func _bind_panel(button_path: NodePath, panel_path: NodePath) -> void:
	var button := get_node_or_null(button_path) as BaseButton
	if button:
		button.pressed.connect(_toggle_panel.bind(panel_path))


func _call_player(method: StringName) -> void:
	if player and player.has_method(method):
		player.call(method)
	elif player:
		push_warning("O personagem não tem o método: " + String(method))


func _toggle_panel(path: NodePath) -> void:
	var panel := get_node_or_null(path) as Control
	if panel == null:
		return

	panel.visible = not panel.visible


func _toggle_map_view() -> void:
	if player == null:
		return
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	_map_view_active = not _map_view_active
	camera.zoom = Vector2.ONE * (0.35 if _map_view_active else 1.0)


func _on_joystick_moved(direction: Vector2) -> void:
	if player and player.has_method("set_move_input"):
		player.call("set_move_input", direction)


func _on_joystick_released() -> void:
	if player and player.has_method("set_move_input"):
		player.call("set_move_input", Vector2.ZERO)


func _setup_button_animation(path: NodePath) -> void:
	var button := get_node_or_null(path) as Control
	if button == null:
		return

	button.pivot_offset = button.size / 2.0
	button.button_down.connect(
		_animate_button.bind(button, Vector2(0.92, 0.92), 0.07)
	)
	button.button_up.connect(
		_animate_button.bind(button, Vector2.ONE, 0.12)
	)


func _animate_button(
	button: Control,
	target_scale: Vector2,
	duration: float
) -> void:
	button.pivot_offset = button.size / 2.0
	if button_tweens.has(button):
		var previous: Tween = button_tweens[button]
		if previous and previous.is_running():
			previous.kill()

	var tween := create_tween()
	button_tweens[button] = tween
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target_scale, duration)


func _award_xp_attack() -> void:
	_award_xp(5)


func _award_xp_mine() -> void:
	_award_xp(10)


func _award_xp(amount: int) -> void:
	var hud := get_parent()
	if hud:
		hud = hud.get_parent()
	if hud and hud.has_method("add_xp"):
		hud.add_xp(amount)


func _update_scale() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0 or vp.y <= 0:
		return
	# Keep original layout; rely on anchors instead of global scaling.
	scale = Vector2.ONE