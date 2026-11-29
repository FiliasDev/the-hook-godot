class_name HookZip
extends Node
## Impulso automático hacia el punto de la pared donde se clavó el gancho.
## Arranca con la velocidad que ya llevaba Lizy en esa dirección (inercia).

@export var zip_speed: float = 650.0
@export var zip_accel: float = 3200.0
## A esta distancia del punto se considera que llegó.
@export var arrive_distance: float = 14.0
## Seguridad: si tarda más que esto, termina igual.
@export var max_zip_time: float = 0.8
## Al cancelar con salto se conserva esta parte de la velocidad (tipo Sonic).
@export_range(0.0, 1.5, 0.05) var exit_inertia: float = 0.7

var _target: Vector2 = Vector2.ZERO
var _speed: float = 0.0
var _time: float = 0.0


func start(target: Vector2, origin: Vector2, current_velocity: Vector2) -> void:
	_target = target
	_time = 0.0
	_speed = maxf(0.0, current_velocity.dot((target - origin).normalized()))


## Velocidad para este frame (sin pasarse del punto).
func step(origin: Vector2, delta: float) -> Vector2:
	_time += delta
	_speed = move_toward(_speed, zip_speed, zip_accel * delta)
	var to_target: Vector2 = _target - origin
	var dist: float = to_target.length()
	if dist < 0.001:
		return Vector2.ZERO
	return to_target / dist * minf(_speed, dist / delta)


func is_done(origin: Vector2) -> bool:
	return origin.distance_to(_target) <= arrive_distance or _time >= max_zip_time
