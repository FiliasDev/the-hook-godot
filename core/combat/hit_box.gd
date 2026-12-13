class_name HitBox
extends Area2D
## Zona que golpea a los HurtBox que toca mientras está activa (active = true).
## Ataque: activo un instante, golpea una vez a cada uno. Contacto: continuous = true.
## La máscara decide a quién golpea (capa 5 = jugadores, capa 6 = enemigos).

signal hit(hurtbox: HurtBox)

@export var damage: int = 1
## Fuerza del empujón que recibe quien es golpeado.
@export var knockback: float = 200.0
## Nombre del tipo de daño (lo recibe HealthComponent.damaged).
@export var source_name: StringName = &"golpe"
## true: golpea a quien esté dentro en cada frame (la invulnerabilidad limita el daño).
## false: una sola vez por cada activación.
@export var continuous: bool = false
@export var active: bool = false:
	set(value):
		if value and not active:
			_already_hit.clear()
		active = value

var _already_hit: Array[HurtBox] = []


func _physics_process(_delta: float) -> void:
	if not active:
		return
	for area: Area2D in get_overlapping_areas():
		var target: HurtBox = area as HurtBox
		if target == null or (owner != null and target.owner == owner):
			continue
		if not continuous and _already_hit.has(target):
			continue
		if target.receive_hit(self):
			_already_hit.append(target)
			hit.emit(target)
