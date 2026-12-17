extends Control

# Associe cada botão ao painel correspondente, na mesma ordem.
@export var button_paths: Array[NodePath] = []
@export var panel_paths: Array[NodePath] = []

var buttons: Array = []
var panels: Array = []
var is_open: Array[bool] = []
var base_colors: Array[Color] = []

var button_tweens: Dictionary = {}
var panel_tweens: Dictionary = {}


func _ready() -> void:
	for i in range(button_paths.size()):
		var button := get_node_or_null(button_paths[i]) as BaseButton
		var panel: Control = null

		if i < panel_paths.size():
			panel = get_node_or_null(panel_paths[i]) as Control

		buttons.append(button)
		panels.append(panel)
		is_open.append(false)
		base_colors.append(button.modulate if button else Color.WHITE)

		if button == null or panel == null:
			push_warning("Associe um botão e um painel para o índice %d." % i)
			continue

		button.pivot_offset = button.size / 2.0
		panel.hide()

		button.mouse_entered.connect(_on_hover.bind(i))
		button.mouse_exited.connect(_on_exit.bind(i))
		button.button_down.connect(_on_button_down.bind(i))
		button.button_up.connect(_on_button_up.bind(i))
		button.pressed.connect(_on_pressed.bind(i))


func _on_hover(index: int) -> void:
	_animate_button(index, Vector2(1.08, 1.08), 0.12, true)


func _on_exit(index: int) -> void:
	var target := Vector2(1.04, 1.04) if is_open[index] else Vector2.ONE
	_animate_button(index, target, 0.12, is_open[index])


func _on_button_down(index: int) -> void:
	_animate_button(index, Vector2(0.94, 0.94), 0.06, is_open[index])


func _on_button_up(index: int) -> void:
	var target := Vector2(1.05, 1.05) if is_open[index] else Vector2.ONE
	_animate_button(index, target, 0.10, is_open[index])


func _on_pressed(index: int) -> void:
	is_open[index] = not is_open[index]

	var target := Vector2(1.04, 1.04) if is_open[index] else Vector2.ONE
	_animate_button(index, target, 0.14, is_open[index])
	_animate_panel(index, is_open[index])


func _animate_button(
	index: int,
	target_scale: Vector2,
	duration: float,
	active: bool
) -> void:
	var button := buttons[index] as Control
	if button == null:
		return
	button.pivot_offset = button.size / 2.0

	if button_tweens.has(index) and button_tweens[index].is_running():
		button_tweens[index].kill()

	var color: Color = base_colors[index]
	if active:
		color = color.lerp(Color(1.0, 0.78, 0.38, color.a), 0.45)

	var tween := create_tween()
	button_tweens[index] = tween
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	tween.tween_property(button, "scale", target_scale, duration)
	tween.tween_property(button, "modulate", color, duration)


func _animate_panel(index: int, opening: bool) -> void:
	var panel := panels[index] as Control
	if panel == null:
		return

	if panel_tweens.has(index) and panel_tweens[index].is_running():
		panel_tweens[index].kill()

	var tween := create_tween()
	panel_tweens[index] = tween
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)

	if opening:
		panel.show()
		panel.pivot_offset = panel.size / 2.0
		panel.scale = Vector2(0.94, 0.94)
		panel.modulate.a = 0.0

		tween.tween_property(panel, "scale", Vector2.ONE, 0.18)
		tween.tween_property(panel, "modulate:a", 1.0, 0.16)
	else:
		tween.tween_property(panel, "scale", Vector2(0.96, 0.96), 0.12)
		tween.tween_property(panel, "modulate:a", 0.0, 0.12)
		tween.chain().tween_callback(panel.hide)
