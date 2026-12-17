extends Node2D
## Gera um mundo sem limites e mantém os chunks próximos do jogador carregados.

const TAMANHO_CHUNK := Vector2(1600.0, 896.0)
const RAIO_CHUNKS := 1
const ESCALA_ARVORE := 0.18
const ARVORES_POR_CHUNK := 28
const TEXTURAS_ARVORES := [
	"res://assets/environment/trees/arvores_1/arvore_amarela.png",
	"res://assets/environment/trees/arvores_1/carvalho_frondoso.png",
	"res://assets/environment/trees/arvores_1/pinheiro_alto.png",
	"res://assets/environment/trees/arvores_1/oliveira.png",
	"res://assets/environment/trees/arvores_2/carvalho.png",
	"res://assets/environment/trees/arvores_2/macieira.png",
	"res://assets/environment/trees/arvores_2/pinheiro.png",
	"res://assets/environment/trees/arvores_3/abeto.png",
	"res://assets/environment/trees/arvores_3/cerejeira_em_flor.png",
	"res://assets/environment/trees/arvores_3/salgueiro_chorao.png",
]
const PECAS_VILA := [
	"res://assets/environment/objects/vila/casa.png",
	"res://assets/environment/objects/vila/forja.png",
]
const CENAS_CASTELOS := [
	preload("res://scenes/castles/castelo_azul.tscn"),
	preload("res://scenes/castles/castelo_da_floresta.tscn"),
	preload("res://scenes/castles/castelo_do_deserto.tscn"),
	preload("res://scenes/castles/castelo_do_leao.tscn"),
	preload("res://scenes/castles/castelo_do_lis.tscn"),
	preload("res://scenes/castles/castelo_do_porto.tscn"),
	preload("res://scenes/castles/castelo_dourado.tscn"),
	preload("res://scenes/castles/castelo_escarlate.tscn"),
	preload("res://scenes/castles/castelo_obsidiana.tscn"),
	preload("res://scenes/castles/castelo_real.tscn"),
	preload("res://scenes/castles/fortaleza_do_leao.tscn"),
]

var _player: Node2D
var _loaded_chunks: Dictionary = {}
var _ground: Node2D
var _grass_edge_material: ShaderMaterial
var _timer: Timer


func _ready() -> void:
	y_sort_enabled = true
	_player = get_node_or_null("Player") as Node2D
	if _player == null:
		for child in get_children():
			if child is CharacterBody2D:
				_player = child
				break
	if GameSession.has_saved_world_player_position and _player:
		_player.global_position = GameSession.saved_world_player_position
		GameSession.has_saved_world_player_position = false

	_ground = Node2D.new()
	_ground.name = "Ground"
	_ground.z_index = -10
	add_child(_ground)
	_criar_material_grama()

	_timer = Timer.new()
	_timer.wait_time = 0.15
	_timer.timeout.connect(_atualizar_chunks)
	add_child(_timer)
	_timer.start()
	_atualizar_chunks()


func _criar_material_grama() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

