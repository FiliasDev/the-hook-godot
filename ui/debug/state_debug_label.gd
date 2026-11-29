class_name StateDebugLabel
extends Label
## Muestra estado y velocidad de Lizy. Solo escucha señales: puedes borrarlo sin romper nada.

@export var lizy: Lizy

var _state_name: StringName = &""
var _rope: float = 0.0
var _health_text: String = "-"
var _last_landing: String = "-"


func _ready() -> void:
	if lizy == null:
		text = "StateDebugLabel: asigna 'lizy' en el Inspector"
		set_process(false)
		return
	_state_name = lizy.current_state()  # Lizy arrancó antes que este Label.
	lizy.state_changed.connect(_on_state_changed)
	lizy.hook.rope_length_changed.connect(func(length: float) -> void: _rope = length)
	lizy.landed.connect(_on_landed)
	if lizy.health:
		_on_health_changed(lizy.health.current_health, lizy.health.max_health)
		lizy.health.health_changed.connect(_on_health_changed)


func _process(_delta: float) -> void:
	var state_text: String = String(_state_name)
	if _state_name == &"Ground":
		state_text += " (%s)" % Lizy.GroundMode.keys()[lizy.ground_mode]
	text = "Estado: %s\nVel X: %4.0f  Vel Y: %4.0f\nCuerda: %3.0f\nVida: %s\nÚltimo aterrizaje: %s" % [
		state_text, lizy.velocity.x, lizy.velocity.y, _rope, _health_text, _last_landing]


func _on_state_changed(_previous: StringName, current: StringName) -> void:
	_state_name = current


func _on_health_changed(current: int, maximum: int) -> void:
	_health_text = "%d / %d" % [current, maximum]


func _on_landed(fall_distance: float, impact_speed: float) -> void:
	_last_landing = "%.0f px a %.0f px/s" % [fall_distance, impact_speed]
