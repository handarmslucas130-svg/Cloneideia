extends SceneTree


func _initialize() -> void:
	call_deferred("_test_chunk_streaming")


func _test_chunk_streaming() -> void:
	var game: Node = load("res://scenes/UI/tela_jogo.tscn").instantiate()
	root.add_child(game)
	await process_frame

	var world: Node = game.get_node("Mundo")
	var player := world.get_node("Player") as Node2D
	var loaded: Dictionary = world.get("_loaded_chunks")
	assert(loaded.size() == 9, "Initial area should load its 3x3 chunks.")
	assert(loaded.has(Vector2i.ZERO), "The spawn chunk should be loaded.")
	var spawn_castle: Node2D
	var spawn_chunk: Dictionary = loaded[Vector2i.ZERO]
	for object: Node2D in spawn_chunk["objects"]:
		if not object.scene_file_path.is_empty():
			spawn_castle = object
			break
	assert(spawn_castle != null, "A castle should spawn near the starting area.")
	assert(spawn_castle.get("bot_team").size() == 4, "Every castle should keep its own four-member NPC team.")
	assert(
		spawn_castle.get_node("HUD/CastlePopup/BotPortrait").texture != null,
		"The castle details should show the bot leader's portrait."
	)
	assert(
		spawn_castle.get_node("HUD/CastlePopup/ChallengeButton") != null,
		"The castle details should provide a path into battle."
	)
	assert(
		spawn_castle.position.x > 180.0 and spawn_castle.position.x < 1420.0
		and spawn_castle.position.y > 130.0 and spawn_castle.position.y < 766.0,
		"Castle placement should be randomized inside its chunk."
	)
	assert(game.get_node("HUD/AbilityIcons").get_child_count() == 4, "Class ability icons should be created.")

	var profiles: GridContainer = game.get_node("HUD/CharacterPanel/PerfisScroll/Perfis")
	assert(profiles.get_child_count() == 50, "All character portraits should be listed.")
	assert(
		game.get_node("HUD/CharacterButton/Carta").mouse_filter == Control.MOUSE_FILTER_IGNORE
		and game.get_node("HUD/CharacterButton/Nome").mouse_filter == Control.MOUSE_FILTER_IGNORE
		and game.get_node("HUD/CharacterButton/Nivel").mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"Decorative card children should not block the character-selection button."
	)
	game.get_node("HUD/CharacterButton").emit_signal("pressed")
	assert(game.get_node("HUD/CharacterPanel").visible, "The character button should open the picker.")
	var paladin_button: TextureButton
	for item in profiles.get_children():
		var button := item.get_child(0) as TextureButton
		if button.tooltip_text.ends_with(" - Paladino"):
			paladin_button = button
			break
	assert(paladin_button != null, "The Paladin portrait should be selectable.")
	paladin_button.emit_signal("pressed")
	assert(game.get_node("HUD/CharacterButton/Nome").text == "Seraphina Solmar")
	assert(game.get_node("HUD/AbilityIcons").get_child_count() == 4)
	assert(
		game.get_node("HUD/AvatarBase/Portrait").texture == paladin_button.texture_normal,
		"Selecting a character should update the HUD portrait."
	)

	game.call("add_xp", 250)
	assert(game.get("level") == 3, "XP should grant levels and preserve its remainder.")
	assert(game.get_node("HUD/BarraXP").value == 50.0, "The XP bar should display the remainder.")

	player.global_position = Vector2(40000.0, 40000.0)
	world.call("_atualizar_chunks")
	await process_frame

	loaded = world.get("_loaded_chunks")
	var destination := Vector2i(25, 44)
	assert(loaded.size() == 9, "Moving should keep exactly a 3x3 area loaded.")
	assert(loaded.has(destination), "Chunks should be generated at distant coordinates.")
	assert(not loaded.has(Vector2i.ZERO), "Chunks left behind should be unloaded.")
	assert(world.get_node("Ground").get_child_count() == 9, "Old terrain chunks should be removed.")

	print("world_chunks_test: passed")
	quit()
