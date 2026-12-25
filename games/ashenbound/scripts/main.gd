extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const SealScript = preload("res://scripts/seal.gd")
const WORLD_END := 3600.0
const FLOOR_Y := 420.0

var player: CharacterBody2D
var mission_label: Label
var status_label: Label
var health_label: Label
var story_label: Label
var seals_found := 0
var game_finished := false
var current_region := -1


func _ready() -> void:
	_install_input_map()
	_build_level()
	_build_hud()
	queue_redraw()


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	var region := _get_region(player.global_position.x)
	if region != current_region:
		current_region = region
		status_label.text = _region_title(region)
		status_label.modulate = _region_color(region)
		story_label.text = _region_story(region)
	if not game_finished and player.global_position.x >= WORLD_END - 180.0:
		if seals_found == 3:
			game_finished = true
			mission_label.text = "ALL SEALS FOUND  •  THE GATE OPENS"
			status_label.text = "CHAPTER COMPLETE — THE KINGDOM REMEMBERS"
		else:
			mission_label.text = "THE GATE NEEDS ALL 3 SEALS  •  %d/3" % seals_found


func _draw() -> void:
	var colors := [
		[Color("#192b3b"), Color("#35545a"), Color("#66835f")],
		[Color("#20243b"), Color("#51455a"), Color("#99836a")],
		[Color("#321f32"), Color("#7b3941"), Color("#d36a43")]
	]
	var region_starts := [0.0, 1150.0, 2350.0]
	var region_ends := [1150.0, 2350.0, WORLD_END]
	for region in range(3):
		var left: float = region_starts[region]
		var right: float = region_ends[region]
		draw_rect(Rect2(left, 0, right - left, 420), colors[region][0])
		draw_rect(Rect2(left, 225, right - left, 195), colors[region][1])
		_draw_ridge(left, right, 310.0, colors[region][2], region)
		_draw_scenery(left, right, region)
	_draw_rect_details()


func _draw_ridge(left: float, right: float, base_y: float, color: Color, region: int) -> void:
	var points := PackedVector2Array([Vector2(left, base_y)])
	var x := left
	var step := 90.0 if region != 2 else 120.0
	var height := 55.0 if region == 0 else 85.0
	while x < right:
		points.append(Vector2(x + step * 0.48, base_y - height))
		points.append(Vector2(x + step, base_y))
		x += step
	points.append(Vector2(right, FLOOR_Y))
	points.append(Vector2(left, FLOOR_Y))
	draw_colored_polygon(points, color)


func _draw_scenery(left: float, right: float, region: int) -> void:
	var spacing := 170.0
	var x := left + 35.0
	while x < right:
		if region == 0:
			draw_rect(Rect2(x, 290, 12, 130), Color("#263b38"))
			draw_rect(Rect2(x - 25, 265, 62, 18), Color("#375447"))
			draw_rect(Rect2(x - 15, 245, 42, 18), Color("#43654b"))
		elif region == 1:
			draw_rect(Rect2(x, 265, 16, 155), Color("#393448"))
			draw_rect(Rect2(x - 24, 250, 64, 15), Color("#62515a"))
			draw_rect(Rect2(x - 8, 226, 20, 24), Color("#4b4552"))
			draw_rect(Rect2(x + 15, 216, 18, 34), Color("#4b4552"))
		else:
			draw_rect(Rect2(x, 315, 20, 105), Color("#482833"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(x - 22, 315), Vector2(x + 9, 258), Vector2(x + 40, 315)
			]), Color("#68343a"))
			draw_rect(Rect2(x - 4, 278, 26, 6), Color("#f0a04f"))
		x += spacing


func _draw_rect_details() -> void:
	draw_rect(Rect2(0, FLOOR_Y, WORLD_END, 120), Color("#222b35"))
	draw_rect(Rect2(0, FLOOR_Y, WORLD_END, 8), Color("#d6bd78"))
	for x in range(40, int(WORLD_END), 72):
		draw_rect(Rect2(x, FLOOR_Y + 22, 34, 4), Color("#37404a"))
		draw_rect(Rect2(x + 18, FLOOR_Y + 52, 26, 4), Color("#313a45"))
	for x in [520, 1490, 2630, 3280]:
		draw_rect(Rect2(x, FLOOR_Y - 36, 22, 36), Color("#b9514f"))
		draw_rect(Rect2(x + 5, FLOOR_Y - 50, 12, 18), Color("#dd855e"))
	draw_rect(Rect2(3380, 316, 12, 104), Color("#d6bd78"))
	draw_rect(Rect2(3458, 316, 12, 104), Color("#d6bd78"))
	draw_rect(Rect2(3380, 306, 90, 12), Color("#f0ca7a"))
	draw_rect(Rect2(3400, 330, 50, 90), Color("#8e5361"))
	draw_rect(Rect2(3410, 340, 30, 80), Color("#f0a04f"))


