extends Control
class_name CastleCombat

const BossAI = preload("res://scripts/ai/boss_ai.gd")
const CommonRoster = preload("res://scripts/characters/common_roster.gd")
const TeamManager = preload("res://scripts/team/team_manager.gd")

@onready var hud: CastleCombatHUD = %CastleCombatHUD
@onready var player: Node2D = $Player
@onready var challenge_button: Button = null

var boss_ai := BossAI.new()
var boss_skills: Array = []
var boss_hp := 1000.0
var turnos_restantes := 5
var boss_turn_timer: Timer
var player_team: TeamManager
var castle_index := 0

func _ready() -> void:
	add_child(boss_ai)
	boss_turn_timer = Timer.new()
	boss_turn_timer.wait_time = 1.5
	boss_turn_timer.one_shot = true
	boss_turn_timer.timeout.connect(_executar_turno_boss)
	add_child(boss_turn_timer)
	if hud:
		hud.skill_requested.connect(_on_skill_requested)
		challenge_button = hud.get_node_or_null("%ChallengeButton")
	if challenge_button:
		challenge_button.challenge_requested.connect(_on_challenge_requested)


func _on_skill_requested(skill_index: int) -> void:
	if player and player.has_method("use_skill"):
		player.use_skill(skill_index)


func _on_challenge_requested() -> void:
	challenge_button.set_challenge_available(false)
	player_team = TeamManager.new()
	for p in CommonRoster.gerar(4):
		player_team.adicionar(p)
	var time_adversario := CommonRoster.gerar_para_castelo(castle_index, 4)
	var analise := boss_ai.analisar_time(time_adversario)
	var f := FileAccess.open("res://data/habilidades.json", FileAccess.READ)
	var skills_disponiveis: Array = []
	if f:
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Array and not parsed.is_empty():
			var classe: Dictionary = parsed[randi() % parsed.size()]
			skills_disponiveis = classe.get("habilidades", [])
	boss_skills = boss_ai.contratar_skills(skills_disponiveis, time_adversario)
	var escolhida := boss_ai.escolher_skill(boss_skills, {
		"hp_atual": 1000.0, "hp_max": 1000.0,
		"alvo_hp": 500.0, "alvo_hp_max": 1000.0
	})
	turnos_restantes = 5
	boss_hp = 1000.0
	print("Desafio iniciado | ameaca_fisica=%s | skills=%d" % [
		str(analise.get("ameaca_fisica", false)), boss_skills.size()])
	boss_turn_timer.start()


func _executar_turno_boss() -> void:
	if turnos_restantes <= 0 or boss_hp <= 0:
		print("Combate encerrado. Boss HP: %d" % int(boss_hp))
		return
	if player_team == null or player_team.tamanho() == 0:
		print("Sem time do jogador.")
		return
	turnos_restantes -= 1
	var alvo = player_team.time[0]
	var contexto := {
		"hp_atual": boss_hp,
		"hp_max": 1000.0,
		"alvo_hp": float(alvo.get("hp", 100.0)),
		"alvo_hp_max": float(alvo.get("hp", 100.0)),
	}
	var escolhida := boss_ai.escolher_skill(boss_skills, contexto)
	var nome_skill := str(escolhida.get("nome", "desconhecida"))
	var tipo := str(escolhida.get("tipo", ""))
	if tipo in ["Cura", "Defesa"]:
		boss_hp = min(boss_hp + 50.0, 1000.0)
		print("Boss usou %s (cura/defesa). Boss HP: %d" % [nome_skill, int(boss_hp)])
	else:
		var dano := float(escolhida.get("poder_base", 10.0))
		alvo["hp"] = max(float(alvo.get("hp", 0.0)) - dano, 0.0)
		print("Boss usou %s causando %d. HP do jogador: %d" % [nome_skill, int(dano), int(alvo["hp"])])
		if float(alvo.get("hp", 0.0)) <= 0.0:
			player_team.remover(0)
	# Agenda proximo turno.
	if turnos_restantes > 0 and boss_hp > 0 and player_team.tamanho() > 0:
		boss_turn_timer.start()
