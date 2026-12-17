extends RefCounted
## Monta o card de um personagem: foto + moldura da raridade + rótulo com nome e classe.
## Raridades: "raro", "epico", "lendario" e "mitico".
## Uso 1: var card := MolduraPersonagem.criar_card("lendario", textura, "Aurel Vésper", "Cronomante")
## Uso 2: var card := MolduraPersonagem.criar_card_do_arquivo("lendario", "res://assets/characters/Aurel Vésper - Cronomante.jpg")

const MOLDURAS := {
	"raro": "res://assets/UI/molduras/moldura_raro.png",
	"epico": "res://assets/UI/molduras/moldura_epico.png",
	"lendario": "res://assets/UI/molduras/moldura_lendario.png",
	"mitico": "res://assets/UI/molduras/moldura_mitico.png",
}

const TAMANHO := Vector2(1024, 1536)


## Devolve o caminho da moldura da raridade, ou "" se a raridade não existir.
static func caminho_moldura(raridade: String) -> String:
	return MOLDURAS.get(raridade.to_lower(), "")


## Separa "Nome - Classe.jpg" em nome e classe.
static func separar_nome_classe(caminho_foto: String) -> Array:
	var base := caminho_foto.get_file().get_basename()
	var partes := base.rsplit(" - ", true, 1)
	if partes.size() == 2:
		return [partes[0], partes[1]]
	return [base, ""]


## Cria o card a partir do caminho de uma foto no padrão "Nome - Classe.jpg".
static func criar_card_do_arquivo(raridade: String, caminho_foto: String) -> Control:
	var foto: Texture2D = load(caminho_foto)
	if foto == null:
		push_error("Foto não encontrada: " + caminho_foto)
		return null
	var partes := separar_nome_classe(caminho_foto)
	return criar_card(raridade, foto, partes[0], partes[1])


## Devolve um Control com a foto ao fundo, a moldura por cima e o rótulo com nome e classe.
## Ajuste a escala do Control devolvido para o tamanho desejado na tela.
static func criar_card(raridade: String, foto: Texture2D, nome: String, classe: String) -> Control:
	var caminho := caminho_moldura(raridade)
	if caminho == "":
		push_error("Raridade inválida: " + raridade)
		return null
	if foto == null:
		push_error("Foto nula para a raridade: " + raridade)
		return null
	var moldura_textura: Texture2D = load(caminho)
	if moldura_textura == null:
		push_error("Moldura não encontrada: " + caminho)
		return null

	var card := Control.new()
	card.name = "Card" + raridade.capitalize()
	card.custom_minimum_size = TAMANHO
	card.size = TAMANHO
	card.clip_contents = true

	var base := TextureRect.new()
	base.name = "Foto"
	base.texture = foto
	base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	base.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(base)

	var moldura := TextureRect.new()
	moldura.name = "Moldura"
	moldura.texture = moldura_textura
	moldura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	moldura.stretch_mode = TextureRect.STRETCH_SCALE
	moldura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(moldura)

	var rotulos := VBoxContainer.new()
	rotulos.name = "Rotulos"
	rotulos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotulos.alignment = BoxContainer.ALIGNMENT_END
	rotulos.add_theme_constant_override("separation", 2)
	rotulos.anchor_left = 0.0
	rotulos.anchor_right = 1.0
	rotulos.anchor_top = 1.0
	rotulos.anchor_bottom = 1.0
	rotulos.offset_left = 0.0
	rotulos.offset_right = 0.0
	rotulos.offset_top = -210.0
	rotulos.offset_bottom = -92.0
	card.add_child(rotulos)

	var rotulo_nome := Label.new()
	rotulo_nome.name = "Nome"
	rotulo_nome.text = nome
	rotulo_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo_nome.add_theme_font_size_override("font_size", 40)
	rotulo_nome.add_theme_color_override("font_color", Color(0.98, 0.96, 0.9))
	rotulo_nome.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.05, 0.95))
	rotulo_nome.add_theme_constant_override("outline_size", 10)
	rotulo_nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotulos.add_child(rotulo_nome)

	var rotulo_classe := Label.new()
	rotulo_classe.name = "Classe"
	rotulo_classe.text = classe
	rotulo_classe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo_classe.add_theme_font_size_override("font_size", 26)
	rotulo_classe.add_theme_color_override("font_color", Color(0.95, 0.82, 0.5))
	rotulo_classe.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.05, 0.95))
	rotulo_classe.add_theme_constant_override("outline_size", 8)
	rotulo_classe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotulos.add_child(rotulo_classe)

	card.set_meta("raridade", raridade.to_lower())
	card.set_meta("nome", nome)
	card.set_meta("classe", classe)
	return card
