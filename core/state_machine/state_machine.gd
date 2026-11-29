class_name StateMachine
extends Node
## Máquina de estados genérica: sus hijos State son los estados.
## No procesa sola: el dueño llama start() y physics_update() para controlar el orden.

signal state_changed(previous: StringName, current: StringName)

@export var initial_state: State

var current: State = null
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child: Node in get_children():
		var state: State = child as State
		if state:
			state.machine = self
			_states[state.name] = state


## Entra al estado inicial. Llámalo cuando el dueño esté listo.
func start() -> void:
	assert(initial_state != null, "StateMachine: asigna initial_state en el Inspector.")
	current = initial_state
	current.enter(&"", {})
	state_changed.emit(&"", current.name)


func physics_update(delta: float) -> void:
	if current:
		current.physics_update(delta)


func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	var next: State = _states.get(state_name) as State
	assert(next != null, "StateMachine: no existe el estado '%s'." % state_name)
	if next == current:
		return
	var previous: StringName = current.name if current else &""
	if current:
		current.exit()
	current = next
	current.enter(previous, data)
	state_changed.emit(previous, current.name)


func current_name() -> StringName:
	return current.name if current else &""
