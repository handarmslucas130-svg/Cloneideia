class_name BossAI
extends Node
## IA de Boss NPC: analisa o time adversario e escolhe/contrata skills.

func analisar_time(time_adversario: Array) -> Dictionary:
	var total_hp := 0.0
	var total_atk := 0.0
	var total_def := 0.0
	for membro in time_adversario:
		total_hp += float(membro.get("hp", 0.0))
		total_atk += float(membro.get("atk", 0.0))
		total_def += float(membro.get("def", 0.0))
	return {
		"hp": total_hp,
		"atk": total_atk,
		"def": total_def,
		"ameaca_fisica": total_atk > total_def * 1.5,
	}


func escolher_skill(skills: Array, contexto: Dictionary) -> Dictionary:
	if skills.is_empty():
		return {}
	# Se HP baixo, prioriza cura/defesa.
	if float(contexto.get("hp_atual", 100.0)) < float(contexto.get("hp_max", 100.0)) * 0.35:
		for s in skills:
			if str(s.get("tipo", "")) in ["Cura", "Defesa"]:
				return s
	# Se adversario com HP baixo, prioriza dano alto.
	var alvo_hp := float(contexto.get("alvo_hp", 100.0))
	var alvo_hp_max := float(contexto.get("alvo_hp_max", 100.0))
	if alvo_hp < alvo_hp_max * 0.4:
		var melhor: Dictionary = skills[0]
		for s in skills:
			if float(s.get("poder_base", 0.0)) > float(melhor.get("poder_base", 0.0)):
				melhor = s
		return melhor
	# Caso padrao: maior poder base.
	var escolhida: Dictionary = skills[0]
	for s in skills:
		if float(s.get("poder_base", 0.0)) > float(escolhida.get("poder_base", 0.0)):
			escolhida = s
	return escolhida


func contratar_skills(skills_disponiveis: Array, time_adversario: Array) -> Array:
	var analise := analisar_time(time_adversario)
	var contratadas := []
	for s in skills_disponiveis:
		var tipo := str(s.get("tipo", ""))
		if analise.get("ameaca_fisica", false) and tipo in ["Defesa", "Buff / Passiva"]:
			contratadas.append(s)
		elif not analise.get("ameaca_fisica", false) and tipo in ["Dano", "Controle"]:
			contratadas.append(s)
	if contratadas.is_empty():
		contratadas = skills_disponiveis.duplicate()
	# Limita a 8 skills por boss.
	if contratadas.size() > 8:
		contratadas = contratadas.slice(0, 8)
	return contratadas
