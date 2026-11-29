extends PlayerState
## Impulso automático hacia la pared donde se clavó el gancho.
## Espacio cancela conservando la inercia. Pulsar gancho durante el impulso
## lo deja "guardado" y se lanza en cuanto Lizy se aferra a la pared.

var _target: HookTarget
var _hook_buffered: bool = false


func enter(_previous: StringName, data: Dictionary) -> void:
	_target = data.get("target") as HookTarget
	_hook_buffered = false
	lizy.hook.zip.start(_target.position, lizy.hook.global_position, lizy.velocity)
	if absf(_target.normal.x) > 0.5:
		lizy.set_facing(-int(signf(_target.normal.x)))


func physics_update(delta: float) -> void:
	var hook: HookController = lizy.hook
	if Input.is_action_just_pressed(&"jump"):
		hook.detach()
		lizy.velocity *= hook.zip.exit_inertia
		transition_to(&"Air")
		return

	if Input.is_action_just_pressed(&"hook"):
		_hook_buffered = true

	lizy.velocity = hook.zip.step(hook.global_position, delta)
	lizy.move()

	if lizy.is_on_floor():
		hook.detach()
		transition_to(&"Ground")
	elif lizy.get_slide_collision_count() > 0 or hook.zip.is_done(hook.global_position):
		hook.finish_zip()
		transition_to(&"WallCling", {"normal": _target.normal, "hook_buffered": _hook_buffered})
