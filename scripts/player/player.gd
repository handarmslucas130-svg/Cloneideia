extends CharacterBody2D

var move_input := Vector2.ZERO
var speed := 120.0

func _physics_process(delta: float) -> void:
	velocity = move_input.normalized() * speed if move_input.length() > 0.01 else Vector2.ZERO
	move_and_slide()

func set_move_input(direction: Vector2) -> void:
	move_input = direction

func attack() -> void:
	pass

func jump() -> void:
	pass

func interact() -> void:
	pass

func start_mining() -> void:
	pass

func stop_mining() -> void:
	pass

func use_potion() -> void:
	pass

func start_defending() -> void:
	pass

func stop_defending() -> void:
	pass

func use_skill(skill_index: int) -> void:
	pass