extends Node2D
## Gera o mapa por chunks, carregando/descarregando conforme o jogador se move.

const CHUNK_SIZE := Vector2(1600.0, 900.0)
const VIEW_RADIUS := 1
const TEXTURAS_ARVORES := [
	"res://assets/environment/trees/arvores_1/arvore_amarela.png",
	"res://assets/environment/trees/arvores_2/carvalho.png",
	"res://assets/environment/trees/arvores_3/abeto.png",
]
const PECAS_VILA := [
	"res://assets/environment/objects/vila/casa.png",
	"res://assets/environment/objects/vila/forja.png",
]
const CENA_CASTELO := preload("res://scenes/castles/castelo_azul.tscn")

var _player: Node2D
var _loaded_chunks: Dictionary = {}
var _castle_positions: Array = []
var _timer: Timer
var _camera_limits_set = false

func _ready() -> void:
	_player = get_node_or_null("Player")
	if _player == null:
		for c in get_children():
			if c is CharacterBody2D:
				_player = c
				break
	_gerar_posicoes_castelos()
	_timer = Timer.new()
	_timer.wait_time = 0.2
	_timer.timeout.connect(_atualizar_chunks)
	add_child(_timer)
	_timer.start()
	_atualizar_chunks()

func _gerar_posicoes_castelos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for i in range(100):
		var x := rng.randf_range(-CHUNK_SIZE.x * 5, CHUNK_SIZE.x * 5)
		var y := rng.randf_range(-CHUNK_SIZE.y * 5, CHUNK_SIZE.y * 5)
		_castle_positions.append(Vector2(x, y))

func _chunk_coord(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / CHUNK_SIZE.x), floori(pos.y / CHUNK_SIZE.y))

func _atualizar_chunks() -> void:
	if _player == null:
		return
	var center := _chunk_coord(_player.global_position)
	for x in range(center.x - VIEW_RADIUS, center.x + VIEW_RADIUS + 1):
		for y in range(center.y - VIEW_RADIUS, center.y + VIEW_RADIUS + 1):
			var coord := Vector2i(x, y)
			if not _loaded_chunks.has(coord):
				var chunk := _gerar_chunk(coord)
				_loaded_chunks[coord] = chunk
				add_child(chunk)
	# camera limits - set once when chunks init
	if _player and not _camera_limits_set:
		var cam = _player.get_node_or_null("Camera2D")
		if cam:
			var center := _chunk_coord(_player.global_position)
			cam.limit_left = (center.x - VIEW_RADIUS) * int(CHUNK_SIZE.x)
			cam.limit_top = (center.y - VIEW_RADIUS) * int(CHUNK_SIZE.y)
			cam.limit_right = (center.x + VIEW_RADIUS + 1) * int(CHUNK_SIZE.x)
			cam.limit_bottom = (center.y + VIEW_RADIUS + 1) * int(CHUNK_SIZE.y)
			_cam_limits_set = true

	# unload
	var to_remove := []
	for coord in _loaded_chunks.keys():
		if abs(coord.x - center.x) > VIEW_RADIUS or abs(coord.y - center.y) > VIEW_RADIUS:
			to_remove.append(coord)
	for coord in to_remove:
		var chunk = _loaded_chunks[coord]
		if is_instance_valid(chunk):
			chunk.queue_free()
		_loaded_chunks.erase(coord)

