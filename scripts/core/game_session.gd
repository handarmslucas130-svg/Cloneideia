extends Node

signal team_changed
signal active_character_changed(character: Dictionary)
signal wallet_changed(balance: int)
signal collection_changed

const PROFILE_DIRECTORY := "res://assets/characters/profiles"
const ABILITIES_PATH := "res://data/habilidades.json"
const TEAM_LIMIT := 4

var roster: Array[Dictionary] = []
var team_ids: Array[String] = []
var active_character_id := ""
var coins := 0
var collection: Array[Dictionary] = []
var next_nft_id := 1
var redeemed_codes: Dictionary = {}
var castle_index := 0
var saved_world_player_position := Vector2.ZERO
var has_saved_world_player_position := false
var selected_castle: Dictionary = {
	"name": "Castelo Inicial",
	"level": 1,
	"owner": "Bot NPC",
	"defense": 1000,
	"resources": "Minério",
	"available_hours": 24,
}
var pending_enemy_team: Array[Dictionary] = []
var _abilities_by_class: Dictionary = {}


func _ready() -> void:
	_load_roster()


func _load_roster() -> void:
	var ability_file := FileAccess.open(ABILITIES_PATH, FileAccess.READ)
	if ability_file == null:
		push_error("Não foi possível abrir: " + ABILITIES_PATH)
		return

	var ability_data = JSON.parse_string(ability_file.get_as_text())
	if not ability_data is Array:
		push_error("Formato inválido em: " + ABILITIES_PATH)
		return

	for entry: Dictionary in ability_data:
		_abilities_by_class[String(entry.get("classe", "")).to_lower()] = entry

	var directory := DirAccess.open(PROFILE_DIRECTORY)
	if directory == null:
		push_error("Pasta de personagens não encontrada: " + PROFILE_DIRECTORY)
		return

	directory.list_dir_begin()
	var filename := directory.get_next()
	var profile_files: Array[String] = []
	while filename != "":
		if not directory.current_is_dir() and filename.get_extension().to_lower() in ["jpg", "jpeg", "png"]:
			profile_files.append(filename)
		filename = directory.get_next()
	directory.list_dir_end()
	profile_files.sort()

	for profile_file in profile_files:
		var parts := profile_file.get_basename().split(" - ", false, 1)
		if parts.size() != 2:
			push_warning("Nome de personagem fora do formato esperado: " + profile_file)
			continue

		var character_class := String(parts[1])
		var ability_class: Dictionary = _abilities_by_class.get(character_class.to_lower(), {})
		if ability_class.is_empty():
			push_error("Folha de habilidades não encontrada para: " + character_class)
			continue

		var character_id := profile_file.get_basename()
		roster.append({
			"id": character_id,
			"nome": String(parts[0]),
			"classe": character_class,
			"nivel": 1,
			"portrait_path": PROFILE_DIRECTORY + "/" + profile_file,
			"sprite_sheet": String(ability_class.get("sprite_sheet", "")),
			"habilidades": ability_class.get("habilidades", []).duplicate(true),
			"hp_max": 500.0,
			"hp": 500.0,
			"mp_max": 120.0,
			"mp": 120.0,
			"sp_max": 120.0,
			"sp": 120.0,
			"atk": 25.0,
			"def": 14.0,
			"mag": 20.0,
			"intel": 16.0,
			"sor": 10.0,
			"cri": 5.0,
		})

	if roster.size() != 50:
		push_warning("Esperados 50 personagens com folhas de habilidade; encontrados %d." % roster.size())
	if roster.is_empty():
		return

	_seed_default_team()


func _seed_default_team() -> void:
	var defaults := [
		"Aldren Valecor - Guerreiro",
		"Amara Luzdourada - Sacerdote",
		"Seraphina Solmar - Paladino",
		"Tessa Engrenafina - Engenheiro Arcano",
	]
	for character_id in defaults:
		if get_character(character_id).is_empty():
			continue
		team_ids.append(character_id)
	if team_ids.is_empty():
		for character: Dictionary in roster.slice(0, mini(TEAM_LIMIT, roster.size())):
			team_ids.append(String(character.id))
	active_character_id = team_ids[0]
	active_character_changed.emit(get_active_character())
	team_changed.emit()


