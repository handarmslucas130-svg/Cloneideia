extends CharacterBody2D

var move_input := Vector2.ZERO
var speed := 120.0
var interaction_area: Area2D

func _ready() -> void:
	interaction_area = Area2D.new()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 48.0
	shape.shape = circle
	interaction_area.add_child(shape)
	add_child(interaction_area)

	# visual placeholder
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([Vector2(-8,-8), Vector2(8,-8), Vector2(8,8), Vector2(-8,8)])
	poly.color = Color(0.2,0.6,1.0)
	add_child(poly)

	# animation player
	var ap := AnimationPlayer.new()
	var anim := Animation.new()
	anim.length = 0.4
	var track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, NodePath(".:position:y"))
	anim.track_insert_key(track, 0.0, 0.0)
	anim.track_insert_key(track, 0.2, -2.0)
	anim.track_insert_key(track, 0.4, 0.0)
	var lib := AnimationLibrary.new()
	lib.add_animation("walk", anim)
	ap.add_animation_library("", lib)
	add_child(ap)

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
	if interaction_area == null:
		return
	for area in interaction_area.get_overlapping_areas():
		if area.has_method("interact"):
			area.interact()
			return
		if area.is_in_group("interactable"):
			print("Interacted with ", area.name)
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