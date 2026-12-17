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
	var tam := size
	if tam.x <= 0.0 or tam.y <= 0.0:
		return
	var tex := textura_fundo.get_size()
	var esc := tam / tex
	draw_set_transform(Vector2.ZERO, 0.0, esc)
	draw_texture(textura_fundo, Vector2.ZERO)

	if textura_preenchimento == null:
		return
	var total := max_value - min_value
	var faixa := 0.0
	if total > 0.0:
		faixa = clampf((value - min_value) / total, 0.0, 1.0)
	if faixa <= 0.0:
		return
	var larg := retangulo_trilho.size.x * faixa
	var alt := retangulo_trilho.size.y
	var tx := float(textura_preenchimento.get_width())
	var ty := float(textura_preenchimento.get_height())
	var src := Rect2(0.0, 0.0, tx * faixa, ty)
	var dst := Rect2(retangulo_trilho.position.x, retangulo_trilho.position.y, larg, alt)
	draw_texture_rect_region(textura_preenchimento, dst, src)