func get_character(character_id: String) -> Dictionary:
	for character: Dictionary in roster:
		if String(character.id) == character_id:
			return character
	return {}


func get_active_character() -> Dictionary:
	return get_character(active_character_id)


func get_team() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for character_id in team_ids:
		var character := get_character(character_id)
		if not character.is_empty():
			result.append(character)
	return result


func get_team_for_battle() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for character: Dictionary in get_team():
		result.append(make_character_instance(String(character.id)))
	return result


func make_character_instance(character_id: String) -> Dictionary:
	var character := get_character(character_id)
	if character.is_empty():
		return {}
	var instance: Dictionary = character.duplicate(true)
	instance.hp = instance.hp_max
	instance.mp = instance.mp_max
	instance.sp = instance.sp_max
	return instance


func get_random_team(amount: int, excluded_ids: Array[String] = []) -> Array[Dictionary]:
	var candidates: Array[String] = []
	for character: Dictionary in roster:
		var character_id := String(character.id)
		if not excluded_ids.has(character_id):
			candidates.append(character_id)
	candidates.shuffle()

	var result: Array[Dictionary] = []
	for character_id in candidates.slice(0, mini(amount, candidates.size())):
		result.append(make_character_instance(character_id))
	return result


func set_selected_castle(castle: Dictionary, bot_team: Array[Dictionary]) -> void:
	selected_castle = castle.duplicate(true)
	castle_index = int(selected_castle.get("level", 1))
	pending_enemy_team.clear()
	for character: Dictionary in bot_team:
		pending_enemy_team.append(character.duplicate(true))


func save_world_player_position(position: Vector2) -> void:
	saved_world_player_position = position
	has_saved_world_player_position = true


func get_enemy_team_for_castle() -> Array[Dictionary]:
	if pending_enemy_team.is_empty():
		return get_random_team(4, team_ids)
	var result: Array[Dictionary] = []
	for character: Dictionary in pending_enemy_team:
		var instance: Dictionary = character.duplicate(true)
		instance.hp = instance.hp_max
		instance.mp = instance.mp_max
		instance.sp = instance.sp_max
		result.append(instance)
	return result


func select_character(character_id: String) -> bool:
	if get_character(character_id).is_empty():
		return false
	if not team_ids.has(character_id) and not add_to_team(character_id):
		return false
	active_character_id = character_id
	active_character_changed.emit(get_active_character())
	team_changed.emit()
	return true


func add_to_team(character_id: String) -> bool:
	if get_character(character_id).is_empty() or team_ids.has(character_id):
		return false
	if team_ids.size() >= TEAM_LIMIT:
		return false
	team_ids.append(character_id)
	if active_character_id.is_empty():
		active_character_id = character_id
		active_character_changed.emit(get_active_character())
	team_changed.emit()
	return true


func remove_from_team(character_id: String) -> bool:
	var index := team_ids.find(character_id)
	if index < 0:
		return false
	team_ids.remove_at(index)
	if active_character_id == character_id:
		active_character_id = team_ids[0] if not team_ids.is_empty() else ""
		active_character_changed.emit(get_active_character())
	team_changed.emit()
	return true


func set_active_character(character_id: String) -> bool:
	if not team_ids.has(character_id):
		return false
	active_character_id = character_id
	active_character_changed.emit(get_active_character())
	return true


func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	coins += amount
	wallet_changed.emit(coins)


func redeem_code(code: String, reward: int) -> bool:
	var normalized_code := code.strip_edges().to_lower()
	if normalized_code.is_empty() or redeemed_codes.has(normalized_code) or reward <= 0:
		return false
	redeemed_codes[normalized_code] = true
	add_coins(reward)
	return true


func purchase_nft(card: Dictionary, cost: int) -> bool:
	if card.is_empty() or cost < 0 or coins < cost:
		return false
	var acquired: Dictionary = card.duplicate(true)
	acquired.id = next_nft_id
	next_nft_id += 1
	coins -= cost
	collection.append(acquired)
	wallet_changed.emit(coins)
	collection_changed.emit()
	return true
