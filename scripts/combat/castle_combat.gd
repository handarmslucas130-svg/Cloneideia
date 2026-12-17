extends Control
class_name CastleCombat

const BossAI = preload("res://scripts/ai/boss_ai.gd")
const AbilitySystem = preload("res://scripts/abilities/ability_system.gd")
const CharacterStats = preload("res://scripts/abilities/character_stats.gd")

@onready var hud: CastleCombatHUD = %CastleCombatHUD
@onready var challenge_button: Button = hud.get_node_or_null("%ChallengeButton") as Button

var boss_ai: BossAI
var ability_system: AbilitySystem
var boss_turn_timer: Timer
var player_team: Array[Dictionary] = []
var enemy_team: Array[Dictionary] = []
var player_character: Dictionary = {}
var enemy_character: Dictionary = {}
var player_stats: CharacterStats
var enemy_stats: CharacterStats
var player_skills: Array = []
var boss_skills: Array = []
var player_index := 0
var enemy_index := 0
var combat_active := false
var waiting_for_boss := false
var castle_index := 0


func _ready() -> void:
	boss_ai = BossAI.new()
	add_child(boss_ai)
	ability_system = AbilitySystem.new()
	add_child(ability_system)

	boss_turn_timer = Timer.new()
	boss_turn_timer.wait_time = 1.2
	boss_turn_timer.one_shot = true
	boss_turn_timer.timeout.connect(_execute_boss_turn)
	add_child(boss_turn_timer)

	castle_index = GameSession.castle_index
	if hud:
		hud.skill_requested.connect(_on_skill_requested)
		hud.return_requested.connect(_on_return_requested)
		hud.set_skills_enabled(false)
		hud.update_drops([])
	_prepare_combatants()
	if challenge_button:
		challenge_button.challenge_requested.connect(_on_challenge_requested)


func _prepare_combatants() -> void:
	player_team = GameSession.get_team_for_battle()
	enemy_team = GameSession.get_enemy_team_for_castle()
	if player_team.is_empty() or enemy_team.is_empty():
		hud.set_combat_message("Selecione ao menos um personagem para iniciar o desafio.")
		if challenge_button:
			challenge_button.disabled = true
		return

	player_index = 0
	for index in range(player_team.size()):
		if String(player_team[index].id) == GameSession.active_character_id:
			player_index = index
			break
	enemy_index = 0
	_scale_enemy_team()
	_set_player_character()
	_set_enemy_character()

	var enemy_defense := 0.0
	for member: Dictionary in enemy_team:
		enemy_defense += float(member.get("def", 0.0))
	var castle: Dictionary = GameSession.selected_castle
	hud.update_castle(
		String(castle.get("name", "Castelo")),
		int(castle.get("level", 1)),
		String(enemy_character.get("nome", "Bot")),
		int(castle.get("defense", roundi(enemy_defense))),
		int(castle.get("available_hours", 24))
	)
	hud.set_combat_message("O bot protege este castelo.\nPressione DESAFIAR para começar.")
	hud.set_challenge_available(true)
	hud.set_skills_enabled(false)


func _on_challenge_requested() -> void:
	if combat_active:
		return
	if player_team.is_empty() or enemy_team.is_empty():
		_prepare_combatants()
		if player_team.is_empty() or enemy_team.is_empty():
			return

	player_team = GameSession.get_team_for_battle()
	enemy_team = GameSession.get_enemy_team_for_castle()
	if player_team.is_empty() or enemy_team.is_empty():
		hud.set_combat_message("Não há equipe suficiente para iniciar o combate.")
		return

	player_index = _find_player_index()
	enemy_index = 0
	_scale_enemy_team()
	_set_player_character()
	_set_enemy_character()
	combat_active = true
	waiting_for_boss = false
	hud.set_challenge_available(false, "EM COMBATE")
	hud.set_skills_enabled(true)
	hud.set_combat_message("Combate iniciado!\nUse as habilidades do seu personagem.")


func _scale_enemy_team() -> void:
	var enemy_level := maxi(1, 1 + castle_index / 100)
	var multiplier := 1.0 + float(enemy_level - 1) * 0.08
	for character: Dictionary in enemy_team:
		character.nivel = enemy_level
		for stat in ["hp_max", "mp_max", "sp_max", "atk", "def", "mag", "intel"]:
			character[stat] = float(character.get(stat, 0.0)) * multiplier
		character.hp = character.hp_max
		character.mp = character.mp_max
		character.sp = character.sp_max


func _find_player_index() -> int:
	for index in range(player_team.size()):
		if String(player_team[index].id) == GameSession.active_character_id:
			return index
	return 0


