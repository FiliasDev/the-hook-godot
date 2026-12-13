class_name CoopManager
extends Node
## Activa el modo 1 jugador (solo Lizy) o cooperativo local (Lizy + Net) en una escena.
## Pon a Lizy y a Net en la escena y asígnalos aquí. En el juego:
## F2 o el botón + / Start del mando = Net entra o sale (acción "coop_toggle").

signal mode_changed(player_count: int)

@export var player_one: Player
@export var player_two: Player
## 1 = solo Lizy, 2 = Lizy + Net desde el principio.
@export_range(1, 2) var players_at_start: int = 1
## Qué mando usa cada uno. AUTO: en 1J cualquier mando es de Lizy; en 2J con un
## solo mando, Lizy usa teclado+mouse y Net el mando; con dos, uno cada uno.
@export var p1_joypad: InputDevices.Joypad = InputDevices.Joypad.AUTO
@export var p2_joypad: InputDevices.Joypad = InputDevices.Joypad.AUTO
@export var allow_toggle: bool = true
## Dónde aparece Net al entrar, respecto a Lizy.
@export var join_offset: Vector2 = Vector2(-30.0, -10.0)

func _ready() -> void:
	assert(player_one != null and player_two != null, "CoopManager: asigna player_one y player_two.")
	GameSession.player_count_changed.connect(_apply)
	GameSession.configure(players_at_start, p1_joypad, p2_joypad)


func _unhandled_input(event: InputEvent) -> void:
	if allow_toggle and event.is_action_pressed(&"coop_toggle"):
		set_player_count(1 if player_count() >= 2 else 2)
		get_viewport().set_input_as_handled()


func player_count() -> int:
	return GameSession.player_count


func set_player_count(count: int) -> void:
	GameSession.set_player_count(count)


func _apply(count: int) -> void:
	var coop: bool = count >= 2
	if coop and not player_two.active:
		player_two.set_active(true)  # Primero: estando inactivo no existe en la física.
		var at: Vector2 = player_one.global_position + join_offset
		if player_two.test_move(Transform2D(0.0, at), Vector2(0.0, -1.0)):
			at = player_one.global_position
		player_two.relocate(at)
	elif not coop:
		player_two.set_active(false)
	mode_changed.emit(count)