func _gerar_chunk(coord: Vector2i) -> Node2D:
	var container := Node2D.new()
	container.name = "Chunk_%d_%d" % [coord.x, coord.y]
	var origin := Vector2(coord.x * CHUNK_SIZE.x, coord.y * CHUNK_SIZE.y)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(coord)

	# terreno com TileMapLayer
	var tilemap := TileMapLayer.new()
	var tileset := TileSet.new()
	var source := TileSetAtlasSource.new()
	var grass_tex: Texture2D = load("res://assets/tilesets/terreno/grama.png")
	if grass_tex:
		source.texture = grass_tex
		source.texture_region_size = Vector2i(32, 32)
		source.create_tile(Vector2i(0, 0))
		tileset.add_source(source, 0)
		tilemap.tile_set = tileset
		for x in range(0, int(CHUNK_SIZE.x) / 32):
			for y in range(0, int(CHUNK_SIZE.y) / 32):
				tilemap.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	tilemap.position = origin
	container.add_child(tilemap)

	# road
	var road_tex: Texture2D = load("res://assets/tilesets/terreno/estrada_de_terra.png")
	if road_tex:
		var road := Sprite2D.new()
		road.texture = road_tex
		road.position = origin + Vector2(CHUNK_SIZE.x * 0.5, CHUNK_SIZE.y * 0.5)
		road.scale = Vector2(CHUNK_SIZE.x / float(road_tex.get_width()), 0.35)
		container.add_child(road)
	# water (solid)
	var water_tex: Texture2D = load("res://assets/generated/water.png")
	if water_tex:
		var water_body := StaticBody2D.new()
		water_body.position = origin + Vector2(CHUNK_SIZE.x * 0.25, CHUNK_SIZE.y * 0.75)
		var water_sprite := Sprite2D.new()
		water_sprite.texture = water_tex
		water_sprite.scale = Vector2.ONE * 1.5
		water_body.add_child(water_sprite)
		var water_shape := CollisionShape2D.new()
		var water_rect := RectangleShape2D.new()
		water_rect.size = water_tex.get_size() * 1.5
		water_shape.shape = water_rect
		water_body.add_child(water_shape)
		container.add_child(water_body)
	# trees
	for i in range(12):
		var pos := origin + Vector2(rng.randf_range(40, CHUNK_SIZE.x - 40), rng.randf_range(40, CHUNK_SIZE.y - 40))
		var tex_path: String = TEXTURAS_ARVORES[rng.randi() % TEXTURAS_ARVORES.size()]
		var body := _criar_sprite(tex_path, pos, 0.05)
		if body:
			container.add_child(body)
	# rocks
	for i in range(4):
		var pos := origin + Vector2(rng.randf_range(40, CHUNK_SIZE.x - 40), rng.randf_range(40, CHUNK_SIZE.y - 40))
		var body := _criar_sprite("res://assets/tilesets/terreno/muro_de_pedra.png", pos, 0.5)
		if body:
			container.add_child(body)
	# walls
	for i in range(3):
		var pos := origin + Vector2(rng.randf_range(40, CHUNK_SIZE.x - 40), rng.randf_range(40, CHUNK_SIZE.y - 40))
		var wall := _criar_sprite("res://assets/generated/wall.png", pos, 0.25)
		if wall:
			container.add_child(wall)
	# village
	var vila_pos := origin + Vector2(CHUNK_SIZE.x * 0.5, CHUNK_SIZE.y * 0.5)
	var vila := _criar_vila(vila_pos, 0.15)
	for n in vila:
		container.add_child(n)
	# castles in this chunk
	for i in range(_castle_positions.size()):
		var pos: Vector2 = _castle_positions[i]
		if _chunk_coord(pos) == coord:
			var castelo = CENA_CASTELO.instantiate()
			castelo.position = pos
			castelo.scale = Vector2.ONE * 0.08
			castelo.castle_name = "Castelo %d" % (i + 1)
			castelo.castle_level = min(10 + i * 10, 1000)
			castelo.castle_owner = "Boss NPC"
			castelo.castle_defense = 1000 + i * 50
			castelo.castle_resources = "Minério"
			castelo.popup_path = NodePath("HUD/CastlePopup")
			castelo.add_to_group("interactable")
			container.add_child(castelo)
	return container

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
	return body

func _criar_vila(centro: Vector2, escala: float) -> Array:
	var offsets := [Vector2(-60, -40), Vector2(40, -30), Vector2(-20, 40), Vector2(60, 50)]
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
		criados.append(body)
	return criados