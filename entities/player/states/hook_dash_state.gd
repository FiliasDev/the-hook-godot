extends PlayerState
## Impulso del gancho hacia un enemigo. Guarda dónde empezó (origin) para la
## voltereta de vuelta. Al impactar lo paraliza (HookEnemyPull.stun_duration)
## y pasa a EnemyLatch. Saltar cancela conservando parte de la inercia.

var _target: HookTarget
var _origin: Vector2 = Vector2.ZERO


func enter(_previous: StringName, data: Dictionary) -> void:
	_target = data.get("target") as HookTarget
	_origin = player.global_position
	player.hook.enemy_pull.start(player.global_position, player.velocity, _target.current_position())
	var dx: float = _target.current_position().x - player.global_position.x
	if absf(dx) > 1.0:
		player.set_facing(int(signf(dx)))


func physics_update(delta: float) -> void:
	var hook: HookController = player.hook
	var pull: HookEnemyPull = hook.enemy_pull
	var enemy: StunnableBody = _target.enemy
	if not is_instance_valid(enemy) or not enemy.can_be_latched():
		hook.detach()
		transition_to(&"Air")
		return

	if player.just_pressed(&"jump"):
		hook.detach()
		player.velocity *= pull.exit_inertia
		transition_to(&"Air")
		return

	var goal: Vector2 = enemy.global_position
	if not pull.has_arrived(player.global_position, goal):
		player.velocity = pull.step(player.global_position, goal, delta)
		player.move()
	if pull.has_arrived(player.global_position, goal):
		enemy.apply_stun(pull.stun_duration, player)
		transition_to(&"EnemyLatch", {"enemy": enemy, "origin": _origin})
	elif pull.timed_out():
		hook.detach()  # Algo lo bloqueó (pared en medio).
		transition_to(&"Air")
