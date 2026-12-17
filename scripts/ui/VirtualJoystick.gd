extends Control

signal moved(direction: Vector2)
signal released

@export var knob_path: NodePath
@export_var joystick_base_path: NodePath
@export_range(0.0, 0.5) var dead_zone := 0.12

var knob: Control
var active := false
var joystick_base: Control

func _ready() -> void:
	knob = get_node_or_null(knob_path) as Control
	joystick_base = get_node_or_null(joystick_base_path) as Control
	if joystick_base:
		joystick_base.texture = load("res://assets/ui/joystick_base.png")
		joystick_base.texture_filter = 0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			active = true
			_update_joystick(event.position)
			accept_event()
		else:
			_reset_joystick()
			accept_event()

	elif event is InputEventScreenDrag and active:
		_update_joystick(event.position)
		accept_event()

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			active = event.pressed
			if active:
				_update_joystick(event.position)
			else:
				_reset_joystick()
			accept_event()

	elif event is InputEventMouseMotion and active:
		_update_joystick(event.position)
		accept_event()


func _update_joystick(pointer_position: Vector2) -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) * 0.38
	var offset := pointer_position - center

	if offset.length() > radius:
		offset = offset.normalized() * radius

	if knob:
		knob.position = center + offset - knob.size / 2.0

	var direction := offset / radius
	if direction.length() < dead_zone:
		direction = Vector2.ZERO

	moved.emit(direction)


func _reset_joystick() -> void:
	active = false

	if knob:
		knob.position = (size - knob.size) / 2.0

	released.emit()