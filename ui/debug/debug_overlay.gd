class_name DebugOverlay
extends CanvasLayer
## Pantalla de pruebas: estado, velocidad, cuerda, vida y último aterrizaje de Lizy.
## Solo escucha señales: puedes quitarla de una escena sin romper nada.

@export var lizy: Player
@export var info_label: Label

var _state_name: StringName = &""
var _rope: float = 0.0
var _health_text: String = "-"
var _last_landing: String = "-"


func _ready() -> void:
	if lizy == null or info_label == null:
		push_warning("DebugOverlay: asigna 'lizy' e 'info_label' en el Inspector.")
		set_process(false)
		return
	_state_name = lizy.current_state()  # Lizy arrancó antes que este nodo.
	lizy.state_changed.connect(_on_state_changed)
	lizy.landed.connect(_on_landed)
	lizy.hook.rope_length_changed.connect(func(length: float) -> void: _rope = length)
	if lizy.health:
		_on_health_changed(lizy.health.current_health, lizy.health.max_health)
		lizy.health.health_changed.connect(_on_health_changed)


func _process(_delta: float) -> void:
	var state_text: String = String(_state_name)
	if _state_name == &"Ground":
		state_text += " (%s)" % Player.GroundMode.keys()[lizy.ground_mode]
	info_label.text = "Estado: %s\nVel X: %4.0f  Vel Y: %4.0f\nCuerda: %3.0f\nVida: %s\nÚltimo aterrizaje: %s" % [
		state_text, lizy.velocity.x, lizy.velocity.y, _rope, _health_text, _last_landing]


func _on_state_changed(_previous: StringName, current: StringName) -> void:
	_state_name = current


func _on_health_changed(current: int, maximum: int) -> void:
	_health_text = "%d / %d" % [current, maximum]


func _on_landed(fall_distance: float, impact_speed: float) -> void:
	if fall_distance > 8.0:
		_last_landing = "%.0f px a %.0f px/s" % [fall_distance, impact_speed]
