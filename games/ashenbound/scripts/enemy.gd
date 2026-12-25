extends CharacterBody2D

var health := 3
var patrol_direction := -1
var patrol_distance := 62.0
var start_x := 0.0
var speed := 42.0
var hit_flash := 0.0
var attack_clock := 0.0


func _ready() -> void:
	start_x = position.x
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 34)
	collision.shape = shape
	collision.position.y = -17.0
	add_child(collision)
	add_to_group("enemies")


func _physics_process(delta: float) -> void:
	hit_flash = maxf(0.0, hit_flash - delta)
	attack_clock += delta
	if health <= 0:
		queue_free()
		return
	if absf(position.x - start_x) >= patrol_distance:
		patrol_direction *= -1
	velocity.x = speed * patrol_direction
	velocity.y += 1450.0 * delta
	move_and_slide()
	for body in get_tree().get_nodes_in_group("player"):
		if is_instance_valid(body) and body is Node2D and global_position.distance_to((body as Node2D).global_position) < 32.0 and attack_clock > 0.85:
			if body.has_method("receive_damage"):
				body.call("receive_damage", 1)
			attack_clock = 0.0
	queue_redraw()


func take_damage(amount: int, from_direction: int) -> void:
	health -= amount
	hit_flash = 0.12
	velocity.x = from_direction * 135.0
	velocity.y = -115.0


func _draw() -> void:
	var body := Color("#fff1cc") if hit_flash > 0.0 else Color("#412d3c")
	draw_rect(Rect2(-10, -26, 20, 22), body)
	draw_rect(Rect2(-12, -32, 24, 9), Color("#a75450"))
	draw_rect(Rect2(-8, -38, 16, 8), Color("#deb77b"))
	draw_rect(Rect2(-6, -34, 3, 3), Color("#301e2b"))
	draw_rect(Rect2(3, -34, 3, 3), Color("#301e2b"))
	draw_rect(Rect2(-9, -5, 7, 7), Color("#2d2937"))
	draw_rect(Rect2(2, -5, 7, 7), Color("#2d2937"))
