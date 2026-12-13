class_name HealthComponent
extends Node
## Vida reutilizable (Lizy, enemigos, jefes). No sabe quién la usa: solo avisa.

signal health_changed(current: int, maximum: int)
signal damaged(amount: int, source: StringName)
signal healed(amount: int)
signal died

@export var max_health: int = 10:
	set(value):
		max_health = maxi(1, value)
		current_health = mini(current_health, max_health)
## Segundos sin recibir daño después de un golpe.
@export var invulnerable_time: float = 0.5

var current_health: int = 10
var _invulnerable_left: float = 0.0


func _ready() -> void:
	current_health = max_health


func _process(delta: float) -> void:
	_invulnerable_left = maxf(0.0, _invulnerable_left - delta)


func is_dead() -> bool:
	return current_health <= 0


## Devuelve el daño aplicado de verdad (0 si era invulnerable o ya estaba muerto).
func damage(amount: int, source: StringName = &"") -> int:
	if amount <= 0 or is_dead() or _invulnerable_left > 0.0:
		return 0
	var applied: int = mini(amount, current_health)
	current_health -= applied
	_invulnerable_left = invulnerable_time
	damaged.emit(applied, source)
	health_changed.emit(current_health, max_health)
	if is_dead():
		died.emit()
	return applied


func heal(amount: int) -> void:
	if amount <= 0 or is_dead():
		return
	var applied: int = mini(amount, max_health - current_health)
	if applied > 0:
		current_health += applied
		healed.emit(applied)
		health_changed.emit(current_health, max_health)


## Vida llena otra vez (al reaparecer).
func reset() -> void:
	current_health = max_health
	_invulnerable_left = 0.0
	health_changed.emit(current_health, max_health)


## Muerte inmediata, ignora la invulnerabilidad (fosos sin fondo, KillZone).
func kill(source: StringName = &"kill") -> void:
	if is_dead():
		return
	_invulnerable_left = 0.0
	damage(current_health, source)
