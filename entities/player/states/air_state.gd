extends PlayerState
## En el aire: salto variable, control aéreo reducido, caída progresiva.


func physics_update(delta: float) -> void:
	lizy.update_facing()
	if Input.is_action_just_released(&"jump") and lizy.velocity.y < 0.0:
		lizy.velocity.y *= lizy.stats.jump_cut
	lizy.apply_horizontal(delta, false)
	lizy.apply_gravity(delta)

	lizy.update_hook_aim()
	if Input.is_action_just_pressed(&"hook") and lizy.try_fire_hook():
		return

	lizy.move()
	if lizy.is_on_floor():
		transition_to(&"Ground")
