class_name Player
extends CharacterBody2D
## Base común de Lizy (J1) y Net (J2): mismas físicas, gancho y combate.
## Solo cambian `character`, `player_index` (qué acciones p1_/p2_ lee) y lo visual.
## La lógica de cada situación vive en los estados (entities/player/states/).
## Avisa todo con señales para conectar animaciones, HUD y sonidos.

signal state_changed(previous: StringName, current: StringName)
signal facing_changed(direction: int)
## Al tocar suelo tras estar en el aire. Lo escucha FallDamage.
signal landed(fall_distance: float, impact_speed: float)
## En el suelo, la mira apunta a un gancho de esquina: se puede subir o hacer rapel.
## anchor = null y action = NONE cuando deja de estar disponible. Lo escucha CornerArrow.
signal corner_prompt_changed(anchor: CornerAnchor, action: CornerAction)
## Recibió un golpe (ya se aplicó el empujón). Para animación/sonido de daño.
signal hurt(amount: int, from_position: Vector2)
## Entró o salió de la partida (en coop, Net puede entrar y salir).
signal active_changed(active: bool)

enum Character { LIZY, NET }
enum GroundMode { IDLE, WALK, RUN }
## Qué hace la flecha de esquina: SUBIR (esquina arriba) o RAPEL (esquina a los pies).
enum CornerAction { NONE, CLIMB, RAPPEL }
## MOUSE: el gancho va al cursor. TECLADO: 8 direcciones (o stick derecho).
## AUTO: mouse si J1 lo movió último; si tocó el mando, stick/direcciones.
enum AimMode { MOUSE, TECLADO, AUTO }

const GROUP: StringName = &"players"
const _ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down",
		&"run", &"jump", &"hook", &"attack", &"aim_left", &"aim_right", &"aim_up", &"aim_down"]

## Quién es (solo cambia lo visual y el nombre en el HUD).
@export var character: Character = Character.LIZY
## 1 = lee acciones p1_*, 2 = lee p2_*.
@export_range(1, 2) var player_index: int = 1
@export var stats: MovementStats
@export var hook: HookController
@export var state_machine: StateMachine
## Opcional aquí: la usan FallDamage, HUD y debug.
@export var health: HealthComponent
## Nodo que se voltea al mirar a la izquierda (sprites, etc.).
@export var visual: Node2D
## Ataque cuerpo a cuerpo (daga de Lizy / descarga de Net).
@export var melee: MeleeAttack
## Zona donde recibe golpes de enemigos.
@export var hurtbox: HurtBox
@export var aim_mode: AimMode = AimMode.AUTO
## Multiplica el empujón al recibir un golpe (0 = no lo empujan).
@export var hurt_knockback_scale: float = 1.0

var facing: int = 1
var ground_mode: GroundMode = GroundMode.IDLE
## Entrada del frame actual (la leen los estados).
var input_x: float = 0.0
var input_y: float = 0.0
## false = fuera de la partida (Net en modo 1 jugador).
var active: bool = true

## Solo para pruebas automáticas: si es finito, se usa en vez del mouse.
var cursor_override: Vector2 = Vector2.INF

var _fall_start_y: float = 0.0
var _corner_prompt_anchor: CornerAnchor = null
var _corner_prompt_action: CornerAction = CornerAction.NONE
var _actions: Dictionary[StringName, StringName] = {}
var _aim_with_mouse: bool = true


func _ready() -> void:
	assert(stats != null, "Player: asigna un MovementStats (.tres) en el Inspector.")
	assert(hook != null, "Player: asigna el gancho en el Inspector.")
	assert(state_machine != null, "Player: asigna la StateMachine en el Inspector.")
	add_to_group(GROUP)
	for base: StringName in _ACTIONS:
		_actions[base] = InputDevices.action(player_index, base)
	_aim_with_mouse = player_index == 1
	if hurtbox:
		hurtbox.hit_received.connect(_on_hit_received)
	reset_fall()
	state_machine.state_changed.connect(state_changed.emit)
	state_machine.start()


func _physics_process(delta: float) -> void:
	input_x = Input.get_axis(_actions[&"move_left"], _actions[&"move_right"])
	input_y = Input.get_axis(_actions[&"move_up"], _actions[&"move_down"])
	state_machine.physics_update(delta)


func _input(event: InputEvent) -> void:
	# AUTO: recuerda si J1 usó el mouse o el mando por última vez.
	if player_index == 1 and (event is InputEventMouseMotion or event is InputEventMouseButton):
		_aim_with_mouse = true
	elif InputDevices.is_from_player_joypad(event, player_index):
		var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
		if motion == null or absf(motion.axis_value) > 0.5:
			_aim_with_mouse = false


func display_name() -> String:
	return "Lizy" if character == Character.LIZY else "Net"


func current_state() -> StringName:
	return state_machine.current_name()


# --- Entrada por jugador (p1_* / p2_*) ------------------------------------

func is_pressed(base: StringName) -> bool:
	return Input.is_action_pressed(_actions[base])


func just_pressed(base: StringName) -> bool:
	return Input.is_action_just_pressed(_actions[base])


func just_released(base: StringName) -> bool:
	return Input.is_action_just_released(_actions[base])


## Nombre real de la acción (p. ej. &"p2_jump"), útil para pruebas.
func action_name(base: StringName) -> StringName:
	return _actions[base]


# --- Entrar / salir / reaparecer -----------------------------------------

