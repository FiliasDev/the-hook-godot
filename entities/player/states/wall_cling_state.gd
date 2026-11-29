extends PlayerState
## Aferrada un instante a la pared tras el impulso. Puede saltar o lanzar
## el gancho otra vez; si no, cae. (Quedarse pegada: Zapatillas de agarre, más adelante.)

## Segundos que aguanta aferrada.
@export var cling_time: float = 0.45
## Salto desde la pared (negativo = arriba).
@export var wall_jump_velocity: float = -420.0
## Empuje horizontal al saltar, alejándose de la pared.
@export var wall_jump_push: float = 220.0

var _normal: Vector2 = Vector2.ZERO
var _time_left: float = 0.0
var _hook_buffered: bool = false


func enter(_previous: StringName, data: Dictionary) -> void:
	_normal = data.get("normal", Vector2.ZERO)
	_time_left = cling_time
	_hook_buffered = data.get("hook_buffered", false)
	lizy.velocity = Vector2.ZERO
	lizy.reset_fall()


func physics_update(delta: float) -> void:
	var hook: HookController = lizy.hook
	_time_left -= delta

	lizy.update_hook_aim()
	var wants_hook: bool = _hook_buffered or Input.is_action_just_pressed(&"hook")
	_hook_buffered = false
	if wants_hook and lizy.try_fire_hook():
		return

	if Input.is_action_just_pressed(&"jump"):
		hook.detach()
		var push_dir: float = signf(_normal.x) if absf(_normal.x) > 0.5 else lizy.input_x
		var jump_y: float = wall_jump_velocity if _normal.y < 0.5 else 0.0  # en techo solo se suelta
		lizy.velocity = Vector2(push_dir * wall_jump_push, jump_y)
		lizy.set_facing(int(signf(push_dir)))
		transition_to(&"Air")
		return

	if _time_left <= 0.0:
		hook.detach()
		transition_to(&"Air")


func exit() -> void:
	lizy.hook.clear_aim()
