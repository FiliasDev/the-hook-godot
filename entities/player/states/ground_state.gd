extends PlayerState
## En el suelo: quieta, caminando o corriendo (ver lizy.ground_mode).


func enter(_previous: StringName, _data: Dictionary) -> void:
	lizy.update_ground_mode()


func exit() -> void:
	lizy.set_corner_prompt(null)


func physics_update(delta: float) -> void:
	lizy.update_facing()
	if Input.is_action_just_pressed(&"jump"):
		lizy.velocity.y = lizy.stats.jump_velocity
	lizy.apply_horizontal(delta, true)
	lizy.apply_gravity(delta)

	lizy.update_hook_aim()
	# Flecha de esquina: solo en el suelo y si la mira apunta a un gancho de esquina.
	var preview: HookTarget = lizy.hook.aim.preview
	lizy.set_corner_prompt(preview.anchor if preview and preview.kind == HookTarget.Kind.CORNER else null)
	if Input.is_action_just_pressed(&"hook"):
		if lizy.corner_prompt_anchor():
			if lizy.start_corner_action():
				return
		elif lizy.try_fire_hook():
			return

	lizy.move()
	if not lizy.is_on_floor():
		transition_to(&"Air")
		return
	lizy.update_ground_mode()
