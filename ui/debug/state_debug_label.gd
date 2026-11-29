class_name StateDebugLabel
extends Label
## Muestra estado y velocidad de Lizy. Solo escucha señales: puedes borrarlo sin romper nada.

@export var lizy: Lizy

var _state_name: String = "IDLE"
var _rope: float = 0.0


func _ready() -> void:
	if lizy == null:
		text = "StateDebugLabel: asigna 'lizy' en el Inspector"
		set_process(false)
		return
	lizy.state_changed.connect(_on_state_changed)
	lizy.hook.rope_length_changed.connect(func(length: float) -> void: _rope = length)


func _process(_delta: float) -> void:
	text = "Estado: %s\nVel X: %4.0f  Vel Y: %4.0f\nCuerda: %3.0f" % [
		_state_name, lizy.velocity.x, lizy.velocity.y, _rope]


func _on_state_changed(_previous: Lizy.State, current: Lizy.State) -> void:
	_state_name = Lizy.State.keys()[current]
