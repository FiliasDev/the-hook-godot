class_name StunnableBody
extends CharacterBody2D
## Cuerpo que el gancho puede atrapar y paralizar (enemigos, jefes).
## Aquí solo vive la parálisis; el comportamiento (patrulla, ataques) va en la subclase.
## La subclase debe llamar process_stun(delta) en su _physics_process.

## Empezó la parálisis (duration ya con stun_multiplier aplicado).
signal stunned(duration: float, by: Node2D)
## Terminó. broken = true si la rompió antes de tiempo con su movimiento especial.
signal stun_ended(broken: bool)
## Va a romper la parálisis enseguida (para parpadeo o sonido de aviso).
signal stun_break_warning

const HOOK_GROUP: StringName = &"hook_enemies"

@export var health: HealthComponent
## false = el gancho lo ignora.
@export var hookable: bool = true
## Dónde se clava el gancho, relativo al centro.
@export var hook_point_offset: Vector2 = Vector2(0.0, -4.0)

@export_group("Parálisis")
## Multiplica la duración que trae el gancho (1 = completa, 0 = inmune).
@export_range(0.0, 2.0, 0.05) var stun_multiplier: float = 1.0
## Puede romper la parálisis antes de tiempo con un movimiento especial.
@export var can_break_stun: bool = false
## Segundos paralizado antes de romperla (solo si can_break_stun).
@export var break_stun_after: float = 0.8
## Segundos de aviso (parpadeo) antes de romperla.
@export var break_warning_time: float = 0.35
## Tras la parálisis, segundos en que el gancho no lo puede volver a atrapar.
@export var rehook_cooldown: float = 0.35

var stun_time_left: float = 0.0
var stun_total: float = 0.0
## true durante el aviso previo a romper la parálisis.
var break_warning: bool = false
var _stun_elapsed: float = 0.0
var _rehook_left: float = 0.0


func _enter_tree() -> void:
	add_to_group(HOOK_GROUP)


func is_alive() -> bool:
	return health == null or not health.is_dead()


func is_stunned() -> bool:
	return stun_time_left > 0.0


## 1 = recién paralizado, 0 = libre. Para barras de estado.
func stun_ratio() -> float:
	return stun_time_left / stun_total if stun_total > 0.0 else 0.0


func hook_point() -> Vector2:
	return global_position + hook_point_offset


## ¿Puede la mira del gancho elegirlo? (Ya paralizado también vale: combo en coop.)
func can_be_hooked() -> bool:
	return hookable and is_alive() and is_visible_in_tree() and _rehook_left <= 0.0


## ¿Puede alguien seguir enganchado a él?
func can_be_latched() -> bool:
	return is_alive() and is_visible_in_tree()


## Paraliza. Si ya estaba paralizado no se renueva (evita combos infinitos).
func apply_stun(duration: float, by: Node2D = null) -> bool:
	var total: float = duration * stun_multiplier
	if not is_alive() or is_stunned() or total <= 0.0:
		return false
	stun_total = total
	stun_time_left = total
	_stun_elapsed = 0.0
	break_warning = false
	_on_stun_started()
	stunned.emit(total, by)
	return true


## Termina la parálisis ya (al morir, por ejemplo).
func end_stun(broken: bool = false) -> void:
	if is_stunned():
		_finish_stun(broken)


func process_stun(delta: float) -> void:
	_rehook_left = maxf(0.0, _rehook_left - delta)
	if not is_stunned():
		return
	_stun_elapsed += delta
	if can_break_stun and break_stun_after < stun_total:
		if not break_warning and _stun_elapsed >= break_stun_after - break_warning_time:
			break_warning = true
			stun_break_warning.emit()
		if _stun_elapsed >= break_stun_after:
			_on_break_stun()
			_finish_stun(true)
			return
	stun_time_left -= delta
	if stun_time_left <= 0.0:
		_finish_stun(false)


func _finish_stun(broken: bool) -> void:
	stun_time_left = 0.0
	break_warning = false
	_rehook_left = rehook_cooldown
	_on_stun_ended(broken)
	stun_ended.emit(broken)


# --- Para sobrescribir en la subclase ---------------------------------------

func _on_stun_started() -> void:
	pass


func _on_stun_ended(_broken: bool) -> void:
	pass


## Movimiento especial con el que rompe la parálisis (onda de choque, etc.).
func _on_break_stun() -> void:
	pass
