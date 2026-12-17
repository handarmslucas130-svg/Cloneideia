extends Node2D

func _ready() -> void:
	var player = $Player
	var joy = $HUD/JoystickBase
	if joy and joy.has_signal("moved"):
		joy.moved.connect(player.set_move_input)
		joy.released.connect(_on_released.bind(player))

func _on_released(player) -> void:
	player.set_move_input(Vector2.ZERO)