func _set_player_character() -> void:
	if player_team.is_empty():
		return
	player_index = clampi(player_index, 0, player_team.size() - 1)
	player_character = player_team[player_index]
	player_stats = _make_stats(player_character)
	player_skills = player_character.get("habilidades", [])
	hud.update_character(
		"owner",
		String(player_character.get("nome", "Personagem")),
		int(player_character.get("nivel", 1)),
		load(String(player_character.get("portrait_path", ""))) as Texture2D,
		_stats_for_display(player_character)
	)
	hud.set_team_roster("owner", player_team, player_index)
	var sheet := load(String(player_character.get("sprite_sheet", ""))) as Texture2D
	hud.set_player_skills(player_skills, sheet)
	_update_resources("owner", player_stats)
	hud.refresh_skill_availability(player_stats, player_skills)


func _set_enemy_character() -> void:
	if enemy_team.is_empty():
		return
	enemy_index = clampi(enemy_index, 0, enemy_team.size() - 1)
	enemy_character = enemy_team[enemy_index]
	enemy_stats = _make_stats(enemy_character)
	boss_skills = enemy_character.get("habilidades", []).duplicate(true)
	hud.update_character(
		"adversary",
		String(enemy_character.get("nome", "Bot")),
		int(enemy_character.get("nivel", 1)),
		load(String(enemy_character.get("portrait_path", ""))) as Texture2D,
		_stats_for_display(enemy_character)
	)
	hud.set_team_roster("adversary", enemy_team, enemy_index)
	_update_resources("adversary", enemy_stats)


func _make_stats(character: Dictionary) -> CharacterStats:
	var stats := CharacterStats.new()
	stats.nome = String(character.get("nome", "Personagem"))
	stats.nivel = int(character.get("nivel", 1))
	stats.hp_max = float(character.get("hp_max", character.get("hp", 500.0)))
	stats.mp_max = float(character.get("mp_max", character.get("mp", 120.0)))
	stats.sp_max = float(character.get("sp_max", character.get("sp", 120.0)))
	stats.hp = float(character.get("hp", stats.hp_max))
	stats.mp = float(character.get("mp", stats.mp_max))
	stats.sp = float(character.get("sp", stats.sp_max))
	stats.atk = float(character.get("atk", 20.0))
	stats.def = float(character.get("def", 10.0))
	stats.mag = float(character.get("mag", 20.0))
	stats.intel = float(character.get("intel", 15.0))
	stats.sor = float(character.get("sor", 10.0))
	stats.cri = float(character.get("cri", 5.0))
	return stats


func _stats_for_display(character: Dictionary) -> Dictionary:
	return {
		"ATK": character.get("atk", 0),
		"MAG": character.get("mag", 0),
		"DEF": character.get("def", 0),
		"INT": character.get("intel", 0),
		"CRIT": character.get("cri", 0),
		"SOR": character.get("sor", 0),
	}


func _on_skill_requested(skill_index: int) -> void:
	if not combat_active or waiting_for_boss:
		return
	var index := skill_index - 1
	if index < 0 or index >= player_skills.size():
		return

	var skill: Dictionary = player_skills[index]
	var target := player_stats if _is_support_skill(skill) else enemy_stats
	var result := ability_system.usar(skill, player_stats, target)
	if result.is_empty():
		hud.set_combat_message("Recursos ou nível insuficientes para %s." % String(skill.get("nome", "a habilidade")))
		return

	if String(skill.get("tipo", "")) != "Buff / Passiva":
		player_stats.avancar_buff()
	_sync_character(player_character, player_stats)
	if target == player_stats:
		_update_resources("owner", player_stats)
	else:
		_sync_character(enemy_character, enemy_stats)
		_update_resources("adversary", enemy_stats)
	_update_resources("owner", player_stats)
	hud.start_skill_cooldown(skill_index, float(skill.get("cooldown", 0.0)))
	hud.refresh_skill_availability(player_stats, player_skills)
	hud.set_combat_message(_format_result(player_character, result))

	if enemy_stats.hp <= 0.0:
		enemy_index += 1
		if enemy_index >= enemy_team.size():
			_finish_combat(true)
			return
		_set_enemy_character()
	elif player_stats.hp <= 0.0:
		if not _advance_player():
			_finish_combat(false)
			return

	_schedule_boss_turn()


func _schedule_boss_turn() -> void:
	waiting_for_boss = true
	hud.set_skills_enabled(false)
	boss_turn_timer.start()


