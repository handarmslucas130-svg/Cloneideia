# ChallengeButton.gd
extends Button

signal challenge_requested

var animation_tween: Tween


func _ready() -> void:
	text = "DESAFIAR"
	pivot_offset = size / 2.0
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)


func _animate_button(target_scale: Vector2, target_color: Color) -> void:
	pivot_offset = size / 2.0
	if animation_tween and animation_tween.is_running():
		animation_tween.kill()

	animation_tween = create_tween()
	animation_tween.set_parallel(true)
	animation_tween.tween_property(self, "scale", target_scale, 0.12)
	animation_tween.tween_property(self, "modulate", target_color, 0.12)


func _on_mouse_entered() -> void:
	if not disabled:
		_animate_button(Vector2(1.06, 1.06), Color(1.2, 1.1, 0.8))


func _on_mouse_exited() -> void:
	_animate_button(Vector2.ONE, Color.WHITE)


func _on_button_down() -> void:
	if not disabled:
		_animate_button(Vector2(0.96, 0.96), Color(0.9, 0.85, 0.7))


func _on_button_up() -> void:
	if not disabled:
		_animate_button(Vector2(1.06, 1.06), Color(1.2, 1.1, 0.8))


func _on_pressed() -> void:
	challenge_requested.emit()


func set_challenge_available(available: bool) -> void:
	disabled = not available
