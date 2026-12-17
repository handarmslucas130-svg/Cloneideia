class_name PlayerMovement
extends Node

var velocity := Vector2.ZERO
var input_dir := Vector2.ZERO

func set_input(dir: Vector2) -> void:
	input_dir = dir

func update(delta: float, speed: float) -> Vector2:
	if input_dir.length() < 0.01:
		velocity = velocity.move_toward(Vector2.ZERO, speed * delta * 4.0)
	else:
		velocity = input_dir.normalized() * speed
	return velocity