func _execute_boss_turn() -> void:
	if not combat_active:
		return
	if enemy_stats.stunned_turns > 0:
		enemy_stats.stunned_turns -= 1
		hud.set_combat_message("%s foi impedido de agir." % String(enemy_character.get("nome", "Bot")))
		waiting_for_boss = false
		hud.set_skills_enabled(true)
		hud.refresh_skill_availability(player_stats, player_skills)
		return

	var available_skills: Array = []
	for skill: Dictionary in boss_skills:
		if enemy_stats.nivel >= int(skill.get("nivel_desbloqueio", 1)) \
			and enemy_stats.tem_custo(String(skill.get("custo_tipo", "SP")), float(skill.get("custo", 0.0))):
			available_skills.append(skill)

	var skill := boss_ai.escolher_skill(available_skills, {
		"hp_atual": enemy_stats.hp,
		"hp_max": enemy_stats.hp_max,
		"alvo_hp": player_stats.hp,
		"alvo_hp_max": player_stats.hp_max,
	})
	if skill.is_empty():
		var damage := maxf(5.0, enemy_stats.atk * 0.8)
		player_stats.receber_dano(damage)
		hud.set_combat_message("%s ataca e causa %d de dano." % [
			String(enemy_character.get("nome", "Bot")), roundi(damage)
		])
	else:
		var target := enemy_stats if _is_support_skill(skill) else player_stats
		var result := ability_system.usar(skill, enemy_stats, target)
		if result.is_empty():
			var damage := maxf(5.0, enemy_stats.atk * 0.8)
			player_stats.receber_dano(damage)
			hud.set_combat_message("%s ataca e causa %d de dano." % [
				String(enemy_character.get("nome", "Bot")), roundi(damage)
			])
		else:
			_sync_character(enemy_character, enemy_stats)
			hud.set_combat_message(_format_result(enemy_character, result))
		if String(skill.get("tipo", "")) != "Buff / Passiva":
			enemy_stats.avancar_buff()

	_sync_character(enemy_character, enemy_stats)
	_sync_character(player_character, player_stats)
	_update_resources("owner", player_stats)
	_update_resources("adversary", enemy_stats)
	if player_stats.hp <= 0.0 and not _advance_player():
		_finish_combat(false)
		return
	if player_stats.stunned_turns > 0:
		player_stats.stunned_turns -= 1
		hud.set_combat_message("%s foi impedido de agir." % String(player_character.get("nome", "Personagem")))
		_schedule_boss_turn()
		return
	if enemy_stats.hp <= 0.0:
		enemy_index += 1
		if enemy_index >= enemy_team.size():
			_finish_combat(true)
			return
		_set_enemy_character()

	waiting_for_boss = false
	hud.set_skills_enabled(true)
	hud.refresh_skill_availability(player_stats, player_skills)


func _advance_player() -> bool:
	player_index += 1
	while player_index < player_team.size():
		if float(player_team[player_index].get("hp", 0.0)) > 0.0:
			_set_player_character()
			GameSession.set_active_character(String(player_character.get("id", "")))
			hud.set_combat_message("%s entra no combate." % String(player_character.get("nome", "")))
			return true
		player_index += 1
	return false


func _finish_combat(player_won: bool) -> void:
	combat_active = false
	waiting_for_boss = false
	boss_turn_timer.stop()
	hud.set_skills_enabled(false)
	hud.set_challenge_available(true, "NOVO DESAFIO")
	hud.set_combat_message(
		"Vitória! O time do bot foi derrotado." if player_won
		else "Derrota. Seu time foi derrotado."
	)


func _on_return_requested() -> void:
	boss_turn_timer.stop()
	combat_active = false
	var result := get_tree().change_scene_to_file("res://scenes/UI/tela_jogo.tscn")
	if result != OK:
		push_error("Não foi possível retornar ao mapa: %s" % error_string(result))


func _is_support_skill(skill: Dictionary) -> bool:
	return String(skill.get("tipo", "")) in [
		"Cura", "Defesa", "Buff / Passiva", "Mobilidade",
	]


func _sync_character(character: Dictionary, stats: CharacterStats) -> void:
	character.hp = stats.hp
	character.mp = stats.mp
	character.sp = stats.sp


func _update_resources(side: String, stats: CharacterStats) -> void:
	hud.set_resource(side, "hp", stats.hp, stats.hp_max)
	hud.set_resource(side, "mp", stats.mp, stats.mp_max)
	hud.set_resource(side, "sp", stats.sp, stats.sp_max)


func _format_result(user: Dictionary, result: Dictionary) -> String:
	var summary := "%s usa %s." % [
		String(user.get("nome", "Personagem")),
		String(result.get("habilidade", "habilidade")),
	]
	if float(result.get("dano", 0.0)) > 0.0:
		summary += " Dano: %d." % roundi(float(result.dano))
	if float(result.get("cura", 0.0)) > 0.0:
		summary += " Cura: %d." % roundi(float(result.cura))
	if float(result.get("escudo", 0.0)) > 0.0:
		summary += " Escudo: %d." % roundi(float(result.escudo))
	if bool(result.get("critico", false)):
		summary += " Crítico!"
	if bool(result.get("esquivou", false)):
		summary += " Ataque esquivado."
	if bool(result.get("evasao", false)):
		summary += " Próximo ataque será esquivado."
	if float(result.get("buff", 0.0)) > 0.0:
		summary += " Atributos aumentados por %d turnos." % int(result.get("turnos_buff", 0))
	if bool(result.get("invocacao", false)):
		summary += " Invocação acertou o alvo."
	return summary
