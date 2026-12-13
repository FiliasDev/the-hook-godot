@tool
class_name KillZone
extends Area2D
## Zona de muerte (debajo de fosos sin fondo). Quien entre y tenga "health"
## (Lizy, Net, enemigos) muere y su Respawner lo devuelve al inicio.
## Cambia "size" en el Inspector; la esquina de arriba-izquierda es la posición.

@export var size: Vector2 = Vector2(512.0, 64.0):
	set(value):
		size = value.max(Vector2(8.0, 8.0))
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.position = size * 0.5
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var health: HealthComponent = body.get(&"health") as HealthComponent
	if health:
		health.kill(&"vacio")


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.9, 0.1, 0.2, 0.18))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.9, 0.1, 0.2, 0.6), false, 1.0)
