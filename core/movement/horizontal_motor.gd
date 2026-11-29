class_name HorizontalMotor
extends RefCounted
## Cálculo puro de la velocidad horizontal (sin nodos): fácil de probar en tests/unit.


## Devuelve la nueva velocidad X.
## input_dir: -1..1 (stick analógico o teclas). wants_run: botón de correr pulsado.
static func step(vx: float, input_dir: float, wants_run: bool, on_floor: bool,
		s: MovementStats, delta: float) -> float:
	var control: float = 1.0 if on_floor else s.air_control

	# Sin dirección: fricción (en el aire casi nada, para no matar la inercia).
	if is_zero_approx(input_dir):
		var friction: float = s.ground_friction if on_floor else s.air_friction
		return move_toward(vx, 0.0, friction * delta)

	var top: float = (s.run_speed if wants_run else s.walk_speed) * absf(input_dir)
	var target: float = signf(input_dir) * top

	# Cambio de sentido: derrape fuerte.
	if not is_zero_approx(vx) and signf(vx) != signf(input_dir):
		return move_toward(vx, target, s.turn_decel * control * delta)

	# Más rápido que el tope en la misma dirección: baja suave (inercia).
	if absf(vx) > top:
		return move_toward(vx, target, s.overspeed_decel * delta)

	# Acelerar: rápido hasta caminar, más lento hasta correr.
	var accel: float = s.walk_accel if absf(vx) < s.walk_speed else s.run_accel
	return move_toward(vx, target, accel * control * delta)
