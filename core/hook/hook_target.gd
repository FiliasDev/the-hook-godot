class_name HookTarget
extends RefCounted
## A dónde apunta o está enganchado el gancho.
## CORNER = gancho de esquina (cuerda controlada). SURFACE = cualquier pared (impulso).

enum Kind { CORNER, SURFACE }

var kind: Kind = Kind.SURFACE
var position: Vector2 = Vector2.ZERO
## Normal de la superficie (hacia fuera de la pared).
var normal: Vector2 = Vector2.ZERO
## Solo en CORNER.
var anchor: CornerAnchor = null


static func corner(point: CornerAnchor) -> HookTarget:
	var t: HookTarget = HookTarget.new()
	t.kind = Kind.CORNER
	t.anchor = point
	t.position = point.anchor_position()
	return t


static func surface(hit_position: Vector2, hit_normal: Vector2) -> HookTarget:
	var t: HookTarget = HookTarget.new()
	t.kind = Kind.SURFACE
	t.position = hit_position
	t.normal = hit_normal
	return t


## Posición actual (un agarre podría moverse).
func current_position() -> Vector2:
	return anchor.anchor_position() if kind == Kind.CORNER and is_instance_valid(anchor) else position
