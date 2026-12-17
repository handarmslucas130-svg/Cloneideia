extends HBoxContainer
## Exibe os quatro primeiros ícones da classe selecionada.

const CAMINHO_DADOS := "res://data/habilidades.json"
const ICONE_TAMANHO := Vector2(64.0, 64.0)

var _classes: Array = []
var _classe_atual := "Guerreiro"
var _material_xadrez: ShaderMaterial


func _ready() -> void:
	var arquivo := FileAccess.open(CAMINHO_DADOS, FileAccess.READ)
	if arquivo == null:
		push_error("Não foi possível abrir: " + CAMINHO_DADOS)
		return
	var dados = JSON.parse_string(arquivo.get_as_text())
	if not dados is Array:
		push_error("Formato inválido em: " + CAMINHO_DADOS)
		return
	_classes = dados
	_criar_material_xadrez()
	_renderizar_icones()


func _criar_material_xadrez() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

void fragment() {
	vec4 color = texture(TEXTURE, UV) * COLOR;
	if (color.r > 0.85 && color.b > 0.85 && color.g < 0.25) {
		color.a = 0.0;
	}
	COLOR = color;
}
"""
	_material_xadrez = ShaderMaterial.new()
	_material_xadrez.shader = shader


func set_class_name(nome: String) -> void:
	_classe_atual = nome
	if not _classes.is_empty():
		_renderizar_icones()


func _renderizar_icones() -> void:
	for filho in get_children():
		remove_child(filho)
		filho.queue_free()

	var classe: Dictionary = {}
	for item: Dictionary in _classes:
		if String(item.get("classe", "")).to_lower() == _classe_atual.to_lower():
			classe = item
			break
	if classe.is_empty():
		push_error("Classe sem ícones de habilidade: " + _classe_atual)
		return

	var textura := load(String(classe.get("sprite_sheet", ""))) as Texture2D
	if textura == null:
		push_error("Folha de ícones não encontrada para: " + _classe_atual)
		return
	var habilidades: Array = classe.get("habilidades", [])
	var largura := float(textura.get_width()) / 4.0
	var altura := float(textura.get_height()) / 2.0
	for i in range(mini(4, habilidades.size())):
		var habilidade: Dictionary = habilidades[i]
		var recorte := AtlasTexture.new()
		recorte.atlas = textura
		recorte.region = Rect2((i % 4) * largura, floori(i / 4.0) * altura, largura, altura)

		var icone := TextureRect.new()
		icone.custom_minimum_size = ICONE_TAMANHO
		icone.texture = recorte
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icone.tooltip_text = String(habilidade.get("nome", "Habilidade"))
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icone.material = _material_xadrez
		add_child(icone)
