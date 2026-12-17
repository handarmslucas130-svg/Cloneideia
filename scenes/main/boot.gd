extends Node

func _ready() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/UI/tela_inicial.tscn")
