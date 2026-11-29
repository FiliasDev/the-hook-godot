@tool
class_name SolidBlock
extends StaticBody2D
## Bloque sólido para armar niveles sin sprites: suelo, muros gigantes, plataformas.
## Cambia "size" en el Inspector; la esquina de arriba-izquierda es la posición.

@export var size: Vector2 = Vector2(128.0, 32.0):
	set(value):
		size = value.max(Vector2(4.0, 4.0))
		queue_redraw()
@export var color: Color = Color(0.35, 0.33, 0.42):
	set(value):
		color = value
		queue_redraw()
## Futuro: el gancho no se incrusta en metal (doc de diseño).
@export var is_metal: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Forma única por bloque, creada al jugar (así no se comparte entre copias).
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.position = size * 0.5
	add_child(collision)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), color)
	draw_rect(Rect2(Vector2.ZERO, size), color.lightened(0.25), false, 1.0)
