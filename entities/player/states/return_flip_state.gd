extends PlayerState
## Voltereta de vuelta (estilo acróbata): al soltarse del enemigo vuela en arco
## hacia donde empezó el gancho, girando hacia atrás. Frena limpio si choca.
## Saltar la cancela con un salto; el gancho la cancela con un nuevo enganche.

## Velocidad media del recorrido (define cuánto dura).
@export var flip_speed: float = 520.0
## Altura del arco (px).
@export var arc_height: float = 36.0
@export var min_duration: float = 0.22
@export var max_duration: float = 0.6
## Más cerca que esto del origen: no hay voltereta.
@export var min_distance: float = 20.0
## Vueltas completas que da el dibujo.
@export var spins: float = 1.0
## Parte de la velocidad que conserva al terminar (0 = se queda quieta en el aire).
@export_range(0.0, 1.0, 0.05) var exit_inertia: float = 0.3

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _duration: float = 0.0
var _time: float = 0.0


## Punto del arco en t (0..1): sale rápido y frena al llegar.
static func path_point(from: Vector2, to: Vector2, t: float, arc: float) -> Vector2:
	var eased: float = 1.0 - pow(1.0 - t, 2.0)
	return from.lerp(to, eased) + Vector2(0.0, -arc * sin(PI * t))


func enter(_previous: StringName, data: Dictionary) -> void:
	_from = player.global_position
	_to = data.get("origin", _from)
	var dist: float = _from.distance_to(_to)
	_duration = clampf(dist / flip_speed, min_duration, max_duration) if dist >= min_distance else 0.0
	_time = 0.0
	player.velocity = Vector2.ZERO
	player.reset_fall()


func exit() -> void:
	if player.visual:
		player.visual.rotation = 0.0


func physics_update(delta: float) -> void:
	if _duration <= 0.0:
		_finish(false)
		return
	player.update_hook_aim()
	if player.just_pressed(&"hook") and player.try_fire_hook():
		return
	if player.just_pressed(&"jump"):
		player.velocity = Vector2(player.velocity.x * 0.5, player.stats.jump_velocity)
		transition_to(&"Air")
		return

	_time += delta
	var t: float = minf(_time / _duration, 1.0)
	var wanted: Vector2 = path_point(_from, _to, t, arc_height) - player.global_position
	var before: Vector2 = player.global_position
	player.velocity = wanted / delta
	player.move()
	if player.visual:
		# Gira hacia atrás (mira al enemigo mientras se aleja).
		player.visual.rotation = -float(player.facing) * TAU * spins * t
	var moved: float = player.global_position.distance_to(before)
	if player.get_slide_collision_count() > 0 and moved < wanted.length() * 0.5:
		_finish(true)  # Chocó: frena limpio.
	elif t >= 1.0:
		_finish(false)


func _finish(blocked: bool) -> void:
	var dir: Vector2 = (_to - _from).normalized()
	player.velocity = Vector2.ZERO if blocked else dir * flip_speed * exit_inertia
	player.reset_fall()
	transition_to(&"Ground" if player.is_on_floor() else &"Air")
