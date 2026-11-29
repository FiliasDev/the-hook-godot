class_name Lizy
extends CharacterBody2D
## Lizy: cuerpo y utilidades compartidas. La lógica de cada situación vive en
## los estados (entities/player/states/). Avisa todo con señales.

signal state_changed(previous: StringName, current: StringName)
signal facing_changed(direction: int)
## Al tocar suelo tras estar en el aire. Lo escucha FallDamage.
signal landed(fall_distance: float, impact_speed: float)

enum GroundMode { IDLE, WALK, RUN }

@export var stats: MovementStats
@export var hook: HookController
@export var state_machine: StateMachine
## Opcional aquí: Lizy no la usa, la exporta para que otros (HUD, debug) la encuentren.
@export var health: HealthComponent
## Nodo que se voltea al mirar a la izquierda (sprites, etc.).
@export var visual: Node2D

var facing: int = 1
var ground_mode: GroundMode = GroundMode.IDLE
## Entrada del frame actual (la leen los estados).
var input_x: float = 0.0
var input_y: float = 0.0

var _fall_start_y: float = 0.0


func _ready() -> void:
	assert(stats != null, "Lizy: asigna un MovementStats (.tres) en el Inspector.")
	assert(hook != null, "Lizy: asigna el gancho en el Inspector.")
	assert(state_machine != null, "Lizy: asigna la StateMachine en el Inspector.")
	reset_fall()
	state_machine.state_changed.connect(state_changed.emit)
	state_machine.start()


func _physics_process(delta: float) -> void:
	input_x = Input.get_axis(&"move_left", &"move_right")
	input_y = Input.get_axis(&"move_up", &"move_down")
	state_machine.physics_update(delta)


func current_state() -> StringName:
	return state_machine.current_name()


## Reaparece quieta en `at` (lo usa Respawner).
func respawn(at: Vector2) -> void:
	hook.detach()
	global_position = at
	velocity = Vector2.ZERO
	reset_fall()
	state_machine.transition_to(&"Air")


# --- Utilidades que usan los estados --------------------------------------

func apply_horizontal(delta: float, on_floor: bool) -> void:
	velocity.x = HorizontalMotor.step(velocity.x, input_x, Input.is_action_pressed(&"run"),
			on_floor, stats, delta)


func apply_gravity(delta: float) -> void:
	velocity.y = FallMotor.step(velocity.y, fall_distance(), stats, delta)


## Píxeles que lleva cayendo desde el punto más alto del salto/caída.
func fall_distance() -> float:
	return maxf(0.0, global_position.y - _fall_start_y)


## Empieza a medir la caída desde aquí (al engancharse, reaparecer...).
func reset_fall() -> void:
	_fall_start_y = global_position.y


## move_and_slide() + seguimiento de la caída. Úsalo siempre en vez de move_and_slide().
func move() -> void:
	var impact_speed: float = velocity.y
	var was_on_floor: bool = is_on_floor()
	move_and_slide()
	if is_on_floor():
		if not was_on_floor:
			landed.emit(fall_distance(), impact_speed)
		_fall_start_y = global_position.y
	else:
		_fall_start_y = minf(_fall_start_y, global_position.y)


## Lanza el gancho a lo que haya en la mira y cambia de estado según el tipo:
## gancho de esquina -> RopeHang (cuerda controlada); pared -> Zip (impulso).
func try_fire_hook() -> bool:
	var target: HookTarget = hook.fire()
	if target == null:
		return false
	reset_fall()
	if target.kind == HookTarget.Kind.CORNER:
		velocity = Vector2.ZERO
		state_machine.transition_to(&"RopeHang")
	else:
		state_machine.transition_to(&"Zip", {"target": target})
	return true


## aim_y: usa input_y normalmente; los estados pueden forzar "arriba".
func update_hook_aim(aim_y: float = input_y) -> void:
	hook.update_aim(aim_direction(input_x, aim_y))


## Mira del gancho (8 direcciones, siempre hacia arriba o al frente):
## nada = diagonal adelante · solo lado = casi horizontal · arriba+lado = diagonal · solo arriba = vertical.
func aim_direction(aim_x: float, aim_y: float) -> Vector2:
	var up: bool = aim_y < -0.5
	if is_zero_approx(aim_x):
		return Vector2(0.0, -1.0) if up else Vector2(facing * 0.7, -1.0).normalized()
	return Vector2(signf(aim_x), -1.0 if up else -0.35).normalized()


func update_facing() -> void:
	if not is_zero_approx(input_x):
		set_facing(1 if input_x > 0.0 else -1)


func set_facing(new_facing: int) -> void:
	if new_facing != 0 and new_facing != facing:
		facing = new_facing
		if visual:
			visual.scale.x = float(facing)
		facing_changed.emit(facing)


func update_ground_mode() -> void:
	var speed: float = absf(velocity.x)
	if speed < 5.0:
		ground_mode = GroundMode.IDLE
	elif speed > stats.walk_speed + 10.0:
		ground_mode = GroundMode.RUN
	else:
		ground_mode = GroundMode.WALK
