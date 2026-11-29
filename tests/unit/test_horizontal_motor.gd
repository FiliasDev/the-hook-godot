extends SceneTree
## Pruebas rápidas del movimiento horizontal, sin abrir el editor:
##   godot --headless -s res://tests/unit/test_horizontal_motor.gd

const DT: float = 1.0 / 60.0

var _fails: int = 0


func _init() -> void:
	var s: MovementStats = load("res://resources/player/lizy_movement.tres")
	_check_reaches_walk_speed(s)
	_check_run_is_faster(s)
	_check_inertia_after_release_run(s)
	_check_turn_is_quicker_than_friction(s)
	print("OK" if _fails == 0 else "FALLARON %d pruebas" % _fails)
	quit(_fails)


func _simulate(s: MovementStats, vx: float, dir: float, run: bool, frames: int) -> float:
	for i: int in frames:
		vx = HorizontalMotor.step(vx, dir, run, true, s, DT)
	return vx


func _check_reaches_walk_speed(s: MovementStats) -> void:
	_expect(is_equal_approx(_simulate(s, 0.0, 1.0, false, 60), s.walk_speed), "camina a walk_speed en 1 s")


func _check_run_is_faster(s: MovementStats) -> void:
	_expect(is_equal_approx(_simulate(s, 0.0, 1.0, true, 120), s.run_speed), "corre a run_speed en 2 s")


func _check_inertia_after_release_run(s: MovementStats) -> void:
	# Al soltar correr no debe caer de golpe a walk_speed (inercia).
	var vx: float = _simulate(s, s.run_speed, 1.0, false, 6)
	_expect(vx > s.walk_speed + 100.0, "conserva inercia al soltar correr (vx=%.0f)" % vx)


func _check_turn_is_quicker_than_friction(s: MovementStats) -> void:
	var turning: float = _simulate(s, s.run_speed, -1.0, true, 6)
	var coasting: float = _simulate(s, s.run_speed, 0.0, true, 6)
	_expect(turning < coasting, "derrapar frena más que soltar")


func _expect(ok: bool, label: String) -> void:
	print(("  ✓ " if ok else "  ✗ ") + label)
	if not ok:
		_fails += 1
