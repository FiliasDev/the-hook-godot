extends PlayerState
## En el suelo: quieta, caminando o corriendo (ver player.ground_mode). Puede atacar.


func enter(_previous: StringName, _data: Dictionary) -> void:
	player.update_ground_mode()


func exit() -> void:
	player.set_corner_prompt(null)


func physics_update(delta: float) -> void:
	player.update_facing()
	if player.just_pressed(&"jump"):
		player.velocity.y = player.stats.jump_velocity
	player.apply_horizontal(delta, true)
	player.apply_gravity(delta)
	if player.just_pressed(&"attack"):
		player.try_attack()

	player.update_hook_aim()
	# Flecha de esquina: solo en el suelo y si la mira apunta a un gancho de esquina.
	var preview: HookTarget = player.hook.aim.preview
	player.set_corner_prompt(preview.anchor if preview and preview.kind == HookTarget.Kind.CORNER else null)
	if player.just_pressed(&"hook"):
		if player.corner_prompt_anchor():
			if player.start_corner_action():
				return
		elif player.try_fire_hook():
			return

	player.move()
	if not player.is_on_floor():
		transition_to(&"Air")
		return
	player.update_ground_mode()
