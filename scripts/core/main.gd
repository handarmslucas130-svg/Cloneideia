extends Control
## Galeria de sprites: mostra cada sprite do catálogo dentro de um nó Sprite2D.

const Catalogo := preload("res://scripts/core/catalogo_sprites.gd")
const Fabrica := preload("res://scripts/utilities/fabrica_sprite.gd")

const TAMANHO_CELULA := 168.0
const AREA_SPRITE := 120.0
const COLUNAS := 7

var _lista: VBoxContainer
var _titulo: Label
var _filtro := "todos"


func _ready() -> void:
	_montar_interface()
	_mostrar_galeria()


func _montar_interface() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color("1b1d27")
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 16)
	add_child(margem)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	margem.add_child(coluna)

	_titulo = Label.new()
	_titulo.add_theme_font_size_override("font_size", 22)
	coluna.add_child(_titulo)

	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 8)
	coluna.add_child(botoes)
	for opcao: String in ["todos", "assets", "castle", "castle_asse"]:
		var botao := Button.new()
		botao.text = Catalogo.rotulo_grupo(opcao)
		botao.pressed.connect(_ao_filtrar.bind(opcao))
		botoes.add_child(botao)

	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)

	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 14)
	rolagem.add_child(_lista)


func _ao_filtrar(opcao: String) -> void:
	_filtro = opcao
	_mostrar_galeria()


func _mostrar_galeria() -> void:
	for filho in _lista.get_children():
		filho.queue_free()

	var total := 0
	for pacote: Dictionary in Catalogo.PACOTES:
		if _filtro != "todos" and pacote["grupo"] != _filtro:
			continue
		var itens: Array = Catalogo.itens_do_pacote(pacote["chave"])
		if itens.is_empty():
			continue
		total += itens.size()

		var cabecalho := Label.new()
		cabecalho.text = "%s (%d)" % [pacote["titulo"], itens.size()]
		cabecalho.add_theme_font_size_override("font_size", 16)
		_lista.add_child(cabecalho)

		var grade := GridContainer.new()
		grade.columns = COLUNAS
		grade.add_theme_constant_override("h_separation", 8)
		grade.add_theme_constant_override("v_separation", 8)
		_lista.add_child(grade)

		for item: Dictionary in itens:
			grade.add_child(_criar_celula(item))

	_titulo.text = "Galeria de sprites — %d sprites em Sprite2D" % total


func _criar_celula(item: Dictionary) -> Control:
	var celula := PanelContainer.new()
	celula.custom_minimum_size = Vector2(TAMANHO_CELULA, TAMANHO_CELULA + 44.0)
	celula.tooltip_text = "%s\n%s\n%s" % [item["nome"], item["arquivo"], item["origem"]]

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 4)
	celula.add_child(caixa)

	var area := Control.new()
	area.custom_minimum_size = Vector2(TAMANHO_CELULA, TAMANHO_CELULA)
	area.clip_contents = true
	caixa.add_child(area)

	var sprite: Sprite2D = Fabrica.criar(item["id"])
	if sprite != null:
		area.add_child(sprite)
		var tamanho: Vector2 = sprite.texture.get_size()
		var maior: float = maxf(tamanho.x, tamanho.y)
		if maior > 0.0:
			sprite.scale = Vector2.ONE * (AREA_SPRITE / maior)
		sprite.position = area.custom_minimum_size * 0.5

	var rotulo := Label.new()
	rotulo.text = item["nome"]
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.custom_minimum_size = Vector2(TAMANHO_CELULA - 8.0, 0.0)
	rotulo.add_theme_font_size_override("font_size", 11)
	caixa.add_child(rotulo)
	return celula
