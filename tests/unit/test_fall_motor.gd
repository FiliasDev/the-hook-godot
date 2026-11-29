extends UnitTest
## Caída progresiva: empieza ligera y gana velocidad con la distancia.

var s: MovementStats = load("res://resources/player/lizy_movement.tres")


## Simula una caída desde quieta. Devuelve [velocidad, distancia] tras `frames`.
func _fall(frames: int) -> Vector2:
	var vy: float = 0.0
	var dist: float = 0.0
	for i: int in frames:
		vy = FallMotor.step(vy, dist, s, DT)
		dist += vy * DT
	return Vector2(vy, dist)


func test_start_is_lighter_than_base_gravity() -> void:
	var first: float = FallMotor.step(1.0, 0.0, s, DT) - 1.0
	expect(first < s.gravity * DT, "al empezar a caer pesa menos que la gravedad base")


func test_gravity_grows_with_distance() -> void:
	expect(FallMotor.fall_multiplier(s.fall_ramp_distance, s) > FallMotor.fall_multiplier(0.0, s),
			"la gravedad crece con la distancia")


func test_rising_uses_base_gravity() -> void:
	var dv: float = FallMotor.step(-300.0, 0.0, s, DT) + 300.0
	expect(is_equal_approx(dv, s.gravity * DT), "al subir usa la gravedad base (salto igual que antes)")


func test_speed_gain_accelerates() -> void:
	var early: float = _fall(15).x - _fall(10).x
	var late: float = _fall(35).x - _fall(30).x
	expect(late > early, "gana velocidad más rápido cuanto más cae (%.0f -> %.0f)" % [early, late])


func test_respects_max_fall_speed() -> void:
	expect(_fall(600).x <= s.max_fall_speed, "nunca pasa max_fall_speed")
