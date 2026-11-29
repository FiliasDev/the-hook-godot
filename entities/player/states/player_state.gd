class_name PlayerState
extends State
## Base de los estados de Lizy: da acceso tipado a `lizy`.

var lizy: Lizy


func _ready() -> void:
	lizy = owner as Lizy
	assert(lizy != null, "PlayerState: debe estar dentro de la escena de Lizy.")
