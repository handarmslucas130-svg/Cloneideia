extends Node

@export var castle_name := "Castelo do Norte"
@export var castle_level := 1
@export var castle_owner := "Neutro"
@export var castle_description := "Explore e conquiste este castelo."

var hold_timer: Timer
var holding := false
var details_popup: PanelContainer
var popup_layer: CanvasLayer


func _ready() -> void:
	var castle_area := get_parent() as Area2D
	if castle_area == null:
		push_error("HoldController precisa ser filho de um Area2D.")
		return

	castle_area.input_event.connect(_on_castle_input)

	hold_timer = Timer.new()
	hold_timer.wait_time = 2.0
	hold_timer.one_shot = true
	hold_timer.timeout.connect(_show_details_popup)
	add_child(hold_timer)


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


func _input(event: InputEvent) -> void:
	# Escuta a soltura mesmo que o ponteiro tenha saído da área do castelo.
	if not holding:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_cancel_hold()
	elif event is InputEventScreenTouch and not event.pressed:
		_cancel_hold()


func _start_hold() -> void:
	if details_popup != null:
		return

	holding = true
	hold_timer.start()


func _cancel_hold() -> void:
	holding = false
	if hold_timer:
		hold_timer.stop()


func _show_details_popup() -> void:
	if not holding or details_popup != null:
		return

	holding = false

	var current_scene := get_tree().current_scene
	if current_scene == null:
		return

	popup_layer = CanvasLayer.new()
	current_scene.add_child(popup_layer)

	details_popup = PanelContainer.new()
	details_popup.custom_minimum_size = Vector2(260, 150)
	details_popup.size = Vector2(260, 150)
	popup_layer.add_child(details_popup)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.10, 0.09, 0.08, 0.97)
	panel_style.border_color = Color(0.78, 0.59, 0.25)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	details_popup.add_theme_stylebox_override("panel", panel_style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	details_popup.add_child(margin)

	var layout := VBoxContainer.new()
	margin.add_child(layout)

	var title := Label.new()
	title.text = castle_name
	title.add_theme_color_override("font_color", Color(1.0, 0.83, 0.48))
	layout.add_child(title)

	var details := Label.new()
	details.text = "Nível: %d\nProprietário: %s\n%s" % [
		castle_level,
		castle_owner,
		castle_description
	]
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(details)

	var close_button := Button.new()
	close_button.text = "Fechar"
	close_button.pressed.connect(_close_popup)
	layout.add_child(close_button)

	await get_tree().process_frame

	var view_size := get_viewport().get_visible_rect().size
	var mouse_position := get_viewport().get_mouse_position() + Vector2(16, 16)
	var max_x := maxf(8.0, view_size.x - details_popup.size.x - 8.0)
	var max_y := maxf(8.0, view_size.y - details_popup.size.y - 8.0)

	details_popup.position = Vector2(
		clampf(mouse_position.x, 8.0, max_x),
		clampf(mouse_position.y, 8.0, max_y)
	)

	details_popup.modulate.a = 0.0
	details_popup.scale = Vector2(0.92, 0.92)
	details_popup.pivot_offset = details_popup.size / 2.0

	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(details_popup, "modulate:a", 1.0, 0.18)
	tween.tween_property(details_popup, "scale", Vector2.ONE, 0.18)


func _close_popup() -> void:
	if details_popup == null:
		return

	var tween := create_tween()
	tween.tween_property(details_popup, "modulate:a", 0.0, 0.12)
	tween.tween_callback(_destroy_popup)


func _destroy_popup() -> void:
	if is_instance_valid(popup_layer):
		popup_layer.queue_free()

	details_popup = null
	popup_layer = null
