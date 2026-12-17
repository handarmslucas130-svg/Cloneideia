extends Node2D
## Árvore cortável: ao clicar, anima a queda, vira toco e regenera após 15 s.

@export var textura_arvore: Texture2D
@export var textura_toco: Texture2D
@export var tempo_regeneracao: float = 15.0
@export var tempo_corte: float = 0.5

var cortada := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var botao: Button = $BotaoCorte
@onready var timer: Timer = $TimerRegeneracao


func _ready() -> void:
	if textura_arvore:
		sprite.texture = textura_arvore
	botao.pressed.connect(_ao_cortar)
	timer.one_shot = true
	timer.timeout.connect(_regenerar)


func _ao_cortar() -> void:
	if cortada:
		return
	cortada = true
	botao.disabled = true

	var t := create_tween()
	t.set_trans(Tween.TRANS_CUBIC)
	t.set_ease(Tween.EASE_IN)
	t.tween_property(sprite, "rotation_degrees", 85.0, tempo_corte * 0.6)
	t.parallel().tween_property(sprite, "position", Vector2(0.0, 24.0), tempo_corte * 0.6)
	t.tween_property(sprite, "modulate:a", 0.0, tempo_corte * 0.4)
	t.tween_callback(_mostrar_toco)

	timer.start(tempo_regeneracao)


func _mostrar_toco() -> void:
	if textura_toco:
		sprite.texture = textura_toco
	sprite.rotation_degrees = 0.0
	sprite.position = Vector2.ZERO
	sprite.scale = Vector2.ONE
	sprite.modulate.a = 1.0


func _regenerar() -> void:
	if textura_arvore:
		sprite.texture = textura_arvore
	sprite.scale = Vector2(0.1, 0.1)
	sprite.modulate.a = 0.0
	sprite.rotation_degrees = 0.0
	sprite.position = Vector2.ZERO

	var t := create_tween()
	t.set_trans(Tween.TRANS_BACK)
	t.set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "scale", Vector2.ONE, 0.9)
	t.parallel().tween_property(sprite, "modulate:a", 1.0, 0.6)
	t.tween_callback(_finalizar_regeneracao)


func _finalizar_regeneracao() -> void:
	cortada = false
	botao.disabled = false
