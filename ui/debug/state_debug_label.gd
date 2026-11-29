class_name StateDebugLabel
extends Label
## Muestra estado y velocidad de Lizy. Solo escucha señales: puedes borrarlo sin romper nada.

@export var lizy: Lizy

var _state_name: StringName = &""
var _rope: float = 0.0


func _ready() -> void:
	if lizy == null:
		text = "StateDebugLabel: asigna 'lizy' en el Inspector"
		set_process(false)
		return
	_state_name = lizy.current_state()  # Lizy arrancó antes que este Label.
	lizy.state_changed.connect(_on_state_changed)
	lizy.hook.rope_length_changed.connect(func(length: float) -> void: _rope = length)


func _process(_delta: float) -> void:
	var state_text: String = String(_state_name)
	if _state_name == &"Ground":
		state_text += " (%s)" % Lizy.GroundMode.keys()[lizy.ground_mode]
	text = "Estado: %s\nVel X: %4.0f  Vel Y: %4.0f\nCuerda: %3.0f" % [
		state_text, lizy.velocity.x, lizy.velocity.y, _rope]


func _on_state_changed(_previous: StringName, current: StringName) -> void:
	_state_name = current
