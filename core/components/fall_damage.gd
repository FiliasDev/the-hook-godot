class_name FallDamage
extends Node
## Une la señal `landed` de un cuerpo con un HealthComponent.
## Ni Lizy ni la vida se conocen entre sí: este nodo hace de puente.

signal fall_damage_taken(amount: int, impact_speed: float)

@export var stats: FallDamageStats
@export var health: HealthComponent
## Cualquier nodo con la señal landed(fall_distance: float, impact_speed: float).
@export var body: Node


func _ready() -> void:
	assert(stats != null and health != null and body != null,
			"FallDamage: asigna stats, health y body en el Inspector.")
	body.connect(&"landed", _on_landed)


func _on_landed(fall_distance: float, impact_speed: float) -> void:
	var amount: int = health.damage(stats.damage_for(impact_speed, fall_distance), &"fall")
	if amount > 0:
		fall_damage_taken.emit(amount, impact_speed)
