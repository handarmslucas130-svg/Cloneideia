extends SceneTree


func _initialize() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var title: Control = load("res://scenes/UI/tela_inicial.tscn").instantiate()
	root.add_child(title)
	await process_frame

	var play_area := title.get_node("BotaoJogar") as Button
	var image := title.get_node("ImagemInicial") as TextureRect
	var image_size := image.texture.get_size()
	for viewport_size in [Vector2i(1600, 900), Vector2i(1280, 1024), Vector2i(900, 1600)]:
		var simulated_viewport := Vector2(viewport_size)
		title.call("_update_layout", simulated_viewport)

		var scale_factor := minf(
			simulated_viewport.x / image_size.x,
			simulated_viewport.y / image_size.y
		)
		var expected_size := image_size * scale_factor
		var expected_position := (simulated_viewport - expected_size) / 2.0
		var expected_play_position := expected_position + Vector2(0.33, 0.76) * expected_size
		var expected_play_size := Vector2(0.33, 0.16) * expected_size
		var actual_position := Vector2(play_area.anchor_left, play_area.anchor_top) * simulated_viewport
		var actual_size := Vector2(
			play_area.anchor_right - play_area.anchor_left,
			play_area.anchor_bottom - play_area.anchor_top
		) * simulated_viewport
		assert(actual_position.is_equal_approx(expected_play_position))
		assert(actual_size.is_equal_approx(expected_play_size))
		assert(actual_size.x > 0.0 and actual_size.y > 0.0)

	print("title_screen_test: passed")
	quit()
