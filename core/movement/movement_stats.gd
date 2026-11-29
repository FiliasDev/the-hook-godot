class_name MovementStats
extends Resource
## Números del movimiento de Lizy. Se guardan en un .tres
## (res://resources/player/lizy_movement.tres) y se ajustan desde el Inspector.
## Unidades: píxeles por segundo (velocidad) y px/s² (aceleración).

@export_group("Caminar")
@export var walk_speed: float = 150.0
## Qué tan rápido llega a walk_speed desde quieta.
@export var walk_accel: float = 900.0

@export_group("Correr")
@export var run_speed: float = 340.0
## Aceleración por encima de walk_speed (más baja = arranque más "Sonic").
@export var run_accel: float = 420.0

@export_group("Frenado e inercia")
## Frenado en el suelo al soltar la dirección.
@export var ground_friction: float = 1000.0
## Frenado al cambiar de sentido (derrape).
@export var turn_decel: float = 2200.0
## Si va más rápido que el tope (p. ej. sueltas correr), baja suave: conserva inercia.
@export var overspeed_decel: float = 300.0

@export_group("Aire")
## 1 = mismo control que en el suelo, 0 = sin control en el aire.
@export_range(0.0, 1.0, 0.05) var air_control: float = 0.65
@export var air_friction: float = 120.0

@export_group("Salto")
## Negativo = hacia arriba.
@export var jump_velocity: float = -480.0
## Al soltar salto antes de tiempo se multiplica la subida por esto (salto variable).
@export_range(0.0, 1.0, 0.05) var jump_cut: float = 0.45

@export_group("Gravedad y caída")
## Gravedad al subir (y base de la caída).
@export var gravity: float = 1400.0
@export var max_fall_speed: float = 1800.0
## Multiplicador de gravedad al EMPEZAR a caer (bajo = caída ligera).
@export_range(0.0, 3.0, 0.05) var fall_gravity_start: float = 0.45
## Multiplicador de gravedad tras caer fall_ramp_distance píxeles.
@export_range(0.0, 3.0, 0.05) var fall_gravity_end: float = 1.2
## Píxeles de caída hasta llegar a fall_gravity_end.
@export var fall_ramp_distance: float = 260.0
## Opcional: forma de la rampa. X = 0..1 (distancia), Y = 0..1 (de start a end).
## Vacío = rampa recta.
@export var fall_ramp_curve: Curve
