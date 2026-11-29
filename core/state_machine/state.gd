class_name State
extends Node
## Un estado de una StateMachine. Hereda de aquí y sobrescribe lo que necesites.
## El nombre del nodo es el nombre del estado (p. ej. "Ground", "Air").

## La máquina que me controla (la asigna StateMachine al arrancar).
var machine: StateMachine


## Al entrar. `data` trae información opcional del estado anterior.
func enter(_previous: StringName, _data: Dictionary) -> void:
	pass


## Al salir, antes de entrar al siguiente.
func exit() -> void:
	pass


## Cada frame de física, solo mientras este estado está activo.
func physics_update(_delta: float) -> void:
	pass


## Atajo para pedir un cambio de estado.
func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	machine.transition_to(state_name, data)
