class_name AbilitySystem
extends Node

# Carrega data/habilidades.json (50 classes x 8) e calcula dano/cura
# a partir dos status de quem usa. Campo "escala" é editável por habilidade.

var classes: Array = []

func _ready() -> void:
	var f := FileAccess.open("res://data/habilidades.json", FileAccess.READ)
	if f == null:
		push_error("Não foi possível abrir habilidades.json")
		classes = []
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Array:
		classes = parsed
	else:
		push_error("JSON de habilidades inválido")
		classes = []

func get_classe(id: int) -> Dictionary:
	for c in classes:
		if int(c.id) == id: return c
	return {}

func calcular_poder(hab: Dictionary, usuario: CharacterStats) -> Dictionary:
	var poder := float(hab.poder_base)
	for stat in hab.escala:
		poder += usuario.get_stat(stat) * float(hab.escala[stat])
	var critico := usuario.rolar_critico()
	if critico: poder *= usuario.multiplicador_critico()
	return {"poder": poder, "critico": critico}

func usar(hab: Dictionary, usuario: CharacterStats, alvo: CharacterStats) -> Dictionary:
	if usuario.nivel < int(hab.nivel_desbloqueio): return {}
	if not usuario.pagar_custo(hab.custo_tipo, float(hab.custo)): return {}
	var r := calcular_poder(hab, usuario)
	var resultado := {"habilidade": hab.nome, "tipo": hab.tipo, "critico": r.critico,
		"dano": 0.0, "cura": 0.0, "escudo": 0.0}
	match hab.tipo:
		"Cura":
			resultado.cura = alvo.curar(r.poder) # curandeiro aumenta o HP
		"Defesa":
			alvo.escudo += r.poder
			resultado.escudo = r.poder
			alvo.changed.emit()
		"Buff / Passiva":
			usuario.aplicar_buff(r.poder)
			resultado.buff = r.poder
			resultado.turnos_buff = usuario.buff_turns_remaining
		"Mobilidade":
			usuario.evasion_ready = true
			usuario.changed.emit()
			resultado.evasao = true
		"Controle":
			resultado.dano = alvo.receber_dano(r.poder)
			resultado.esquivou = alvo.last_evasion
			if not alvo.last_evasion:
				alvo.stunned_turns = maxi(alvo.stunned_turns, 1)
				alvo.changed.emit()
		"Invocação":
			resultado.dano = alvo.receber_dano(r.poder)
			resultado.invocacao = true
			resultado.esquivou = alvo.last_evasion
		_: # Dano, Ultimate e outras habilidades ofensivas.
			resultado.dano = alvo.receber_dano(r.poder)
			resultado.esquivou = alvo.last_evasion
			if float(hab.get("roubo_de_vida", 0.0)) > 0.0:
				resultado.cura = usuario.curar(resultado.dano * float(hab.roubo_de_vida))
	return resultado
