extends CharacterBody2D
class_name Player

@export var config: PlayerConfig

var movement := PlayerMovement.new()
var state_machine := PlayerStateMachine.new()
var is_running := false

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D")
@onready var collision: CollisionShape2D = get_node_or_null("CollisionShape2D")

func _ready() -> void:
	add_child(movement)
	add_child(state_machine)
	if config == null:
		config = PlayerConfig.new()

func _physics_process(delta: float) -> void:
	var speed := config.walk_speed
	if is_running:
		speed = config.run_speed
	var vel := movement.update(delta, speed)
	velocity = vel
	move_and_slide()

func set_move_input(dir: Vector2) -> void:
	movement.set_input(dir)
	if dir.length() > 0.01:
		state_machine.change_state(PlayerStateMachine.State.WALK if not is_running else PlayerStateMachine.State.RUN)
	else:
		state_machine.change_state(PlayerStateMachine.State.IDLE)

func toggle_run() -> void:
	is_running = not is_running