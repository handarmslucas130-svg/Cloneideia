class_name FloatingCombatText
extends Label

var pulse_scale: Vector2 = Vector2.ONE


func _ready() -> void:
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pivot_offset = Vector2.ZERO
	# start small
	scale = pulse_scale * 0.5
	modulate.a = 0.0
	# pulse
	var t := create_tween()
	t.tween_property(self, "scale", pulse_scale * 1.2, 0.08)
	t.parallel().tween_property(self, "modulate:a", 1.0, 0.08)
	t.tween_property(self, "scale", pulse_scale, 0.1)
	# rise and fade
	var t2 := create_tween()
	t2.tween_interval(0.12)
	t2.tween_property(self, "position:y", position.y - 70.0, 0.6)
	t2.parallel().tween_property(self, "modulate:a", 0.0, 0.6)
	t2.tween_callback(queue_free)