void fragment() {
	vec4 color = texture(TEXTURE, UV) * COLOR;
	float edge = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	color.a *= smoothstep(0.0, 0.12, edge);
	COLOR = color;
}
"""
	_grass_edge_material = ShaderMaterial.new()
	_grass_edge_material.shader = shader


func _chunk_coord(pos: Vector2) -> Vector2i:
	return Vector2i(
		floori(pos.x / TAMANHO_CHUNK.x),
		floori(pos.y / TAMANHO_CHUNK.y)
	)


func _atualizar_chunks() -> void:
	if not is_instance_valid(_player):
		return

	var center := _chunk_coord(_player.global_position)
	for x in range(center.x - RAIO_CHUNKS, center.x + RAIO_CHUNKS + 1):
		for y in range(center.y - RAIO_CHUNKS, center.y + RAIO_CHUNKS + 1):
			var coord := Vector2i(x, y)
			if not _loaded_chunks.has(coord):
				_loaded_chunks[coord] = _gerar_chunk(coord)

	var camera := _player.get_node_or_null("Camera2D") as Camera2D
	if camera:
		camera.limit_left = (center.x - RAIO_CHUNKS) * int(TAMANHO_CHUNK.x)
		camera.limit_top = (center.y - RAIO_CHUNKS) * int(TAMANHO_CHUNK.y)
		camera.limit_right = (center.x + RAIO_CHUNKS + 1) * int(TAMANHO_CHUNK.x)
		camera.limit_bottom = (center.y + RAIO_CHUNKS + 1) * int(TAMANHO_CHUNK.y)

	var to_remove: Array[Vector2i] = []
	for coord: Vector2i in _loaded_chunks:
		if abs(coord.x - center.x) > RAIO_CHUNKS or abs(coord.y - center.y) > RAIO_CHUNKS:
			to_remove.append(coord)
	for coord in to_remove:
		var chunk: Dictionary = _loaded_chunks[coord]
		for object: Node in chunk["objects"]:
			if is_instance_valid(object):
				object.queue_free()
		var ground: Node2D = chunk["ground"]
		if is_instance_valid(ground):
			ground.queue_free()
		_loaded_chunks.erase(coord)


func _gerar_chunk(coord: Vector2i) -> Dictionary:
	var origin := Vector2(coord) * TAMANHO_CHUNK
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d" % [coord.x, coord.y])

	var ground := _criar_terreno(origin, rng)
	var objects: Array[Node] = []

	for _i in range(ARVORES_POR_CHUNK):
		var pos := origin + Vector2(
			rng.randf_range(70.0, TAMANHO_CHUNK.x - 70.0),
			rng.randf_range(70.0, TAMANHO_CHUNK.y - 70.0)
		)
		var tex_path: String = TEXTURAS_ARVORES[rng.randi_range(0, TEXTURAS_ARVORES.size() - 1)]
		var tree := _criar_arvore(tex_path, pos)
		if tree:
			objects.append(tree)

	if rng.randf() < 0.3:
		var village_center := origin + TAMANHO_CHUNK * 0.5
		objects.append_array(_criar_vila(village_center, rng))

	if coord == Vector2i.ZERO or rng.randf() < 0.28:
		var castle_scene: PackedScene = CENAS_CASTELOS[rng.randi_range(0, CENAS_CASTELOS.size() - 1)]
		var castle := castle_scene.instantiate()
		castle.position = origin + Vector2(
			rng.randf_range(180.0, TAMANHO_CHUNK.x - 180.0),
			rng.randf_range(130.0, TAMANHO_CHUNK.y - 130.0)
		)
		castle.scale = Vector2.ONE * 0.08
		castle.castle_name = "Castelo %d, %d" % [coord.x, coord.y]
		castle.castle_level = rng.randi_range(10, 1000)
		castle.castle_owner = "Boss NPC"
		castle.castle_defense = rng.randi_range(1000, 6000)
		castle.castle_resources = "Minério"
		castle.popup_path = NodePath("HUD/CastlePopup")
		castle.add_to_group("interactable")
		add_child(castle)
		objects.append(castle)

	return {"ground": ground, "objects": objects}


func _criar_terreno(origin: Vector2, rng: RandomNumberGenerator) -> Polygon2D:
	var terrain := Polygon2D.new()
	terrain.name = "Terreno_%d_%d" % [_chunk_coord(origin).x, _chunk_coord(origin).y]
	terrain.position = origin
	terrain.polygon = PackedVector2Array([
		Vector2.ZERO,
		Vector2(TAMANHO_CHUNK.x, 0.0),
		TAMANHO_CHUNK,
		Vector2(0.0, TAMANHO_CHUNK.y),
	])
	terrain.color = Color("527f35")

	var grass_textures := [
		"res://assets/tilesets/terreno/grama.png",
		"res://assets/tilesets/terreno/grama_com_folhas.png",
		"res://assets/tilesets/terreno/grama_florida.png",
	]
	for i in range(12):
		var texture := load(grass_textures[rng.randi_range(0, grass_textures.size() - 1)]) as Texture2D
		if texture == null:
			continue
		var patch := Sprite2D.new()
		patch.texture = texture
		patch.region_enabled = true
		patch.region_rect = Rect2(
			12.0,
			12.0,
			texture.get_width() - 24.0,
			texture.get_height() - 24.0
		)
		patch.material = _grass_edge_material
		patch.position = Vector2(
			200.0 + (i % 4) * 400.0 + rng.randf_range(-80.0, 80.0),
			150.0 + (i / 4) * 298.0 + rng.randf_range(-60.0, 60.0)
		)
		patch.scale = Vector2.ONE * rng.randf_range(0.75, 1.1)
		terrain.add_child(patch)

	_ground.add_child(terrain)
	return terrain


func _criar_arvore(tex_path: String, pos: Vector2) -> StaticBody2D:
	var texture := load(tex_path) as Texture2D
	if texture == null:
		return null

	var body := StaticBody2D.new()
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 1

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Vector2.ONE * ESCALA_ARVORE
	sprite.position.y = -texture.get_height() * ESCALA_ARVORE * 0.5
	body.add_child(sprite)

	var radius := texture.get_width() * ESCALA_ARVORE * 0.12
	var shape := CollisionShape2D.new()
	shape.position.y = -radius
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	body.add_child(shape)

	add_child(body)
	return body


func _criar_vila(centro: Vector2, rng: RandomNumberGenerator) -> Array[Node]:
	var criados: Array[Node] = []
	var offsets := [Vector2(-100.0, -50.0), Vector2(80.0, 40.0)]
	for idx in range(PECAS_VILA.size()):
		var texture := load(PECAS_VILA[idx]) as Texture2D
		if texture == null:
			continue

		var body := StaticBody2D.new()
		body.position = centro + offsets[idx] + Vector2(rng.randf_range(-30.0, 30.0), rng.randf_range(-30.0, 30.0))
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.scale = Vector2.ONE * 0.15
		sprite.position.y = -texture.get_height() * 0.075
		body.add_child(sprite)

		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = texture.get_size() * 0.15 * 0.6
		shape.shape = rect
		body.add_child(shape)

		add_child(body)
		criados.append(body)
	return criados
