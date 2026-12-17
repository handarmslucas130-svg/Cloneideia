extends Range
## Barra de XP desenhada a partir das texturas do HUD (fundo + preenchimento).

@export var textura_fundo: Texture2D
@export var textura_preenchimento: Texture2D
@export var retangulo_trilho := Rect2(144, 28, 1270, 36)


func _ready() -> void:
	min_value = 0.0
	if max_value <= 0.0:
		max_value = 100.0
	value_changed.connect(_ao_mudar)
	resized.connect(queue_redraw)


func _ao_mudar(_v: float) -> void:
	queue_redraw()


func _draw() -> void:
	if textura_fundo == null:
		return
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var escala := size / textura_fundo.get_size()
	draw_texture_rect(textura_fundo, Rect2(Vector2.ZERO, size), false)

	if textura_preenchimento == null:
		return
	var total := max_value - min_value
	var faixa := clampf((value - min_value) / total, 0.0, 1.0) if total > 0.0 else 0.0
	if faixa <= 0.0:
		return
	var trilho := Rect2(
		retangulo_trilho.position * escala,
		retangulo_trilho.size * escala
	)
	var preenchimento := Rect2(
		trilho.position,
		Vector2(trilho.size.x * faixa, trilho.size.y)
	)
	var origem := Rect2(
		Vector2.ZERO,
		Vector2(textura_preenchimento.get_width() * faixa, textura_preenchimento.get_height())
	)
	draw_texture_rect_region(textura_preenchimento, preenchimento, origem)
