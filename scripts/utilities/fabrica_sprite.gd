extends RefCounted
## Cria nós Sprite2D a partir do catálogo de sprites fatiados.
## Uso: var sprite := FabricaSprite.criar("castle/castelo_real")

const Catalogo := preload("res://scripts/core/catalogo_sprites.gd")


## Devolve um Sprite2D pronto para entrar na cena, ou null se o id não existir.
static func criar(id: String, escala: float = 1.0) -> Sprite2D:
	var dados: Dictionary = Catalogo.obter(id)
	if dados.is_empty():
		push_error("Sprite não encontrado no catálogo: " + id)
		return null
	var textura: Texture2D = load(dados["arquivo"])
	if textura == null:
		push_error("Textura não encontrada: " + dados["arquivo"])
		return null
	return _montar_sprite(dados, textura, escala)


## Devolve um Sprite2D pelo nome do sprite dentro de um pacote.
## Exemplo: criar_do_pacote("castle", "castelo_real")
static func criar_do_pacote(pacote: String, nome: String, escala: float = 1.0) -> Sprite2D:
	return criar(pacote + "/" + nome, escala)


## Devolve todos os sprites de um pacote como nós Sprite2D.
static func criar_todos_do_pacote(pacote: String, escala: float = 1.0) -> Array[Sprite2D]:
	var lista: Array[Sprite2D] = []
	for item: Dictionary in Catalogo.SPRITES:
		if item["pacote"] != pacote:
			continue
		var sprite := criar(item["id"], escala)
		if sprite != null:
			lista.append(sprite)
	return lista


static func _montar_sprite(dados: Dictionary, textura: Texture2D, escala: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = String(dados["id"]).replace("/", "_")
	sprite.texture = textura
	sprite.centered = true
	sprite.scale = Vector2.ONE * escala
	sprite.set_meta("id", dados["id"])
	sprite.set_meta("nome", dados["nome"])
	return sprite
