extends CharacterBody2D

var move_input := Vector2.ZERO
var speed := 120.0
var interaction_area: Area2D
var sprite: Sprite2D
var _textures: Dictionary = {}
var _idle_key := "down"

func _ready() -> void:
	interaction_area = Area2D.new()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 48.0
	shape.shape = circle
	interaction_area.add_child(shape)
	add_child(interaction_area)

	# sprite with 8-dir frames (4 cardinal + diagonals reuse)
	sprite = Sprite2D.new()
	sprite.scale = Vector2.ONE * 0.5
	add_child(sprite)
	_textures = {
		"down": load("res://assets/generated/knight_down.png"),
		"up": load("res://assets/generated/knight_up.png"),
		"left": load("res://assets/generated/knight_left.png"),
		"right": load("res://assets/generated/knight_right.png"),
		"down_left": load("res://assets/generated/knight_down_left.png"),
		"down_right": load("res://assets/generated/knight_down_right.png"),
		"up_left": load("res://assets/generated/knight_up_left.png"),
		"up_right": load("res://assets/generated/knight_up_right.png"),
	}
	_idle_key = "down"
	sprite.texture = _textures[_idle_key]

func _physics_process(delta: float) -> void:
	velocity = move_input.normalized() * speed if move_input.length() > 0.01 else Vector2.ZERO
	move_and_slide()
	_update_sprite_dir(velocity)

func set_move_input(direction: Vector2) -> void:
	move_input = direction

func _update_sprite_dir(vel: Vector2) -> void:
	if vel.length() < 0.01:
		if sprite and _textures.has(_idle_key):
			sprite.texture = _textures[_idle_key]
		return
	var dir := "down"
	if abs(vel.y) >= abs(vel.x) and abs(vel.x) < 0.3 * abs(vel.y):
		dir = "down" if vel.y > 0 else "up"
	elif abs(vel.x) >= abs(vel.y) and abs(vel.y) < 0.3 * abs(vel.x):
		dir = "right" if vel.x > 0 else "left"
	else:
		if vel.y > 0:
			dir = "down_right" if vel.x > 0 else "down_left"
		else:
			dir = "up_right" if vel.x > 0 else "up_left"
	if _textures.has(dir) and sprite:
		sprite.texture = _textures[dir]

func attack() -> void:
	pass

func jump() -> void:
	pass

func interact() -> void:
	if interaction_area == null:
		return
	for area in interaction_area.get_overlapping_areas():
		if area.has_method("interact"):
			area.interact()
			return
		if area.is_in_group("interactable"):
			print("Interacted with ", area.name)
			var hud = get_tree().get_first_node_in_group("hud")
			if hud and hud.has_method("add_xp"):
				hud.add_xp(50)
				print("Reward: +50 XP")
			return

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