## Activa o saca al jugador de la partida (Net en 1J queda oculto y quieto).
func set_active(value: bool) -> void:
	if active == value:
		return
	active = value
	visible = value
	process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
	if hurtbox:
		hurtbox.enabled = value
	if not value:
		hook.detach()
		velocity = Vector2.ZERO
	active_changed.emit(value)


## Reaparece quieta en `at` (lo usa Respawner).
func respawn(at: Vector2) -> void:
	relocate(at)


## Teletransporta sin tocar la vida (respawn, rescate de la cámara compartida).
func relocate(at: Vector2) -> void:
	hook.detach()
	global_position = at
	velocity = Vector2.ZERO
	if visual:
		visual.rotation = 0.0
	reset_fall()
	state_machine.transition_to(&"Air")


# --- Utilidades que usan los estados --------------------------------------

func apply_horizontal(delta: float, on_floor: bool) -> void:
	velocity.x = HorizontalMotor.step(velocity.x, input_x, is_pressed(&"run"),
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


## Golpe cuerpo a cuerpo hacia donde mira. Devuelve true si salió.
func try_attack() -> bool:
	return melee != null and melee.try_attack(facing)


## Lanza el gancho a lo que haya en la mira y cambia de estado según el tipo:
## esquina -> RopeHang (cuerda) · pared -> Zip (impulso) · enemigo -> HookDash.
func try_fire_hook() -> bool:
	var target: HookTarget = hook.fire()
	if target == null:
		return false
	reset_fall()
	match target.kind:
		HookTarget.Kind.CORNER:
			velocity = Vector2.ZERO
			state_machine.transition_to(&"RopeHang")
		HookTarget.Kind.ENEMY:
			state_machine.transition_to(&"HookDash", {"target": target})
		_:
			state_machine.transition_to(&"Zip", {"target": target})
	return true


## ¿Apunta con el mouse ahora mismo? (J1 en MOUSE, o AUTO tras mover el mouse).
func uses_mouse_aim() -> bool:
	if cursor_override.is_finite():
		return true
	match aim_mode:
		AimMode.MOUSE:
			return true
		AimMode.AUTO:
			return _aim_with_mouse
	return false


## Con mouse apunta al cursor. Si no: stick derecho, o 8 direcciones con input_x/aim_y
## (los estados pueden forzar "arriba" pasando aim_y).
func update_hook_aim(aim_y: float = input_y) -> void:
	if uses_mouse_aim():
		var cursor: Vector2 = cursor_world_position()
		hook.update_aim((cursor - hook.global_position).normalized(), cursor)
		return
	var stick: Vector2 = Input.get_vector(_actions[&"aim_left"], _actions[&"aim_right"],
			_actions[&"aim_up"], _actions[&"aim_down"])
	if stick.length() > 0.35:
		hook.update_aim(stick.normalized())
	else:
		hook.update_aim(aim_direction(input_x, aim_y))


## Posición del mouse en el mundo (respeta la cámara).
func cursor_world_position() -> Vector2:
	return cursor_override if cursor_override.is_finite() else get_global_mouse_position()


# --- Flecha de esquina (solo en el suelo) -------------------------------

## Qué acción ofrecería este gancho de esquina estando en el suelo.
func corner_action_for(anchor: CornerAnchor) -> CornerAction:
	if anchor == null:
		return CornerAction.NONE
	# Esquina a la altura de los pies o más abajo = estoy arriba del muro: rapel.
	return CornerAction.RAPPEL if anchor.anchor_position().y >= global_position.y else CornerAction.CLIMB


## La llama Ground cada frame con lo que haya en la mira (null = nada).
func set_corner_prompt(anchor: CornerAnchor) -> void:
	var action: CornerAction = corner_action_for(anchor)
	if anchor == _corner_prompt_anchor and action == _corner_prompt_action:
		return
	_corner_prompt_anchor = anchor
	_corner_prompt_action = action
	corner_prompt_changed.emit(anchor, action)


func corner_prompt_anchor() -> CornerAnchor:
	return _corner_prompt_anchor


## Activa la flecha: sube sola por la cuerda o baja en rapel. Devuelve true si empezó.
func start_corner_action() -> bool:
	var anchor: CornerAnchor = _corner_prompt_anchor
	var action: CornerAction = _corner_prompt_action
	if anchor == null:
		return false
	if action == CornerAction.RAPPEL:
		# Colgarse justo bajo la esquina, del lado de la pared (si cabe).
		var hang_origin: Vector2 = anchor.anchor_position() + Vector2(anchor.hang_offset_x, hook.rope.min_rope_length)
		var body_target: Vector2 = hang_origin - hook.position
		if test_move(Transform2D(0.0, body_target), Vector2(0.0, 1.0)):
			return false
		if hook.fire() == null:
			return false
		global_position = body_target
		hook.rope.sync_to(hook.global_position)
	elif hook.fire() == null:
		return false
	velocity = Vector2.ZERO
	reset_fall()
	set_corner_prompt(null)
	state_machine.transition_to(&"RopeHang", {"auto": 1.0 if action == CornerAction.RAPPEL else -1.0})
	return true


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


# --- Golpes recibidos -------------------------------------------------------

func _on_hit_received(hitbox: HitBox, applied: int) -> void:
	var force: float = hitbox.knockback * hurt_knockback_scale
	if force > 0.0:
		var dir: float = signf(global_position.x - hitbox.global_position.x)
		if is_zero_approx(dir):
			dir = -float(facing)
		hook.detach()
		velocity = Vector2(dir * force, -force * 0.55)
		reset_fall()
		state_machine.transition_to(&"Air")
	hurt.emit(applied, hitbox.global_position)
