class_name MeleeAttack
extends Node2D
## Golpe cuerpo a cuerpo de corto alcance: activa un HitBox un instante delante
## del personaje. No dibuja nada: lo visual (daga de Lizy, descarga de Net)
## escucha attack_started.

signal attack_started(direction: int)
## Golpeó algo (el dueño del HurtBox: enemigo, jefe...).
signal attack_hit(target: Node)
signal attack_finished

@export var hitbox: HitBox
## Distancia del centro del golpe al centro del personaje.
@export var reach: float = 22.0
## Segundos que el golpe puede dañar.
@export var active_time: float = 0.12
## Segundos mínimos entre golpes (más bajo = combos más rápidos).
@export var cooldown: float = 0.22

## 1 = derecha, -1 = izquierda (el último golpe).
var direction: int = 1
var _active_left: float = 0.0
var _cooldown_left: float = 0.0


func _ready() -> void:
	assert(hitbox != null, "MeleeAttack: asigna el HitBox en el Inspector.")
	hitbox.active = false
	hitbox.hit.connect(func(target: HurtBox) -> void: attack_hit.emit(target.owner))


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(0.0, _cooldown_left - delta)
	if _active_left > 0.0:
		_active_left -= delta
		if _active_left <= 0.0:
			hitbox.active = false
			attack_finished.emit()


func is_attacking() -> bool:
	return _active_left > 0.0


func can_attack() -> bool:
	return _cooldown_left <= 0.0


## Devuelve true si el golpe salió (false si aún está en enfriamiento).
func try_attack(dir: int) -> bool:
	if not can_attack():
		return false
	direction = dir if dir != 0 else 1
	hitbox.position.x = reach * direction
	hitbox.active = true
	_active_left = active_time
	_cooldown_left = cooldown
	attack_started.emit(direction)
	return true
