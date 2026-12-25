extends CharacterBody2D

signal health_changed(health: int)

const SPEED := 245.0
const ACCELERATION := 1850.0
const GRAVITY := 1450.0
const JUMP_VELOCITY := -510.0

var health := 3
var facing := 1
var attack_timer := 0.0
var attack_cooldown := 0.0
var invulnerability_timer := 0.0
var combo_step := 0
var animation_clock := 0.0


func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 38)
	collision.shape = shape
	collision.position.y = -19.0
	add_child(collision)
	add_to_group("player")


func _physics_process(delta: float) -> void:
	animation_clock += delta
	attack_timer = maxf(0.0, attack_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)

	if health <= 0:
		if Input.is_key_pressed(KEY_R):
			health = 3
			global_position = Vector2(90, 400)
			velocity = Vector2.ZERO
			health_changed.emit(health)
		else:
			velocity = Vector2.ZERO
			queue_redraw()
			return

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	if direction != 0:
		facing = signi(direction)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
		_start_attack()
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	move_and_slide()
	queue_redraw()


func _start_attack() -> void:
	combo_step = combo_step % 3 + 1
	attack_timer = 0.2
	attack_cooldown = 0.32
	var damage := 1 if combo_step < 3 else 2
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var enemy_node := enemy as Node2D
		var offset: Vector2 = enemy_node.global_position - global_position
		if absf(offset.x) <= 76.0 and absf(offset.y) <= 60.0 and signf(offset.x) == facing:
			if enemy_node.has_method("take_damage"):
				enemy_node.call("take_damage", damage, facing)


func receive_damage(amount: int) -> void:
	if invulnerability_timer > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	invulnerability_timer = 0.9
	velocity.x = -facing * 180.0
	velocity.y = -220.0
	health_changed.emit(health)


func _draw() -> void:
	if invulnerability_timer > 0.0 and int(animation_clock * 18.0) % 2 == 0:
		return
	var bob := 1.0 if is_on_floor() and absf(velocity.x) > 20.0 else 0.0
	var body_color := Color("#e8d8ae")
	draw_rect(Rect2(-8, -29 - bob, 16, 20), Color("#263247"))
	draw_rect(Rect2(-7, -28 - bob, 14, 17), Color("#e2b875"))
	draw_rect(Rect2(-7, -38 - bob, 14, 12), Color("#b85e4f"))
	draw_rect(Rect2(-8, -41 - bob, 16, 5), Color("#f0ca7a"))
	draw_rect(Rect2(-4 + facing * 3, -34 - bob, 3, 3), Color("#263247"))
	draw_rect(Rect2(-7, -9 - bob, 6, 9), Color("#31415b"))
	draw_rect(Rect2(1, -9 - bob, 6, 9), Color("#31415b"))
	draw_rect(Rect2(-8, -2 - bob, 8, 3), Color("#d7bd85"))
	draw_rect(Rect2(0, -2 - bob, 9, 3), Color("#d7bd85"))
	draw_rect(Rect2(-10, -26 - bob, 4, 12), body_color)
	if attack_timer > 0.0:
		var blade := PackedVector2Array([
			Vector2(facing * 8, -24 - bob),
			Vector2(facing * 39, -43 - bob),
			Vector2(facing * 47, -38 - bob),
			Vector2(facing * 14, -18 - bob)
		])
		draw_colored_polygon(blade, Color("#d8eced"))
		draw_line(Vector2(facing * 9, -23 - bob), Vector2(facing * 41, -41 - bob), Color("#f4d18a"), 3)
