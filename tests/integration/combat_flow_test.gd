extends Node
## Prueba automática del bucle de combate y del coop en sandbox_combate_coop.tscn.
## Correr sin editor:
##   godot --headless --path . res://tests/integration/combat_flow_test.tscn
## Sale con código 0 si todo pasa.

const SANDBOX: PackedScene = preload("res://tests/sandbox_combate_coop.tscn")

var fails: int = 0
var level: Node
var lizy: Player
var net: Player


func _ready() -> void:
	level = SANDBOX.instantiate()
	add_child(level)
	lizy = level.get_node(^"Jugadores/Lizy") as Player
	net = level.get_node(^"Jugadores/Net") as Player
	await _frames(20)
	await _test_one_player_mode()
	await _test_hook_stun_attack_and_flip()
	await _test_armored_breaks_stun()
	await _test_coop_net_keyboard_hook()
	await _test_camera_rescue()
	print("OK" if fails == 0 else "FALLARON %d pruebas" % fails)
	get_tree().quit(fails)


func _test_one_player_mode() -> void:
	print("Modo 1J")
	expect(GameSession.player_count == 1, "arranca en 1 jugador")
	expect(lizy.active and not net.active and not net.visible, "Net fuera de la partida")
	expect(lizy.is_on_floor(), "Lizy en el suelo")


func _test_hook_stun_attack_and_flip() -> void:
	print("Gancho a enemigo + parálisis + ataque + voltereta")
	var enemy: Enemy = level.get_node(^"Enemigos/Patrulla1") as Enemy
	lizy.relocate(Vector2(enemy.global_position.x - 150.0, -20.0))
	await _frames(10)
	var origin: Vector2 = lizy.global_position
	lizy.cursor_override = enemy.hook_point()
	await _frames(2)
	expect(lizy.hook.aim.preview != null and lizy.hook.aim.preview.kind == HookTarget.Kind.ENEMY,
			"la mira elige al enemigo")
	await _press(lizy, &"hook")
	expect(lizy.current_state() == &"HookDash", "estado HookDash tras disparar")
	await _wait_state(lizy, &"EnemyLatch", 60)
	expect(lizy.current_state() == &"EnemyLatch", "llega y queda enganchada (EnemyLatch)")
	expect(enemy.is_stunned(), "enemigo paralizado")
	expect(is_equal_approx(enemy.stun_total, lizy.hook.enemy_pull.stun_duration), "parálisis = stun_duration (2 s)")
	var hp_before: int = enemy.health.current_health
	for i: int in 3:
		await _press(lizy, &"attack")
		await _frames(int(lizy.melee.cooldown * 60.0) + 1)
	expect(enemy.health.current_health == hp_before - 3, "3 ataques encadenados quitan 3 de vida (%d -> %d)" % [
			hp_before, enemy.health.current_health])
	expect(enemy.is_stunned(), "sigue paralizado mientras se golpea")
	await _press(lizy, &"jump")
	expect(lizy.current_state() == &"ReturnFlip", "saltar = voltereta de vuelta")
	await _wait_until(func() -> bool: return lizy.current_state() != &"ReturnFlip", 60)
	var dist: float = lizy.global_position.distance_to(origin)
	expect(dist < 40.0, "la voltereta vuelve cerca del origen (%.0f px)" % dist)
	lizy.cursor_override = Vector2.INF
	await _frames(30)


func _test_armored_breaks_stun() -> void:
	print("Blindado rompe la parálisis")
	var enemy: Enemy = level.get_node(^"Enemigos/Blindado1") as Enemy
	await _wait_until(func() -> bool: return enemy.can_be_hooked(), 120)
	lizy.relocate(Vector2(enemy.global_position.x - 140.0, -20.0))
	await _frames(10)
	var broken: Array[bool] = [false]
	enemy.stun_ended.connect(func(was_broken: bool) -> void: broken[0] = was_broken, CONNECT_ONE_SHOT)
	var hp_before: int = lizy.health.current_health
	lizy.cursor_override = enemy.hook_point()
	await _frames(1)
	await _press(lizy, &"hook")
	await _wait_state(lizy, &"EnemyLatch", 60)
	expect(enemy.is_stunned(), "blindado paralizado")
	await _wait_until(func() -> bool: return not enemy.is_stunned(), 120)
	expect(broken[0], "la rompe antes de tiempo (broken = true)")
	await _frames(3)
	expect(lizy.health.current_health < hp_before, "la sacudida hace daño a Lizy")
	expect(lizy.current_state() == &"Air" or lizy.current_state() == &"Ground", "Lizy sale despedida")
	lizy.cursor_override = Vector2.INF
	await _frames(60)


func _test_coop_net_keyboard_hook() -> void:
	print("Coop 2J: Net entra y usa el gancho con teclado")
	GameSession.set_player_count(2)
	await _frames(5)
	expect(net.active and net.visible, "Net entra en la partida")
	var enemy: Enemy = level.get_node(^"Enemigos/Patrulla1") as Enemy
	await _wait_until(func() -> bool: return enemy.can_be_hooked(), 300)
	net.relocate(Vector2(enemy.global_position.x - 120.0, -20.0))
	await _frames(10)
	expect(not net.uses_mouse_aim(), "Net no usa el mouse")
	Input.action_press(&"p2_move_right")
	await _frames(1)
	await _press(net, &"hook")
	Input.action_release(&"p2_move_right")
	await _wait_state(net, &"EnemyLatch", 60)
	expect(net.current_state() == &"EnemyLatch", "Net se engancha con p2_hook + p2_move_right")
	await _press(net, &"attack")
	expect(net.melee.is_attacking(), "Net ataca con p2_attack")
	await _press(net, &"jump")
	await _wait_until(func() -> bool: return net.current_state() != &"ReturnFlip", 60)


func _test_camera_rescue() -> void:
	print("Cámara compartida: rescate fuera de pantalla")
	var cam: SharedCamera = level.get_node(^"CamaraCompartida") as SharedCamera
	expect(cam.is_current(), "la cámara compartida es la activa")
	lizy.relocate(Vector2(-300.0, -20.0))
	net.relocate(Vector2(2600.0, -20.0))
	var rescued: Array[bool] = [false]
	cam.player_rescued.connect(func(_b: Node2D) -> void: rescued[0] = true, CONNECT_ONE_SHOT)
	await _wait_until(func() -> bool: return rescued[0], int(cam.rescue_after * 60.0) + 60)
	expect(rescued[0], "Net vuelve junto a Lizy")
	expect(net.global_position.distance_to(lizy.global_position) < 80.0, "Net quedó cerca de Lizy")


# --- Ayudas -----------------------------------------------------------------

func expect(ok: bool, label: String) -> void:
	print(("  ✓ " if ok else "  ✗ ") + label)
	if not ok:
		fails += 1


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().physics_frame


## Pulsa una acción del jugador y la suelta tras procesarse un frame de física.
func _press(player: Player, base: StringName) -> void:
	var action: StringName = player.action_name(base)
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)


func _wait_state(player: Player, state: StringName, max_frames: int) -> void:
	await _wait_until(func() -> bool: return player.current_state() == state, max_frames)


func _wait_until(condition: Callable, max_frames: int) -> void:
	for i: int in max_frames:
		if condition.call():
			return
		await get_tree().physics_frame
