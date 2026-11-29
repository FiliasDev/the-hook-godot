class_name HookRopeClimb
extends Node
## Cuerda controlada en un gancho de esquina: subir y bajar a mano.
## Solo calcula el largo y dónde colgar; Lizy decide cómo moverse.

signal rope_length_changed(length: float)

@export var climb_speed: float = 150.0
@export var descend_speed: float = 220.0
@export var min_rope_length: float = 20.0
@export var max_rope_length: float = 360.0

var anchor: GrapplePoint = null
## Distancia vertical entre el agarre y el origen del gancho.
var rope_length: float = 0.0


func is_attached() -> bool:
	return anchor != null


func attach(point: GrapplePoint, origin: Vector2) -> void:
	anchor = point
	rope_length = -1.0
	_set_rope_length(origin.y - point.anchor_position().y)


func release() -> GrapplePoint:
	var point: GrapplePoint = anchor
	anchor = null
	return point


## input_y: -1 sube, +1 baja. Devuelve false si el agarre se apagó o rompió.
func climb(input_y: float, delta: float) -> bool:
	if not is_instance_valid(anchor) or not anchor.enabled:
		return false
	if not is_zero_approx(input_y):
		var speed: float = climb_speed if input_y < 0.0 else descend_speed
		_set_rope_length(rope_length + input_y * speed * delta)
	return true


func is_at_top() -> bool:
	return is_attached() and rope_length <= min_rope_length + 0.5


## Posición global donde debería quedar el origen del gancho.
func hang_target_position() -> Vector2:
	return anchor.anchor_position() + Vector2(anchor.hang_offset_x, rope_length)


## Tras moverse, ajusta la cuerda a la posición real (p. ej. si tocó el suelo).
func sync_to(origin: Vector2) -> void:
	if is_attached():
		_set_rope_length(origin.y - anchor.anchor_position().y)


func _set_rope_length(value: float) -> void:
	var max_len: float = anchor.max_rope_override if anchor.max_rope_override > 0.0 else max_rope_length
	var clamped: float = clampf(value, min_rope_length, max_len)
	if not is_equal_approx(clamped, rope_length):
		rope_length = clamped
		rope_length_changed.emit(rope_length)
