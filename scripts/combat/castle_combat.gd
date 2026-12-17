extends Control
class_name CastleCombat

@onready var hud: CastleCombatHUD = %CastleCombatHUD
@onready var player: Node2D = $Player
@onready var challenge_button: Button = %ChallengeButton

func _ready() -> void:
	if hud:
		hud.skill_requested.connect(_on_skill_requested)
	if challenge_button:
		challenge_button.challenge_requested.connect(_on_challenge_requested)


func _on_skill_requested(skill_index: int) -> void:
	if player and player.has_method("use_skill"):
		player.use_skill(skill_index)


func _on_challenge_requested() -> void:
	challenge_button.set_challenge_available(false)
	# Verifique aqui se há castelo selecionado e se o jogador pode desafiar.
	# Exemplo: CombatManager.start_challenge(castle_id)
	print("Desafio iniciado")
