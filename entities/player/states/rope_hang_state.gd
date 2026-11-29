extends PlayerState
## Colgando de la cuerda: W/S sube y baja, Espacio se suelta.


func physics_update(delta: float) -> void:
	lizy.update_facing()
	var hook: WallClimbHook = lizy.hook

	if Input.is_action_just_pressed(&"jump"):
		hook.detach()
		lizy.velocity = Vector2(lizy.input_x * lizy.release_push_x, lizy.release_jump_velocity)
		transition_to(&"Air")
		return

	hook.climb(lizy.input_y, delta)
	if not hook.is_attached():
		transition_to(&"Air")  # El agarre se apagó o se rompió.
		return

	hook.update_target(lizy.aim_direction(minf(lizy.input_y, -0.5)))
	if Input.is_action_just_pressed(&"hook"):
		hook.try_attach()

	var to_target: Vector2 = hook.hang_target_position() - hook.global_position
	lizy.velocity = (to_target / delta).limit_length(lizy.hang_follow_max_speed)
	lizy.move()
	hook.sync_rope_to_body()


func exit() -> void:
	lizy.hook.clear_target()
