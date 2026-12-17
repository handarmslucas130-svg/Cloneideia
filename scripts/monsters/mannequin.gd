extends Node2D

@export var monster_texture: Texture2D
@onready var sprite: Sprite2D = $Sprite

func _ready() -> void:
	if monster_texture:
		sprite.texture = monster_texture

func set_monster(path: String) -> void:
	var tex := load(path) as Texture2D
	if tex:
		monster_texture = tex
		if sprite:
			sprite.texture = tex