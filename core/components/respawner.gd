class_name Respawner
extends Node
## Al morir, devuelve el cuerpo a su punto de inicio (o a un Marker2D) con vida llena.
## Va en el nivel o en la escena de prueba, no en Lizy.

signal respawned(body: Node2D)

@export var health: HealthComponent
@export var body: Node2D
## Opcional: dónde reaparecer. Vacío = donde empezó el cuerpo.
@export var spawn_point: Marker2D

var _start_position: Vector2


func _ready() -> void:
	assert(health != null and body != null, "Respawner: asigna health y body en el Inspector.")
	_start_position = body.global_position
	health.died.connect(_on_died)


func _on_died() -> void:
	var at: Vector2 = spawn_point.global_position if spawn_point else _start_position
	# Si el cuerpo sabe reaparecer (Lizy), que lo haga él; si no, solo se mueve.
	if body.has_method(&"respawn"):
		body.call(&"respawn", at)
	else:
		body.global_position = at
	health.reset()
	respawned.emit(body)
