class_name ResourceBar
extends ProgressBar

var _stats: CharacterStats
var _stat: String = "hp"
var _color: Color = Color.GREEN
var _low_color: Color = Color.RED
var _label: Label
var _tween: Tween


func _ready() -> void:
	min_value = 0.0
	if _label == null:
		_label = Label.new()
		_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_label)


func setup(stats: CharacterStats, stat: String, color: Color, low_color: Color = Color.RED) -> void:
	_stats = stats
	_stat = stat
	_color = color
	_low_color = low_color
	if _label == null:
		_label = Label.new()
		_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_label)
	max_value = _max_value()
	value = _current()
	_update_color()
	_update_text()
	if _stats:
		_stats.changed.connect(_on_changed)


func _max_value() -> float:
	match _stat:
		"hp": return _stats.hp_max
		"mp": return _stats.mp_max
		"sp": return _stats.sp_max
	return 100.0


func _current() -> float:
	match _stat:
		"hp": return _stats.hp
		"mp": return _stats.mp
		"sp": return _stats.sp
	return 0.0


func _on_changed() -> void:
	var target := _current()
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "value", target, 0.25)
	_update_color()
	_update_text()


func _update_color() -> void:
	var cor := _color
	if _stat == "hp" and _max_value() > 0.0 and (_current() / _max_value()) < 0.3:
		cor = _low_color
	var sb := StyleBoxFlat.new()
	sb.bg_color = cor
	add_theme_stylebox_override("fill", sb)


func _update_text() -> void:
	var nome := _stat.to_upper()
	_label.text = "%s %d/%d" % [nome, int(_current()), int(_max_value())]
