extends PlayerState
## En el aire: salto variable, control aéreo reducido, caída progresiva y ataque.


func physics_update(delta: float) -> void:
	player.update_facing()
	if player.just_released(&"jump") and player.velocity.y < 0.0:
		player.velocity.y *= player.stats.jump_cut
	player.apply_horizontal(delta, false)
	player.apply_gravity(delta)

	if player.just_pressed(&"attack"):
		player.try_attack()

	player.update_hook_aim()
	if player.just_pressed(&"hook") and player.try_fire_hook():
		return

	player.move()
	if player.is_on_floor():
		transition_to(&"Ground")
