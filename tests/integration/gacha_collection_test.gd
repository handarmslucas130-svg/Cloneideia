extends SceneTree


func _initialize() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var session: Node = root.get_node("GameSession")
	session.coins = 0
	session.collection.clear()
	session.next_nft_id = 1
	session.redeemed_codes.clear()

	var game: Control = load("res://scenes/UI/tela_jogo.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	await process_frame

	game.call("_on_gacha_pressed")
	assert(session.coins == 0, "A gacha must not charge or issue a card without coins.")
	assert(session.collection.is_empty(), "An unsuccessful draw must not enter the collection.")
	assert(
		game.get_node("HUD/ShopPanel/Mensagem").text.contains("insuficientes"),
		"The shop should explain when the balance is too low."
	)

	session.add_coins(9)
	game.call("_on_gacha_pressed")
	assert(session.coins == 9 and session.collection.is_empty(), "Nine coins must not buy a card.")
	session.add_coins(1)
	game.call("_on_gacha_pressed")
	assert(session.coins == 0, "A successful draw must cost exactly ten coins.")
	assert(session.collection.size() == 1, "A successful draw must add one collectible card.")

	var card: Dictionary = session.collection[0]
	assert(card.id == 1, "The acquired card should have a unique NFT ID.")
	assert(card.habilidades.size() == 8, "Each card should include its class's eight abilities.")
	assert(ResourceLoader.exists(card.portrait_path), "Each card should include a valid character portrait.")
	assert(["raro", "épico", "lendário", "mítico"].has(card.raridade))
	assert(["inicial", "avançada", "especializada", "suprema"].has(card.tier))
	assert(card.status.hp >= 1000 and card.status.hp <= 100000)
	assert(card.status.mp >= 1000.0 and card.status.mp <= 10000.0)
	var profile_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/nft_profiles.json"))
	var class_profile: Dictionary
	for candidate: Dictionary in profile_data.classes:
		if candidate.nome == card.classe:
			class_profile = candidate
			break
	assert(not class_profile.is_empty(), "Each card should use a configured class profile.")
	var rarity_profile: Dictionary
	for candidate: Dictionary in profile_data.rarities:
		if candidate.nome == card.raridade:
			rarity_profile = candidate
			break
	assert(not rarity_profile.is_empty(), "Each card should use a configured rarity.")
	var attribute_keys := ["atk_fisico", "atk_magico", "def_fisica", "def_magica", "int", "mag", "sor"]
	for index in range(attribute_keys.size()):
		var ceiling: float = class_profile.base[index] * rarity_profile.fracao
		var lower: int = maxi(100, ceili(ceiling * 0.9))
		var upper: int = mini(1000, floori(ceiling))
		var value: int = card.status[attribute_keys[index]]
		assert(value >= lower and value <= upper, "The card attribute should match its class and rarity.")
	var expected_hp := int(round(
		1000.0
		+ ((float(card.status.def_fisica) + float(card.status.def_magica)) / 2.0 - 100.0)
		* (99000.0 / 900.0)
	))
	assert(card.status.hp == expected_hp, "Card HP should follow the established NFT formula.")
	var result_cards := game.get_node("HUD/ShopPanel/ResultadoScroll/Resultado")
	assert(result_cards.get_child_count() == 1, "The shop should display the acquired card.")
	assert(result_cards.get_child(0).get_child(0).get_child_count() == 3)

	game.call("_open_collection")
	await process_frame
	assert(game.get_node("HUD/CollectionPanel").visible, "The collection button should open the card gallery.")
	assert(game.get_node("HUD/CollectionPanel/CartasScroll/Cartas").get_child_count() == 1)

	assert(session.redeem_code("adminlk", 10000), "The reward code should add shared session currency.")
	assert(session.coins == 10000, "The shared wallet should show the redeemed reward.")
	assert(not session.redeem_code("adminlk", 10000), "The reward code must only be redeemable once.")

	print("gacha_collection_test: passed")
	quit()
