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
		popup.hide()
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
	popup.scale = Vector2(0.08 * 0.92, 0.08 * 0.92)
	popup.modulate.a = 0.0

	popup_tween = create_tween()
	popup_tween.set_parallel(true)
	popup_tween.set_trans(Tween.TRANS_BACK)
	popup_tween.set_ease(Tween.EASE_OUT)
	popup_tween.tween_property(popup, "scale", Vector2(0.08, 0.08), 0.18)
	popup_tween.tween_property(popup, "modulate:a", 1.0, 0.18)


func _update_popup() -> void:
	_set_label(castle_name_path, castle_name)
	_set_label(level_path, "NÍVEL: %d" % castle_level)
	_set_label(owner_path, "PROPRIETÁRIO: %s" % castle_owner)
	_set_label(defense_path, "DEFESA: %d" % castle_defense)
	_set_label(resources_path, "RECURSOS: %s" % castle_resources)

	var icon := get_node_or_null(icon_path) as TextureRect
	if icon and castle_icon:
		icon.texture = castle_icon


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