func _build_level() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.name = "Ground"
	floor_body.position = Vector2(WORLD_END / 2.0, FLOOR_Y + 50.0)
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(WORLD_END, 100)
	floor_shape.shape = floor_rect
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	for platform in [
		Rect2(330, 350, 150, 22), Rect2(680, 305, 155, 22),
		Rect2(950, 355, 130, 22), Rect2(1320, 340, 170, 22),
		Rect2(1630, 285, 155, 22), Rect2(1950, 340, 165, 22),
		Rect2(2220, 300, 150, 22), Rect2(2540, 350, 175, 22),
		Rect2(2860, 290, 160, 22), Rect2(3140, 340, 160, 22)
	]:
		_add_platform(platform)

	player = PlayerScript.new()
	player.name = "Hero"
	player.position = Vector2(90, FLOOR_Y - 20)
	player.connect("health_changed", Callable(self, "_on_health_changed"))
	add_child(player)
	var camera := Camera2D.new()
	camera.position = Vector2(0, -35)
	camera.limit_left = 0
	camera.limit_right = int(WORLD_END)
	camera.limit_top = 0
	camera.limit_bottom = 540
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player.add_child(camera)

	for enemy_x in [430.0, 800.0, 1080.0, 1450.0, 1770.0, 2070.0, 2470.0, 2780.0, 3100.0]:
		var enemy := EnemyScript.new()
		enemy.position = Vector2(enemy_x, FLOOR_Y)
		add_child(enemy)
	for seal_x in [735.0, 1780.0, 2860.0]:
		var seal := SealScript.new()
		seal.position = Vector2(seal_x, FLOOR_Y - 55)
		seal.collected.connect(_on_seal_collected)
		add_child(seal)


func _add_platform(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	var shape := CollisionShape2D.new()
	var collision := RectangleShape2D.new()
	collision.size = rect.size
	shape.shape = collision
	body.add_child(shape)
	add_child(body)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)

	var title := _make_label("ASHENBOUND  /  THE THREE SEALS", Vector2(24, 16), 24)
	ui.add_child(title)
	status_label = _make_label("THE ROOTBOUND WOOD", Vector2(24, 49), 16)
	status_label.modulate = _region_color(0)
	ui.add_child(status_label)
	story_label = _make_label(_region_story(0), Vector2(24, 72), 13)
	story_label.modulate = Color("#d0d5dc")
	ui.add_child(story_label)
	health_label = _make_label("VITALITY  ♥ ♥ ♥", Vector2(24, 98), 16)
	ui.add_child(health_label)
	mission_label = _make_label("MISSION  •  RECOVER THE 3 EMBER SEALS", Vector2(24, 125), 15)
	ui.add_child(mission_label)
	var hint := _make_label("MOVE  A / D  •  JUMP  SPACE  •  SWORD  J", Vector2(24, 153), 13)
	hint.modulate = Color("#d0d5dc")
	ui.add_child(hint)

	_add_touch_button(ui, "◀", "move_left", Vector2(24, 430), Vector2(76, 76))
	_add_touch_button(ui, "▶", "move_right", Vector2(108, 430), Vector2(76, 76))
	_add_touch_button(ui, "JUMP", "jump", Vector2(736, 430), Vector2(88, 76))
	_add_touch_button(ui, "SLASH", "attack", Vector2(834, 412), Vector2(110, 94))


func _make_label(text: String, at: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f6e8be"))
	label.add_theme_color_override("font_shadow_color", Color("#10131e"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func _add_touch_button(parent: Control, text: String, action: String, at: Vector2, size: Vector2) -> void:
	var button := Button.new()
	button.text = text
	button.position = at
	button.custom_minimum_size = size
	button.size = size
	button.focus_mode = Control.FOCUS_NONE
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#283247cc")
	normal.border_color = Color("#d8bd79")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#9b6549e8")
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_font_size_override("font_size", 18)
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	parent.add_child(button)


func _install_input_map() -> void:
	for action in ["move_left", "move_right", "jump", "attack"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)
	_add_key("jump", KEY_SPACE)
	_add_key("jump", KEY_W)
	_add_key("jump", KEY_UP)
	_add_key("attack", KEY_J)
	_add_key("attack", KEY_X)


func _add_key(action: String, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action, event)


func _on_health_changed(health: int) -> void:
	health_label.text = "VITALITY  " + "♥ ".repeat(maxi(0, health)).strip_edges()
	if health <= 0:
		status_label.text = "FALLEN — PRESS R TO RISE AGAIN"


func _on_seal_collected() -> void:
	seals_found += 1
	mission_label.text = "MISSION  •  EMBER SEALS  %d/3" % seals_found


func _get_region(world_x: float) -> int:
	if world_x < 1150:
		return 0
	if world_x < 2350:
		return 1
	return 2


func _region_title(region: int) -> String:
	return ["THE ROOTBOUND WOOD", "THE SUNKEN CITADEL", "THE CINDER CROWN"][region]


func _region_color(region: int) -> Color:
	return [Color("#a9d68e"), Color("#d4b8dd"), Color("#ffad75")][region]


func _region_story(region: int) -> String:
	return [
		"Every root bears the mark of a kingdom erased.",
		"The dead kings carved three different endings here.",
		"The Crown burns with the truth it was built to bury."
	][region]
