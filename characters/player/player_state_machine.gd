class_name PlayerStateMachine
extends Node

enum State { IDLE, WALK, RUN, SPRINT, ATTACK, HEAVY_ATTACK, CAST, DODGE, ROLL, DAMAGE, INTERACT, GATHER, DEATH }

var current_state: State = State.IDLE

func change_state(new_state: State) -> void:
	current_state = new_state