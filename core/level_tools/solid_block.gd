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
## El gancho NO se clava en metal (se ve con rayas).
@export var is_metal: bool = false:
	set(value):
		is_metal = value
		queue_redraw()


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
	if is_metal:
		# Rayas diagonales = metal.
		var stripe: Color = Color(0.8, 0.85, 0.9, 0.35)
		var step: float = 12.0
		var x: float = -size.y
		while x < size.x:
			var a: Vector2 = Vector2(maxf(x, 0.0), maxf(-x, 0.0))
			var b: Vector2 = Vector2(minf(x + size.y, size.x), minf(size.x - x, size.y))
			draw_line(a, b, stripe, 1.0)
			x += step
