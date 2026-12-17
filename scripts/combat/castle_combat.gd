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

func _ready() -> void:
	add_child(boss_ai)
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
	var player_team := TeamManager.new()
	for p in CommonRoster.gerar(4):
		player_team.adicionar(p)
	var time_adversario := CommonRoster.gerar(4)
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
	print("Desafio iniciado | ameaca_fisica=%s | skills=%d | escolhida=%s" % [
		str(analise.get("ameaca_fisica", false)), boss_skills.size(),
		str(escolhida.get("nome", ""))])
