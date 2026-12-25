extends Area2D

signal collected

var pulse := 0.0


func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 24
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()


func _draw() -> void:
	var bob := sin(pulse * 3.0) * 4.0
	draw_circle(Vector2(0, bob), 20, Color("#efa95d33"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -15 + bob), Vector2(11, bob), Vector2(0, 15 + bob), Vector2(-11, bob)
	]), Color("#f6ce77"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -8 + bob), Vector2(5, bob), Vector2(0, 8 + bob), Vector2(-5, bob)
	]), Color("#fff2bd"))


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collected.emit()
		queue_free()
