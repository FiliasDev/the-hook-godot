extends PlayerState
## Colgando de un gancho de esquina: W/S sube y baja, Espacio se suelta.
## Arriba del todo, mantener W trepa al borde del muro.
## Si vino de la flecha de esquina, sube sola (y trepa) o baja sola en rapel hasta
## el suelo; pulsar W/S toma el control a mano.

## Impulso vertical al saltar desde la cuerda (negativo = arriba).
@export var release_jump_velocity: float = -380.0
## Impulso horizontal al saltar desde la cuerda con una dirección pulsada.
@export var release_push_x: float = 180.0
## Límite de velocidad al seguir la cuerda (evita teletransportes).
@export var hang_follow_max_speed: float = 900.0
## Segundos manteniendo arriba (con la cuerda al mínimo) para trepar al borde.
@export var mantle_hold_time: float = 0.12

var _mantle_hold: float = 0.0
## -1 sube sola, +1 baja sola (rapel), 0 = a mano.
var _auto_dir: float = 0.0


func enter(_previous: StringName, data: Dictionary) -> void:
	_mantle_hold = 0.0
	_auto_dir = data.get("auto", 0.0)


func physics_update(delta: float) -> void:
	player.update_facing()
	var hook: HookController = player.hook

	if player.just_pressed(&"jump"):
		hook.detach()
		player.velocity = Vector2(player.input_x * release_push_x, release_jump_velocity)
		transition_to(&"Air")
		return

	if absf(player.input_y) > 0.5:
		_auto_dir = 0.0  # El jugador toma el control.
	var climb_input: float = _auto_dir if _auto_dir != 0.0 else player.input_y

	if not hook.rope.climb(climb_input, delta):
		hook.detach()  # El agarre se apagó o se rompió.
		transition_to(&"Air")
		return

	if _try_mantle(delta, climb_input):
		return

	# Desde la cuerda se apunta hacia arriba por defecto (siguiente gancho o pared).
	player.update_hook_aim(minf(player.input_y, -0.5))
	if player.just_pressed(&"hook") and player.try_fire_hook():
		return

	var to_target: Vector2 = hook.rope.hang_target_position() - hook.global_position
	player.velocity = (to_target / delta).limit_length(hang_follow_max_speed)
	player.move()
	hook.rope.sync_to(hook.global_position)

	if _auto_dir > 0.0 and player.is_on_floor():
		hook.detach()  # Rapel terminado.
		transition_to(&"Ground")


## Trepa al borde si está arriba del todo y se mantiene arriba (y cabe).
func _try_mantle(delta: float, climb_input: float) -> bool:
	var rope: HookRopeClimb = player.hook.rope
	if not (rope.is_at_top() and climb_input < -0.5):
		_mantle_hold = 0.0
		return false
	_mantle_hold += delta
	if _mantle_hold < mantle_hold_time:
		return false
	var target: Vector2 = rope.anchor.mantle_position()
	if player.test_move(Transform2D(0.0, target), Vector2(0.0, -1.0)):
		return false  # No cabe arriba (techo u obstáculo).
	player.hook.detach()
	player.global_position = target
	player.velocity = Vector2.ZERO
	player.reset_fall()
	transition_to(&"Air")  # Aterriza enseguida en el borde.
	return true


func exit() -> void:
	player.hook.clear_aim()
