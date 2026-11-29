class_name Lizy
extends CharacterBody2D
## Lizy, hito 1: caminar/correr con inercia, salto provisional y
## escalada de muros gigantes con el gancho (subir/bajar por la cuerda).
## Avisa sus cambios con señales; el nivel nunca necesita conocer este script.

signal state_changed(previous: State, current: State)
signal facing_changed(direction: int)

enum State { IDLE, WALK, RUN, AIR, HANGING }

@export var stats: MovementStats
@export var hook: WallClimbHook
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

var state: State = State.IDLE
var facing: int = 1


func _ready() -> void:
	assert(stats != null, "Lizy: asigna un MovementStats (.tres) en el Inspector.")
	assert(hook != null, "Lizy: asigna el nodo WallClimbHook en el Inspector.")
	hook.detached.connect(_on_hook_detached)


func _physics_process(delta: float) -> void:
	var input_x: float = Input.get_axis(&"move_left", &"move_right")
	var input_y: float = Input.get_axis(&"move_up", &"move_down")
	if state == State.HANGING:
		_physics_hanging(delta, input_x, input_y)
	else:
		_physics_free(delta, input_x, input_y)


# --- Libre: suelo y aire -------------------------------------------------

func _physics_free(delta: float, input_x: float, input_y: float) -> void:
	_update_facing(input_x)
	var on_floor: bool = is_on_floor()

	if not on_floor:
		velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
	if Input.is_action_just_pressed(&"jump") and on_floor:
		velocity.y = stats.jump_velocity
	if Input.is_action_just_released(&"jump") and velocity.y < 0.0:
		velocity.y *= stats.jump_cut

	velocity.x = HorizontalMotor.step(velocity.x, input_x, Input.is_action_pressed(&"run"),
			on_floor, stats, delta)

	hook.update_target(_aim_direction(input_x, input_y))
	if Input.is_action_just_pressed(&"hook") and hook.try_attach():
		velocity = Vector2.ZERO
		_set_state(State.HANGING)
		return

	move_and_slide()
	_set_state(_pick_free_state())


func _pick_free_state() -> State:
	if not is_on_floor():
		return State.AIR
	var speed: float = absf(velocity.x)
	if speed < 5.0:
		return State.IDLE
	if speed > stats.walk_speed + 10.0:
		return State.RUN
	return State.WALK


# --- Colgando de un agarre -----------------------------------------------

func _physics_hanging(delta: float, input_x: float, input_y: float) -> void:
	_update_facing(input_x)

	if Input.is_action_just_pressed(&"jump"):
		_release_with_jump(input_x)
		return

	hook.climb(input_y, delta)
	if state != State.HANGING:
		return  # El agarre se apagó en climb().

	# Desde la cuerda se puede apuntar al siguiente agarre (arriba por defecto).
	hook.update_target(_aim_direction(input_x, minf(input_y, -0.5)))
	if Input.is_action_just_pressed(&"hook"):
		hook.try_attach()  # Cambia de agarre; sigue colgando.

	# Ir hacia el punto donde debería colgar, sin pasarse.
	var to_target: Vector2 = hook.hang_target_position() - hook.global_position
	velocity = (to_target / delta).limit_length(hang_follow_max_speed)
	move_and_slide()
	hook.sync_rope_to_body()  # Si choca con el suelo, la cuerda no sigue creciendo.


func _release_with_jump(input_x: float) -> void:
	hook.detach()  # Emite detached -> _on_hook_detached pone AIR.
	velocity = Vector2(input_x * release_push_x, release_jump_velocity)


func _on_hook_detached(_point: GrapplePoint) -> void:
	velocity = Vector2.ZERO
	_set_state(State.AIR)


# --- Utilidades ----------------------------------------------------------

## Arriba-adelante por defecto; arriba puro si solo se pulsa arriba.
func _aim_direction(input_x: float, input_y: float) -> Vector2:
	var x: float = input_x
	if is_zero_approx(input_x):
		x = 0.0 if input_y < -0.5 else facing * 0.6
	return Vector2(x, -1.0).normalized()


func _update_facing(input_x: float) -> void:
	if is_zero_approx(input_x):
		return
	var new_facing: int = 1 if input_x > 0.0 else -1
	if new_facing != facing:
		facing = new_facing
		if visual:
			visual.scale.x = float(facing)
		facing_changed.emit(facing)


func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	var previous: State = state
	state = new_state
	state_changed.emit(previous, new_state)
