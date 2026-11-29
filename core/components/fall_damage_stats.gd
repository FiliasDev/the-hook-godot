class_name FallDamageStats
extends Resource
## Cuánto duele aterrizar. Se mide por velocidad de impacto (px/s).
## Referencia con lizy_movement.tres: 250 px de caída ≈ 755 px/s, 300 px ≈ 850,
## 400 px ≈ 1035, 600 px ≈ 1315, 900 px ≈ 1650.

## Por debajo de esta velocidad no hay daño.
@export var safe_impact_speed: float = 900.0
## Puntos de daño por cada `speed_per_damage` px/s por encima de lo seguro.
@export var speed_per_damage: float = 150.0
## Daño máximo por una sola caída (0 = sin límite).
@export var max_damage: int = 0
## Caídas más cortas que esto nunca dañan (p. ej. bajar por la cuerda).
@export var min_fall_distance: float = 120.0


func damage_for(impact_speed: float, fall_distance: float) -> int:
	if fall_distance < min_fall_distance or impact_speed <= safe_impact_speed:
		return 0
	var dmg: int = ceili((impact_speed - safe_impact_speed) / maxf(speed_per_damage, 1.0))
	return mini(dmg, max_damage) if max_damage > 0 else dmg
