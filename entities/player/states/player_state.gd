class_name PlayerState
extends State
## Base de los estados de Lizy y Net: da acceso tipado a `player`.

var player: Player


func _ready() -> void:
	player = owner as Player
	assert(player != null, "PlayerState: debe estar dentro de la escena de un jugador (Lizy/Net).")
