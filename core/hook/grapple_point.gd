@tool
class_name GrapplePoint
extends Area2D
## Punto de agarre en un muro gigante (peldaño, fierro u objeto con orificio).
## Colócalo pegado a la cara del muro. No conoce a Lizy: solo avisa con señales.

signal hooked(by: Node2D)
signal released(by: Node2D)

enum Kind { PELDANO, FIERRO, ORIFICIO }

const GROUP: StringName = &"grapple_points"

@export var kind: Kind = Kind.PELDANO:
	set(value):
		kind = value
		queue_redraw()
@export var enabled: bool = true:
	set(value):
		enabled = value
		queue_redraw()
## Dónde cuelga Lizy en X respecto al agarre. Negativo = a la izquierda del muro.
## En el editor se ve como una línea punteada.
@export var hang_offset_x: float = -18.0:
	set(value):
		hang_offset_x = value
		queue_redraw()
## Largo máximo de cuerda para este agarre. 0 = usa el del gancho de Lizy.
@export var max_rope_override: float = 0.0

var _highlighted: bool = false


func _ready() -> void:
	add_to_group(GROUP)
	monitoring = false  # Solo es un objetivo; no necesita detectar nada.


func anchor_position() -> Vector2:
	return global_position


## Lo llama el gancho para resaltar el objetivo apuntado.
func set_highlighted(value: bool) -> void:
	if _highlighted != value:
		_highlighted = value
		queue_redraw()


func notify_hooked(by: Node2D) -> void:
	hooked.emit(by)


func notify_released(by: Node2D) -> void:
	released.emit(by)


func _draw() -> void:
	# Dibujo provisional hasta tener sprites.
	var col: Color = Color(1.0, 0.85, 0.2) if enabled else Color(0.4, 0.4, 0.4)
	if _highlighted:
		col = Color(0.3, 1.0, 0.5)
	match kind:
		Kind.PELDANO:
			draw_rect(Rect2(-8.0, -2.0, 16.0, 4.0), col)
		Kind.FIERRO:
			draw_line(Vector2(-10.0, 0.0), Vector2(10.0, 0.0), col, 3.0)
			draw_circle(Vector2(-10.0, 0.0), 3.0, col)
		Kind.ORIFICIO:
			draw_arc(Vector2.ZERO, 5.0, 0.0, TAU, 16, col, 2.0)
	if _highlighted:
		draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 24, col, 1.0)
	if Engine.is_editor_hint():
		# Guía para quien arma el nivel: por dónde colgará Lizy.
		draw_dashed_line(Vector2.ZERO, Vector2(hang_offset_x, 60.0), Color(1, 1, 1, 0.5), 1.0, 4.0)
		draw_circle(Vector2(hang_offset_x, 60.0), 4.0, Color(1, 1, 1, 0.5))
