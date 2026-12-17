extends SceneTree


func _initialize() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var game: Node = load("res://scenes/UI/tela_jogo.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	await process_frame

	var world := game.get_node("Mundo")
	var saved_player_position: Vector2 = world.get_node("Player").global_position
	var castle: Node
	for chunk: Dictionary in world.get("_loaded_chunks").values():
		for object: Node in chunk.get("objects", []):
			if object.has_method("_on_challenge_pressed"):
				castle = object
				break
		if castle:
			break
	assert(castle != null, "A loaded castle should expose its challenge action.")
	assert(castle.get("bot_team").size() == 4)
	var expected_enemy_names := []
	for member: Dictionary in castle.get("bot_team"):
		expected_enemy_names.append(String(member.nome))

	castle.set("holding", true)
	castle.call("_on_hold_timer_timeout")
	await create_timer(0.25).timeout
	var popup := castle.get_node("HUD/CastlePopup") as Control
	assert(popup.visible and (popup.scale - Vector2.ONE).length() < 0.01)

	castle.call("_on_challenge_pressed")
	await process_frame
	await process_frame
	var combat: Node = current_scene
	assert(combat != null, "Challenging a castle should open the battle scene.")
	assert(combat.get("enemy_team").size() == 4)
	assert(combat.get("boss_skills").size() == 8, "The bot should use its character's complete skill set.")
	assert(combat.get("enemy_team")[0].nome == expected_enemy_names[0])

	var return_button := combat.get_node("CastleCombatHUD").get_node("%ReturnButton") as Button
	return_button.emit_signal("pressed")
	await process_frame
	await process_frame
	assert(
		current_scene.scene_file_path == "res://scenes/UI/tela_jogo.tscn",
		"Returning from combat should restore the open-world scene."
	)
	assert(
		current_scene.get_node("Mundo/Player").global_position == saved_player_position,
		"Returning from battle should restore the player's world position."
	)

	print("castle_flow_test: passed")
	quit()
