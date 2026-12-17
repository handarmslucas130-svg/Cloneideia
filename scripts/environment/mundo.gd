extends Node2D
## Gera o mapa: grama, rua central, arvores, vilas e castelos.

const TEXTURAS_ARVORES := [
	"res://assets/environment/trees/arvores_1/arvore_amarela.png",
	"res://assets/environment/trees/arvores_1/carvalho_frondoso.png",
	"res://assets/environment/trees/arvores_1/pinheiro_alto.png",
	"res://assets/environment/trees/arvores_2/carvalho.png",
	"res://assets/environment/trees/arvores_2/macieira.png",
	"res://assets/environment/trees/arvores_2/pinheiro.png",
	"res://assets/environment/trees/arvores_3/abeto.png",
	"res://assets/environment/trees/arvores_3/cerejeira_em_flor.png",
	"res://assets/environment/trees/arvores_3/salgueiro_chorao.png",
]

const CENA_CASTELO := preload("res://scenes/castles/castelo_azul.tscn")

const PECAS_VILA := [
	"res://assets/environment/objects/vila/casa.png",
	"res://assets/environment/objects/construcoes/celeiro.png",
	"res://assets/environment/objects/vila/forja.png",
	"res://assets/environment/objects/vila/torre_de_vigia.png",
	"res://assets/environment/objects/construcoes/casa_da_vila.png",
]

var _gerados: Array = []

func _ready() -> void:
	var vp := get_viewport()
	if vp:
		vp.size_changed.connect(_on_viewport_resized)
	_gerar_mapa()

func _on_viewport_resized() -> void:
	_gerar_mapa()

func _gerar_mapa() -> void:
	for n in _gerados:
		if is_instance_valid(n):
			n.queue_free()
	_gerados.clear()

	var vp := get_viewport_rect().size

	var rua := _criar_rua(vp)
	if rua:
		_gerados.append(rua)

	var cols := 8
	var rows := 1
	var margem_x := 120.0
	var passo_x := (vp.x - 2.0 * margem_x) / float(cols - 1)
	var ys := [vp.y * 0.20, vp.y * 0.80]

	var i := 0
	for r in range(rows):
		for c in range(cols):
			var pos := Vector2(margem_x + c * passo_x, ys[r])
			var tex_path: String = TEXTURAS_ARVORES[i % TEXTURAS_ARVORES.size()]
			var sprite := _criar_sprite(tex_path, pos, 0.05)
			if sprite:
				_gerados.append(sprite)
			i += 1

	var v1 := _criar_vila(Vector2(vp.x * 0.05, vp.y * 0.05), 0.15)
	for n in v1:
		_gerados.append(n)
	var v2 := _criar_vila(Vector2(vp.x * 0.998, vp.y * 0.998), 0.08)
	for n in v2:
		_gerados.append(n)

	# rochas solidas
	var rocha_tex := "res://assets/tilesets/terreno/muro_de_pedra.png"
	for j in range(8):
		var pos := Vector2(randf_range(60, vp.x - 60), randf_range(60, vp.y - 60))
		var rocha := _criar_sprite(rocha_tex, pos, 0.5)
		if rocha:
			_gerados.append(rocha)

	var castelos := _distribuir_castelos(vp)
	for n in castelos:
		_gerados.append(n)

	var bordas := _criar_bordas(vp)
	for n in bordas:
		_gerados.append(n)

func _criar_rua(vp: Vector2) -> Node2D:
	var tex: Texture2D = load("res://assets/tilesets/terreno/estrada_de_terra.png")
	if tex == null:
		return null
	var rua := Sprite2D.new()
	rua.texture = tex
	rua.position = Vector2(vp.x * 0.5, vp.y * 0.5)
	rua.scale = Vector2(vp.x / float(tex.get_width()), 0.45)
	add_child(rua)
	return rua

func _criar_vila(centro: Vector2, escala: float) -> Array:
	var offsets := [
		Vector2(-60, -40),
		Vector2(40, -30),
		Vector2(-20, 40),
		Vector2(60, 50),
	]
	var criados := []
	for idx in range(mini(PECAS_VILA.size(), offsets.size())):
		var tex: Texture2D = load(PECAS_VILA[idx])
		if tex == null:
			continue
		var body := StaticBody2D.new()
		body.position = centro + offsets[idx]
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.scale = Vector2.ONE * escala
		body.add_child(sprite)
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = tex.get_size() * escala * 0.6
		shape.shape = rect
		body.add_child(shape)
		add_child(body)
		criados.append(body)
	return criados

func _criar_sprite(tex_path: String, pos: Vector2, escala: float = 1.0) -> Node2D:
	var tex: Texture2D = load(tex_path)
	if tex == null:
		return null
	var body := StaticBody2D.new()
	body.position = pos
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.scale = Vector2.ONE * escala
	body.add_child(sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = tex.get_width() * escala * 0.25
	shape.shape = circle
	body.add_child(shape)
	add_child(body)
	return body

func _criar_bordas(vp: Vector2) -> Array:
	var criados := []
	var espessura := 32.0
	var paredes := [
		{"pos": Vector2(vp.x * 0.5, -espessura * 0.5), "size": Vector2(vp.x, espessura)},
		{"pos": Vector2(vp.x * 0.5, vp.y + espessura * 0.5), "size": Vector2(vp.x, espessura)},
		{"pos": Vector2(-espessura * 0.5, vp.y * 0.5), "size": Vector2(espessura, vp.y)},
		{"pos": Vector2(vp.x + espessura * 0.5, vp.y * 0.5), "size": Vector2(espessura, vp.y)},
	]
	for p in paredes:
		var body := StaticBody2D.new()
		body.position = p.pos
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = p.size
		shape.shape = rect
		body.add_child(shape)
		add_child(body)
		criados.append(body)
	return criados

func _distribuir_castelos(vp: Vector2) -> Array:
	var criados := []
	var cols := 10
	var rows := 10
	var margem_x := 80.0
	var passo_x := (vp.x - 2.0 * margem_x) / float(cols - 1)
	var ys_top := [60.0, 140.0, 220.0, 300.0, 380.0]
	var ys_bottom := [vp.y - 380.0, vp.y - 300.0, vp.y - 220.0, vp.y - 140.0, vp.y - 60.0]
	var ys := ys_top + ys_bottom

	var i := 0
	for r in range(rows):
		for c in range(cols):
			if i >= 100:
				return criados
			var pos := Vector2(margem_x + c * passo_x, ys[r])
			var castelo = CENA_CASTELO.instantiate()
			castelo.position = pos
			castelo.scale = Vector2.ONE * 0.08
			castelo.add_to_group("interactable")
			castelo.castle_name = "Castelo %d" % (i + 1)
			castelo.castle_level = min(10 + i * 10, 1000)
			castelo.castle_owner = "Boss NPC"
			castelo.popup_path = NodePath("HUD/CastlePopup")
			add_child(castelo)
			criados.append(castelo)
			i += 1
	return criados
