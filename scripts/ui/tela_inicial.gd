extends Control
## Tela inicial do jogo: imagem de abertura, brilho no botão "Jogar" e área de clique.

const IMAGE_PATH := "res://assets/title_screen.png"

# Retângulo do botão "Jogar" na imagem, em frações da tela (0.0 a 1.0).
# Medido na imagem assets/title_screen.png (1672x941): x 0.33..0.66, y 0.76..0.92.
const PLAY_RECT := Rect2(0.33, 0.76, 0.33, 0.16)


func _ready() -> void:
	var image := load(IMAGE_PATH) as Texture2D
	if image == null:
		push_error("Não foi possível carregar: " + IMAGE_PATH)
		return

	# Fundo preenche a tela mantendo a proporção 16:9 da imagem.
	var background := TextureRect.new()
	background.name = "Fundo"
	background.texture = image
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	# Brilho animado na borda do botão que já está na imagem.
	var glow := ColorRect.new()
	glow.name = "Brilho"
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

uniform vec4 rect_uv = vec4(0.33, 0.76, 0.33, 0.16);
uniform vec4 glow_color : source_color = vec4(1.0, 0.78, 0.28, 1.0);
uniform float border_width = 0.012;

void fragment() {
	vec2 p = UV;
	vec2 start = rect_uv.xy;
	vec2 finish = rect_uv.xy + rect_uv.zw;

	float inside =
		step(start.x, p.x) * step(start.y, p.y) *
		step(p.x, finish.x) * step(p.y, finish.y);

	float edge_distance = min(
		min(p.x - start.x, finish.x - p.x),
		min(p.y - start.y, finish.y - p.y)
	);

	float line = 1.0 - smoothstep(
		border_width * 0.45,
		border_width,
		abs(edge_distance - border_width * 0.45)
	);

	float pulse = 0.12 + 0.24 * (0.5 + 0.5 * sin(TIME * 3.0));
	COLOR = vec4(glow_color.rgb, glow_color.a * line * inside * pulse);
}
"""

	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("rect_uv", Vector4(PLAY_RECT.position.x, PLAY_RECT.position.y, PLAY_RECT.size.x, PLAY_RECT.size.y))
	glow.material = material
	add_child(glow)

	# Área invisível para capturar o clique sem desenhar outro botão por cima.
	var play_area := Button.new()
	play_area.name = "BotaoJogar"
	play_area.text = ""
	play_area.flat = true
	play_area.focus_mode = Control.FOCUS_ALL
	play_area.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	play_area.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	play_area.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	play_area.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	# Ancorado em frações da tela: acompanha o tamanho da janela.
	play_area.anchor_left = PLAY_RECT.position.x
	play_area.anchor_top = PLAY_RECT.position.y
	play_area.anchor_right = PLAY_RECT.end.x
	play_area.anchor_bottom = PLAY_RECT.end.y
	play_area.offset_left = 0.0
	play_area.offset_top = 0.0
	play_area.offset_right = 0.0
	play_area.offset_bottom = 0.0
	play_area.pressed.connect(_on_jogar_pressed)
	add_child(play_area)


func _on_jogar_pressed() -> void:
	print("Jogar!")
	get_tree().change_scene_to_file("res://scenes/UI/tela_jogo.tscn")
