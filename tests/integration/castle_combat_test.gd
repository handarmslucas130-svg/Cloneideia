extends SceneTree


func _initialize() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var session: Node = root.get_node("GameSession")
	assert(session.get("roster").size() == 50, "All character portraits should map to the session roster.")
	assert(session.get("team_ids").size() == 4, "The player should start with a manageable four-character team.")
	for character: Dictionary in session.get("roster"):
		assert(character.habilidades.size() == 8, "%s should have eight abilities." % character.nome)
	assert(session.call("select_character", "Seraphina Solmar - Paladino"))

	var combat: Node = load("res://scenes/combat/castle_combat.tscn").instantiate()
	root.add_child(combat)
	await process_frame
	await process_frame

	var hud := combat.get_node("CastleCombatHUD") as CastleCombatHUD
	assert(combat.get("player_character").classe == "Paladino")
	assert(hud.get_node("%OwnerIcon").texture.resource_path.ends_with("Seraphina Solmar - Paladino.jpg"))
	assert(hud.get_node("%AdversaryIcon").texture != null, "The NPC should have a portrait.")
	assert(hud.get_node("PlayerCard").size.x > 0.0, "The player panel should have visible geometry.")
	assert(hud.get_node("EnemyCard").size.x > 0.0, "The NPC panel should have visible geometry.")
	for index in range(1, 9):
		var skill_button := hud.get_node("%Skill" + str(index)) as TextureButton
		assert(skill_button.size.x > 0.0 and skill_button.size.y > 0.0)
		assert(skill_button.texture_normal is AtlasTexture, "Each player skill button should show its class icon.")

	var challenge_button := hud.get_node("%ChallengeButton") as Button
	challenge_button.emit_signal("pressed")
	await process_frame
	assert(combat.combat_active, "The challenge should start the battle.")

	var enemy_hp := hud.get_node("%AdversaryHPBar") as ProgressBar
	var player_sp := hud.get_node("%OwnerSPBar") as ProgressBar
	var starting_enemy_hp := enemy_hp.value
	var starting_player_sp := player_sp.value
	hud.get_node("%Skill1").emit_signal("pressed")
	assert(enemy_hp.value < starting_enemy_hp, "The selected character's damage skill should reduce enemy HP.")
	assert(player_sp.value < starting_player_sp, "Using a skill should consume the configured resource.")
	assert(
		(combat.get("player_stats") as CharacterStats).hp == (combat.get("player_stats") as CharacterStats).hp_max,
		"The initial character should keep its health when its skill does not heal."
	)

	var team_ids: Array = session.get("team_ids")
	var replace_id := String(session.get("roster")[4].id)
	assert(not team_ids.has(replace_id), "The management test needs an available roster member.")
	assert(not session.call("add_to_team", replace_id), "The team should enforce its four-member limit.")
	var removed_id := String(team_ids[0])
	assert(session.call("remove_from_team", removed_id), "A team member should be removable.")
	assert(session.call("select_character", replace_id), "A new member should be selectable after freeing a slot.")
	assert(session.get("team_ids").size() == 4)
	assert(session.get("active_character_id") == replace_id)

	var ability_system: Node = load("res://scripts/abilities/ability_system.gd").new()
	root.add_child(ability_system)
	await process_frame
	var effect_skills := {}
	for ability_class: Dictionary in ability_system.get("classes"):
		for skill: Dictionary in ability_class.get("habilidades", []):
			var skill_type := String(skill.get("tipo", ""))
			if skill_type in ["Buff / Passiva", "Mobilidade", "Controle"] and not effect_skills.has(skill_type):
				effect_skills[skill_type] = skill
	var caster := CharacterStats.new()
	caster.nivel = 100
	caster.mp = 1000.0
	caster.sp = 1000.0
	caster.mp_max = 1000.0
	caster.sp_max = 1000.0
	var target := CharacterStats.new()
	var buff_result: Dictionary = ability_system.call("usar", effect_skills["Buff / Passiva"], caster, caster)
	assert(caster.buff_multiplier > 1.0 and buff_result.turnos_buff > 0)
	ability_system.call("usar", effect_skills["Mobilidade"], caster, caster)
	assert(caster.evasion_ready, "Mobility skills should enable an evasion.")
	ability_system.call("usar", effect_skills["Controle"], caster, target)
	assert(target.stunned_turns == 1, "Control skills should interrupt the target's next turn.")

	print("castle_combat_test: passed")
	quit()
