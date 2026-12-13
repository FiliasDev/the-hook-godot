extends PlayerState
## Enganchada a un enemigo paralizado: el ataque se puede encadenar sin parar.
## Saltar o gancho = soltarse. Al soltarse (o si termina la parálisis) hace la
## voltereta de vuelta hacia donde empezó el gancho (ReturnFlip).

## Dónde se queda respecto al enemigo (x hacia el lado por donde llegó).
@export var latch_offset: Vector2 = Vector2(22.0, -4.0)
## Límite de velocidad al seguir al enemigo.
@export var follow_max_speed: float = 900.0

var enemy: StunnableBody = null
var _origin: Vector2 = Vector2.ZERO
var _side: float = -1.0


func enter(_previous: StringName, data: Dictionary) -> void:
	enemy = data.get("enemy") as StunnableBody
	_origin = data.get("origin", player.global_position)
	_side = signf(player.global_position.x - enemy.global_position.x)
	if is_zero_approx(_side):
		_side = -float(player.facing)
	player.set_facing(-int(_side))  # Mirando al enemigo.
	player.velocity = Vector2.ZERO
	player.reset_fall()


func exit() -> void:
	enemy = null


func physics_update(delta: float) -> void:
	if not is_instance_valid(enemy) or not enemy.can_be_latched() or not enemy.is_stunned():
		_release()  # Murió o terminó la parálisis (si la rompió, su onda ya nos empuja).
		return
	if player.just_pressed(&"jump") or player.just_pressed(&"hook"):
		_release()
		return
	if player.just_pressed(&"attack"):
		player.try_attack()

	var goal: Vector2 = enemy.global_position + Vector2(_side * latch_offset.x, latch_offset.y)
	player.velocity = ((goal - player.global_position) / delta).limit_length(follow_max_speed)
	player.move()
	player.reset_fall()


func _release() -> void:
	player.hook.detach()
	transition_to(&"ReturnFlip", {"origin": _origin})
