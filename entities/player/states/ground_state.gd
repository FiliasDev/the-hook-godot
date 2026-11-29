extends PlayerState
## En el suelo: quieta, caminando o corriendo (ver lizy.ground_mode).


func enter(_previous: StringName, _data: Dictionary) -> void:
	lizy.update_ground_mode()


func physics_update(delta: float) -> void:
	lizy.update_facing()
	if Input.is_action_just_pressed(&"jump"):
		lizy.velocity.y = lizy.stats.jump_velocity
	lizy.apply_horizontal(delta, true)
	lizy.apply_gravity(delta)

	lizy.update_hook_aim()
	if Input.is_action_just_pressed(&"hook") and lizy.try_fire_hook():
		return

	lizy.move()
	if not lizy.is_on_floor():
		transition_to(&"Air")
		return
	lizy.update_ground_mode()
