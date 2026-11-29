extends UnitTest
## Movimiento horizontal: aceleración, inercia y derrape.

var s: MovementStats = load("res://resources/player/lizy_movement.tres")


func _simulate(vx: float, dir: float, run: bool, frames: int) -> float:
	for i: int in frames:
		vx = HorizontalMotor.step(vx, dir, run, true, s, DT)
	return vx


func test_reaches_walk_speed() -> void:
	expect(is_equal_approx(_simulate(0.0, 1.0, false, 60), s.walk_speed), "camina a walk_speed en 1 s")


func test_run_is_faster() -> void:
	expect(is_equal_approx(_simulate(0.0, 1.0, true, 120), s.run_speed), "corre a run_speed en 2 s")


func test_inertia_after_release_run() -> void:
	var vx: float = _simulate(s.run_speed, 1.0, false, 6)
	expect(vx > s.walk_speed + 100.0, "conserva inercia al soltar correr (vx=%.0f)" % vx)


func test_turn_is_quicker_than_friction() -> void:
	expect(_simulate(s.run_speed, -1.0, true, 6) < _simulate(s.run_speed, 0.0, true, 6),
			"derrapar frena más que soltar")
