extends Node
## Autoload "GameSession": estado global de la partida.
## Cuántos jugadores hay (1 = solo Lizy, 2 = coop Lizy + Net) y qué mando usa cada uno.
## Las escenas lo configuran con un CoopManager; el HUD y la cámara escuchan sus señales.

signal player_count_changed(count: int)
## Se reasignaron los mandos (cambio de modo o se conectó/desconectó uno).
signal devices_changed

var player_count: int = 1
var p1_joypad: InputDevices.Joypad = InputDevices.Joypad.AUTO
var p2_joypad: InputDevices.Joypad = InputDevices.Joypad.AUTO


func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	apply_devices()


func configure(count: int, p1: InputDevices.Joypad, p2: InputDevices.Joypad) -> void:
	p1_joypad = p1
	p2_joypad = p2
	player_count = clampi(count, 1, 2)
	apply_devices()
	player_count_changed.emit(player_count)


func set_player_count(count: int) -> void:
	count = clampi(count, 1, 2)
	if count == player_count:
		return
	player_count = count
	apply_devices()
	player_count_changed.emit(player_count)


func is_coop() -> bool:
	return player_count >= 2


func apply_devices() -> void:
	var pads: Array[int] = Input.get_connected_joypads()
	InputDevices.assign(1, InputDevices.resolve(p1_joypad, 1, player_count, pads))
	InputDevices.assign(2, InputDevices.resolve(p2_joypad, 2, player_count, pads))
	devices_changed.emit()


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	apply_devices()
