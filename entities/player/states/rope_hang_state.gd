extends PlayerState
## Colgando de un gancho de esquina: W/S sube y baja, Espacio se suelta.

## Impulso vertical al saltar desde la cuerda (negativo = arriba).
@export var release_jump_velocity: float = -380.0
## Impulso horizontal al saltar desde la cuerda con una dirección pulsada.
@export var release_push_x: float = 180.0
## Límite de velocidad al seguir la cuerda (evita teletransportes).
@export var hang_follow_max_speed: float = 900.0


func physics_update(delta: float) -> void:
	lizy.update_facing()
	var hook: HookController = lizy.hook

	if Input.is_action_just_pressed(&"jump"):
		hook.detach()
		lizy.velocity = Vector2(lizy.input_x * release_push_x, release_jump_velocity)
		transition_to(&"Air")
		return

	if not hook.rope.climb(lizy.input_y, delta):
		hook.detach()  # El agarre se apagó o se rompió.
		transition_to(&"Air")
		return

	# Desde la cuerda se apunta hacia arriba por defecto (siguiente gancho o pared).
	lizy.update_hook_aim(minf(lizy.input_y, -0.5))
	if Input.is_action_just_pressed(&"hook") and lizy.try_fire_hook():
		return

	var to_target: Vector2 = hook.rope.hang_target_position() - hook.global_position
	lizy.velocity = (to_target / delta).limit_length(hang_follow_max_speed)
	lizy.move()
	hook.rope.sync_to(hook.global_position)


func exit() -> void:
	lizy.hook.clear_aim()
