class_name FallMotor
extends RefCounted
## Gravedad progresiva: al empezar a caer pesa poco y va pesando más
## cuanto más distancia lleva cayendo. Cálculo puro, probado en tests/unit.


## Nueva velocidad Y. fall_distance = píxeles que lleva cayendo desde el punto más alto.
static func step(vy: float, fall_distance: float, s: MovementStats, delta: float) -> float:
	var g: float = s.gravity
	if vy > 0.0:
		g *= fall_multiplier(fall_distance, s)
	return minf(vy + g * delta, s.max_fall_speed)


static func fall_multiplier(fall_distance: float, s: MovementStats) -> float:
	var t: float = clampf(fall_distance / maxf(s.fall_ramp_distance, 1.0), 0.0, 1.0)
	if s.fall_ramp_curve:
		t = clampf(s.fall_ramp_curve.sample_baked(t), 0.0, 1.0)
	return lerpf(s.fall_gravity_start, s.fall_gravity_end, t)
