class_name InputDevices
extends RefCounted
## Acciones por jugador (p1_*, p2_*) y qué mando escucha cada uno.
## Las teclas y botones se cambian en Proyecto > Configuración > Mapa de entrada;
## aquí solo se reasigna el número de mando (device) en tiempo de juego.

## Qué mando usa un jugador. AUTO decide según el modo y los mandos conectados.
enum Joypad { AUTO, NINGUNO, CUALQUIERA, MANDO_1, MANDO_2, MANDO_3, MANDO_4 }

## device = -1 en Godot significa "cualquier mando".
const ANY_DEVICE: int = -1
## Sin mando: ese jugador solo usa teclado (y mouse si es J1).
const NO_DEVICE: int = -2

## Eventos originales del Mapa de entrada (para poder reasignar varias veces).
static var _original_events: Dictionary[StringName, Array] = {}
static var _assigned: Dictionary[int, int] = {}


## Nombre de la acción de un jugador: action(2, &"jump") -> &"p2_jump".
static func action(player_index: int, base: StringName) -> StringName:
	return StringName("p%d_%s" % [player_index, base])


## Convierte la elección del Inspector en un número de mando real.
static func resolve(choice: Joypad, player_index: int, player_count: int, joypads: Array[int]) -> int:
	match choice:
		Joypad.NINGUNO:
			return NO_DEVICE
		Joypad.CUALQUIERA:
			return ANY_DEVICE
		Joypad.AUTO:
			if player_count <= 1:
				return ANY_DEVICE if player_index == 1 else NO_DEVICE
			# 2J con dos mandos: uno cada uno. Con un solo mando: J1 teclado+mouse, J2 mando.
			if joypads.size() >= 2:
				return joypads[player_index - 1]
			if player_index == 2 and joypads.size() == 1:
				return joypads[0]
			return NO_DEVICE
		_:
			return int(choice) - int(Joypad.MANDO_1)


## Hace que las acciones p<n>_* escuchen solo a `device` (o a ninguno / a todos).
static func assign(player_index: int, device: int) -> void:
	var prefix: String = "p%d_" % player_index
	for action_name: StringName in InputMap.get_actions():
		if not String(action_name).begins_with(prefix):
			continue
		if not _original_events.has(action_name):
			_original_events[action_name] = InputMap.action_get_events(action_name)
		InputMap.action_erase_events(action_name)
		for event: InputEvent in _original_events[action_name]:
			var is_joypad: bool = event is InputEventJoypadButton or event is InputEventJoypadMotion
			if not is_joypad:
				InputMap.action_add_event(action_name, event)
			elif device != NO_DEVICE:
				var copy: InputEvent = event.duplicate()
				copy.device = device
				InputMap.action_add_event(action_name, copy)
	_assigned[player_index] = device


## Mando asignado ahora (ANY_DEVICE si nadie lo cambió).
static func device_for(player_index: int) -> int:
	return _assigned.get(player_index, ANY_DEVICE)


## ¿Este evento de mando es del jugador? (para saber si dejó el mouse).
static func is_from_player_joypad(event: InputEvent, player_index: int) -> bool:
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		return false
	var device: int = device_for(player_index)
	return device == ANY_DEVICE or device == event.device
