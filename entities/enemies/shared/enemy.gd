class_name Enemy
extends StunnableBody
## Enemigo base de pruebas: patrulla (o vuela), daña al tocar, recibe golpes y
## se puede paralizar con el gancho. Los tipos concretos son escenas (.tscn) que
## solo cambian estos @export. Si can_break_stun = true, rompe la parálisis con
## una sacudida (onda de choque) que empuja a quien esté enganchado.

signal defeated
signal respawned

@export var display_name: String = "Robot"
@export var hurtbox: HurtBox
## Daño al tocarlo (se apaga mientras está paralizado).
@export var contact_hitbox: HitBox
## Onda de choque al romper la parálisis (opcional).
@export var special_hitbox: HitBox

@export_group("Movimiento")
@export var move_speed: float = 45.0
## Distancia máxima a cada lado de donde empezó.
@export var patrol_distance: float = 80.0
## Vuela: sin gravedad, flota arriba y abajo.
@export var flying: bool = false
@export var gravity: float = 1200.0
@export var hover_amplitude: float = 6.0
## Cuánto lo empujan los golpes cuando NO está paralizado.
@export var hit_knockback_scale: float = 1.0

@export_group("Tras golpes")
## Segundos sin daño por contacto tras salir de la parálisis.
@export var contact_grace: float = 0.5
## Segundos que la sacudida está activa.
@export var special_active_time: float = 0.18
## 0 = no reaparece. Útil en mapas de prueba.
@export var respawn_delay: float = 4.0

@export_group("Dibujo provisional")
@export var size: Vector2 = Vector2(28.0, 24.0)
@export var body_color: Color = Color(0.85, 0.35, 0.35)

var _dir: float = 1.0
var _start: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _knock_x: float = 0.0
var _flash_left: float = 0.0
var _grace_left: float = 0.0
var _special_left: float = 0.0


func _ready() -> void:
	assert(health != null and hurtbox != null, "Enemy: asigna health y hurtbox en el Inspector.")
	_start = global_position
	hurtbox.hit_received.connect(_on_hit_received)
	health.died.connect(_on_died)
	if contact_hitbox:
		contact_hitbox.continuous = true
	if special_hitbox:
		special_hitbox.active = false


func _physics_process(delta: float) -> void:
	_time += delta
	process_stun(delta)
	_tick_timers(delta)
	if not is_alive():
		return
	if contact_hitbox:
		contact_hitbox.active = not is_stunned() and _grace_left <= 0.0
	if is_stunned():
		velocity.x = 0.0
		velocity.y = 0.0 if flying else velocity.y + gravity * delta
	else:
		_patrol(delta)
	move_and_slide()
	queue_redraw()


func facing() -> float:
	return _dir


func _tick_timers(delta: float) -> void:
	_flash_left = maxf(0.0, _flash_left - delta)
	_grace_left = maxf(0.0, _grace_left - delta)
	_knock_x = move_toward(_knock_x, 0.0, 900.0 * delta)
	if _special_left > 0.0:
		_special_left -= delta
		if _special_left <= 0.0 and special_hitbox:
			special_hitbox.active = false


func _patrol(delta: float) -> void:
	var offset: float = global_position.x - _start.x
	if (offset > patrol_distance and _dir > 0.0) or (offset < -patrol_distance and _dir < 0.0):
		_dir = -_dir
	elif is_on_wall() or (not flying and is_on_floor() and not _has_floor_ahead()):
		_dir = -_dir
	velocity.x = _dir * move_speed + _knock_x
	if flying:
		var target_y: float = _start.y + sin(_time * 2.0) * hover_amplitude
		velocity.y = (target_y - global_position.y) / delta
	else:
		velocity.y += gravity * delta


## ¿Hay suelo un poco más adelante? (para no caerse de las plataformas).
func _has_floor_ahead() -> bool:
	var ahead: Transform2D = global_transform.translated(Vector2(_dir * (size.x * 0.5 + 4.0), 0.0))
	return test_move(ahead, Vector2(0.0, 8.0))


func _on_hit_received(hitbox: HitBox, _applied: int) -> void:
	_flash_left = 0.1
	if not is_stunned():
		_knock_x = signf(global_position.x - hitbox.global_position.x) * hitbox.knockback * hit_knockback_scale


func _on_stun_ended(_broken: bool) -> void:
	_grace_left = contact_grace


func _on_break_stun() -> void:
	if special_hitbox:
		special_hitbox.active = true
		_special_left = special_active_time


func _on_died() -> void:
	end_stun(false)
	visible = false
	hurtbox.enabled = false
	if contact_hitbox:
		contact_hitbox.active = false
	if special_hitbox:
		special_hitbox.active = false
	defeated.emit()
	if respawn_delay > 0.0:
		get_tree().create_timer(respawn_delay).timeout.connect(_respawn)
	else:
		queue_free()


func _respawn() -> void:
	global_position = _start
	velocity = Vector2.ZERO
	health.reset()
	hurtbox.enabled = true
	_grace_left = contact_grace
	visible = true
	respawned.emit()


func _draw() -> void:
	var col: Color = body_color
	if is_stunned():
		col = col.lerp(Color(1.0, 0.95, 0.4), 0.55)
		if break_warning and int(_time * 16.0) % 2 == 0:
			col = Color(1.0, 0.2, 0.2)
	if _flash_left > 0.0:
		col = Color.WHITE
	var rect: Rect2 = Rect2(-size * 0.5, size)
	draw_rect(rect, col)
	draw_rect(rect, col.darkened(0.4), false, 1.5)
	if can_break_stun:
		# Placas de blindaje: se reconoce el que rompe la parálisis.
		draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2(size.x - 4, 4)), Color(0.75, 0.8, 0.9))
	var eye_x: float = _dir * size.x * 0.22
	draw_rect(Rect2(Vector2(eye_x - 3.0, -size.y * 0.2), Vector2(6, 4)), Color(0.1, 0.1, 0.1))
	if is_stunned():
		# Estrellitas girando = paralizado.
		for i: int in 3:
			var a: float = _time * 5.0 + i * TAU / 3.0
			draw_circle(Vector2(cos(a) * 12.0, -size.y * 0.5 - 8.0 + sin(a) * 3.0), 2.0, Color(1, 1, 0.5))
	if _special_left > 0.0 and special_hitbox:
		var shape: CircleShape2D = (special_hitbox.get_child(0) as CollisionShape2D).shape as CircleShape2D
		var radius: float = shape.radius if shape else 48.0
		var k: float = 1.0 - _special_left / special_active_time
		draw_arc(Vector2.ZERO, radius * (0.4 + 0.6 * k), 0.0, TAU, 32, Color(1, 0.4, 0.2, 1.0 - k), 3.0)
