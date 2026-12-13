class_name HookEnemyPull
extends Node
## Impulso del gancho hacia un enemigo y cuánto dura la parálisis que le causa.
## Sigue al enemigo aunque se mueva. Solo calcula; el estado HookDash mueve al jugador.

## Segundos de parálisis al impactar (el enemigo puede multiplicarlo o romperla).
@export var stun_duration: float = 2.0
@export var pull_speed: float = 720.0
@export var pull_accel: float = 4200.0
## A esta distancia del centro del enemigo cuenta como impacto.
@export var latch_distance: float = 30.0
## Seguridad: si no llega en este tiempo (pared en medio), se suelta.
@export var max_pull_time: float = 0.7
## Al cancelar con salto se conserva esta parte de la velocidad.
@export_range(0.0, 1.5, 0.05) var exit_inertia: float = 0.6

var _speed: float = 0.0
var _time: float = 0.0


func start(origin: Vector2, current_velocity: Vector2, target: Vector2) -> void:
	_time = 0.0
	_speed = maxf(0.0, current_velocity.dot((target - origin).normalized()))


## Velocidad para este frame (frena justo al llegar, sin meterse dentro del enemigo).
func step(origin: Vector2, target: Vector2, delta: float) -> Vector2:
	_time += delta
	_speed = move_toward(_speed, pull_speed, pull_accel * delta)
	var to_target: Vector2 = target - origin
	var dist: float = to_target.length()
	var travel: float = maxf(0.0, dist - latch_distance * 0.8)
	if dist < 0.001 or travel <= 0.0:
		return Vector2.ZERO
	return to_target / dist * minf(_speed, travel / delta)


func has_arrived(origin: Vector2, target: Vector2) -> bool:
	return origin.distance_to(target) <= latch_distance


func timed_out() -> bool:
	return _time >= max_pull_time
