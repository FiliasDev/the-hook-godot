@tool
class_name CornerAnchor
extends Area2D
## Gancho de ESQUINA SUPERIOR de un muro (peldaño, fierro u orificio).
## Es el único sitio con cuerda controlada: subir, bajar y trepar al borde.
## Colócalo justo en la esquina de arriba del muro. No conoce a Lizy: solo avisa.

signal hooked(by: Node2D)
signal released(by: Node2D)

enum Kind { PELDANO, FIERRO, ORIFICIO }
## Hacia qué lado del gancho está el muro.
## DERECHA = esquina de arriba a la IZQUIERDA del muro (Lizy cuelga a la izquierda).
enum WallSide { DERECHA, IZQUIERDA }

const GROUP: StringName = &"corner_anchors"

@export var kind: Kind = Kind.PELDANO:
	set(value):
		kind = value
		queue_redraw()
@export var enabled: bool = true:
	set(value):
		enabled = value
		queue_redraw()
@export var wall_side: WallSide = WallSide.DERECHA:
	set(value):
		wall_side = value
		queue_redraw()

@export_group("Avanzado")
## Separación entre Lizy y la pared mientras cuelga.
@export var hang_distance: float = 18.0:
	set(value):
		hang_distance = value
		queue_redraw()
## Dónde aparece Lizy al trepar al borde: cuánto hacia dentro del muro...
@export var mantle_inset: float = 24.0:
	set(value):
		mantle_inset = value
		queue_redraw()
## ...y cuánto por encima de la esquina (centro de Lizy).
@export var mantle_height: float = 24.0:
	set(value):
		mantle_height = value
		queue_redraw()
## Largo máximo de cuerda para este gancho. 0 = usa el del gancho de Lizy.
@export var max_rope_override: float = 0.0

## X donde cuelga Lizy respecto al gancho (calculado desde wall_side).
var hang_offset_x: float:
	get:
		return -_wall_dir() * hang_distance

var _highlighted: bool = false


func _ready() -> void:
	add_to_group(GROUP)
	monitoring = false  # Solo es un objetivo; no necesita detectar nada.


func anchor_position() -> Vector2:
	return global_position


## Posición global donde queda Lizy al trepar al borde.
func mantle_position() -> Vector2:
	return global_position + Vector2(_wall_dir() * mantle_inset, -mantle_height)


## Lo llama la mira del gancho para resaltar el objetivo.
func set_highlighted(value: bool) -> void:
	if _highlighted != value:
		_highlighted = value
		queue_redraw()


func notify_hooked(by: Node2D) -> void:
	hooked.emit(by)


func notify_released(by: Node2D) -> void:
	released.emit(by)


func _wall_dir() -> float:
	return 1.0 if wall_side == WallSide.DERECHA else -1.0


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
		# Guías para quien arma el nivel: por dónde cuelga y adónde trepa Lizy.
		var ghost: Color = Color(1, 1, 1, 0.5)
		draw_dashed_line(Vector2.ZERO, Vector2(hang_offset_x, 60.0), ghost, 1.0, 4.0)
		draw_circle(Vector2(hang_offset_x, 60.0), 4.0, ghost)
		var top: Vector2 = Vector2(_wall_dir() * mantle_inset, -mantle_height)
		draw_rect(Rect2(top - Vector2(10, 18), Vector2(20, 36)), ghost, false, 1.0)
