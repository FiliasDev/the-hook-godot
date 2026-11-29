class_name WallClimbHook
extends Node2D
## Gancho para muros gigantes: apunta a un GrapplePoint, se engancha y deja
## subir/bajar por la cuerda. Va como hijo de Lizy. No mueve a Lizy: solo
## calcula dónde debería estar; Lizy decide cómo moverse.

signal attached(point: GrapplePoint)
signal detached(point: GrapplePoint)
signal rope_length_changed(length: float)
## null = no hay agarre a tiro.
signal target_changed(point: GrapplePoint)

@export_group("Apuntado")
## Distancia máxima a la que se puede enganchar.
@export var hook_range: float = 300.0
## Abertura del cono de apuntado (grados a cada lado de la dirección).
@export_range(0.0, 180.0, 1.0) var aim_cone_degrees: float = 70.0
## Capas que bloquean la línea de visión (por defecto "mundo").
@export_flags_2d_physics var line_of_sight_mask: int = 1

@export_group("Cuerda")
@export var climb_speed: float = 150.0
@export var descend_speed: float = 220.0
@export var min_rope_length: float = 20.0
@export var max_rope_length: float = 320.0
## Line2D opcional para dibujar la cuerda.
@export var rope_line: Line2D

var current_point: GrapplePoint = null
## Distancia vertical entre el agarre y el gancho (este nodo).
var rope_length: float = 0.0
var _target: GrapplePoint = null


func _ready() -> void:
	if rope_line:
		rope_line.visible = false


func _process(_delta: float) -> void:
	if rope_line and is_attached():
		rope_line.points = PackedVector2Array([Vector2.ZERO, to_local(current_point.anchor_position())])


func is_attached() -> bool:
	return current_point != null


## Busca el mejor agarre en la dirección de apuntado y lo resalta.
func update_target(aim_dir: Vector2) -> void:
	var best: GrapplePoint = find_best_point(aim_dir)
	if best == _target:
		return
	if is_instance_valid(_target):
		_target.set_highlighted(false)
	_target = best
	if _target:
		_target.set_highlighted(true)
	target_changed.emit(_target)


func clear_target() -> void:
	update_target(Vector2.ZERO)


func find_best_point(aim_dir: Vector2) -> GrapplePoint:
	if aim_dir == Vector2.ZERO:
		return null
	var origin: Vector2 = global_position
	var best: GrapplePoint = null
	var best_score: float = INF
	for node: Node in get_tree().get_nodes_in_group(GrapplePoint.GROUP):
		var p: GrapplePoint = node as GrapplePoint
		if p == null or not p.enabled or p == current_point:
			continue
		var to_point: Vector2 = p.anchor_position() - origin
		var dist: float = to_point.length()
		if dist < 1.0 or dist > hook_range:
			continue
		var angle: float = rad_to_deg(absf(aim_dir.angle_to(to_point)))
		if angle > aim_cone_degrees:
			continue
		if not _has_line_of_sight(origin, p.anchor_position()):
			continue
		var score: float = dist + angle * 3.0  # cerca y centrado gana
		if score < best_score:
			best_score = score
			best = p
	return best


## Se engancha al objetivo actual. Devuelve true si lo logró.
func try_attach() -> bool:
	if _target == null:
		return false
	var point: GrapplePoint = _target
	clear_target()
	if is_attached():
		_release_current()
	current_point = point
	rope_length = clampf(global_position.y - point.anchor_position().y, min_rope_length, _max_rope())
	if rope_line:
		rope_line.visible = true
	point.notify_hooked(owner as Node2D)
	attached.emit(point)
	rope_length_changed.emit(rope_length)
	return true


func detach() -> void:
	if not is_attached():
		return
	var point: GrapplePoint = _release_current()
	detached.emit(point)


## input_y: -1 sube, +1 baja (como Input.get_axis("move_up", "move_down")).
func climb(input_y: float, delta: float) -> void:
	if not is_attached():
		return
	if not is_instance_valid(current_point) or not current_point.enabled:
		detach()  # El agarre se rompió o se apagó (p. ej. un jefe).
		return
	if is_zero_approx(input_y):
		return
	var speed: float = climb_speed if input_y < 0.0 else descend_speed
	_set_rope_length(rope_length + input_y * speed * delta)


## Posición global donde debería quedar el gancho (este nodo) colgando.
func hang_target_position() -> Vector2:
	var anchor: Vector2 = current_point.anchor_position()
	return anchor + Vector2(current_point.hang_offset_x, rope_length)


## Tras moverse, ajusta la cuerda a la posición real (p. ej. si tocó el suelo).
func sync_rope_to_body() -> void:
	if is_attached():
		_set_rope_length(global_position.y - current_point.anchor_position().y)


func _set_rope_length(value: float) -> void:
	var clamped: float = clampf(value, min_rope_length, _max_rope())
	if not is_equal_approx(clamped, rope_length):
		rope_length = clamped
		rope_length_changed.emit(rope_length)


func _max_rope() -> float:
	if is_instance_valid(current_point) and current_point.max_rope_override > 0.0:
		return current_point.max_rope_override
	return max_rope_length


func _release_current() -> GrapplePoint:
	var point: GrapplePoint = current_point
	current_point = null
	if rope_line:
		rope_line.visible = false
	if is_instance_valid(point):
		point.notify_released(owner as Node2D)
	return point


func _has_line_of_sight(from: Vector2, to: Vector2) -> bool:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, to, line_of_sight_mask)
	var body: CollisionObject2D = owner as CollisionObject2D
	if body:
		query.exclude = [body.get_rid()]
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	# El agarre está pegado al muro: si el rayo choca justo al lado, cuenta como visible.
	return hit.is_empty() or (hit.position as Vector2).distance_to(to) < 12.0
