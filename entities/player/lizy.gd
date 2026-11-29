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
@export var hook: WallClimbHook
@export var state_machine: StateMachine
## Opcional aquí: Lizy no la usa, la exporta para que otros (HUD, debug) la encuentren.
@export var health: HealthComponent
## Nodo que se voltea al mirar a la izquierda (sprites, etc.).
@export var visual: Node2D

@export_group("Soltar la cuerda")
## Impulso vertical al saltar desde la cuerda (negativo = arriba).
@export var release_jump_velocity: float = -380.0
## Impulso horizontal al saltar desde la cuerda con una dirección pulsada.
@export var release_push_x: float = 180.0

@export_group("Colgando")
## Límite de velocidad al seguir la cuerda (evita teletransportes).
@export var hang_follow_max_speed: float = 900.0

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


## Intenta lanzar el gancho al objetivo apuntado. Cambia de estado si engancha.
func try_fire_hook() -> bool:
	if not hook.try_attach():
		return false
	velocity = Vector2.ZERO
	reset_fall()
	state_machine.transition_to(&"RopeHang")
	return true


func update_hook_aim() -> void:
	hook.update_target(aim_direction(input_y))


## Arriba-adelante por defecto; arriba puro si solo se pulsa arriba.
func aim_direction(aim_y: float) -> Vector2:
	var x: float = input_x
	if is_zero_approx(input_x):
		x = 0.0 if aim_y < -0.5 else facing * 0.6
	return Vector2(x, -1.0).normalized()


func update_facing() -> void:
	if is_zero_approx(input_x):
		return
	var new_facing: int = 1 if input_x > 0.0 else -1
	if new_facing != facing:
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
