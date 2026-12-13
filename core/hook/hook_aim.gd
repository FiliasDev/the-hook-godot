class_name HookAim
extends Node2D
## Busca a qué engancharse: primero enemigos, luego ganchos de esquina cerca de la
## mira (ayuda) y si no, la pared que toque el rayo. Las paredes de metal no enganchan.
## Dibuja la mira (top_level: coordenadas globales).

@export var hook_range: float = 340.0
## Ayuda para ganchos de esquina con teclado/mando: grados a cada lado de la mira.
@export_range(0.0, 90.0, 1.0) var corner_assist_degrees: float = 35.0
## Con mouse: el gancho de esquina se elige si el cursor está a esta distancia (px).
@export var cursor_corner_radius: float = 32.0
## Con mouse: el enemigo se elige si el cursor está a esta distancia (px).
@export var cursor_enemy_radius: float = 40.0
## Ayuda para enemigos con teclado/mando: grados a cada lado de la mira.
@export_range(0.0, 90.0, 1.0) var enemy_assist_degrees: float = 30.0
## Paredes más cerca que esto no cuentan (evita engancharse "pegada").
@export var min_surface_distance: float = 28.0
## Capas que el rayo puede tocar (por defecto "mundo").
@export_flags_2d_physics var surface_mask: int = 1
@export var show_reticle: bool = true

var preview: HookTarget = null
var _metal_hit: bool = false
var _metal_hit_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	top_level = true
	global_position = Vector2.ZERO


## exclude_anchor: el agarre del que ya cuelga. exclude_rid: el cuerpo de Lizy.
## cursor: posición del mouse en el mundo, o Vector2.INF si se apunta con teclado/mando.
func find_target(origin: Vector2, aim_dir: Vector2, exclude_anchor: CornerAnchor,
		exclude_rid: RID, cursor: Vector2 = Vector2.INF) -> HookTarget:
	_metal_hit = false
	if aim_dir == Vector2.ZERO:
		return null
	var enemy: StunnableBody = _find_enemy(origin, aim_dir, exclude_rid, cursor)
	if enemy:
		return HookTarget.enemy_target(enemy)
	var point: CornerAnchor = _find_corner(origin, aim_dir, exclude_anchor, exclude_rid, cursor)
	if point:
		return HookTarget.corner(point)
	return _find_surface(origin, aim_dir, exclude_rid)


func set_preview(target: HookTarget) -> void:
	if preview and preview.anchor and (target == null or target.anchor != preview.anchor):
		preview.anchor.set_highlighted(false)
	preview = target
	if preview and preview.anchor:
		preview.anchor.set_highlighted(true)
	queue_redraw()


func _find_corner(origin: Vector2, aim_dir: Vector2, exclude: CornerAnchor, exclude_rid: RID,
		cursor: Vector2) -> CornerAnchor:
	var use_cursor: bool = cursor.is_finite()
	var best: CornerAnchor = null
	var best_score: float = INF
	for node: Node in get_tree().get_nodes_in_group(CornerAnchor.GROUP):
		var p: CornerAnchor = node as CornerAnchor
		if p == null or not p.enabled or p == exclude:
			continue
		var to_point: Vector2 = p.anchor_position() - origin
		var dist: float = to_point.length()
		if dist < 1.0 or dist > hook_range:
			continue
		var angle: float = rad_to_deg(absf(aim_dir.angle_to(to_point)))
		var cursor_dist: float = cursor.distance_to(p.anchor_position()) if use_cursor else 0.0
		if use_cursor and cursor_dist > cursor_corner_radius:
			continue
		if not use_cursor and angle > corner_assist_degrees:
			continue
		var hit: Dictionary = _ray(origin, p.anchor_position(), exclude_rid)
		# El agarre está pegado al muro: chocar justo a su lado cuenta como visible.
		if not hit.is_empty() and (hit.position as Vector2).distance_to(p.anchor_position()) > 12.0:
			continue
		var score: float = cursor_dist if use_cursor else dist + angle * 4.0
		if score < best_score:
			best_score = score
			best = p
	return best


func _find_enemy(origin: Vector2, aim_dir: Vector2, exclude_rid: RID, cursor: Vector2) -> StunnableBody:
	var use_cursor: bool = cursor.is_finite()
	var best: StunnableBody = null
	var best_score: float = INF
	for node: Node in get_tree().get_nodes_in_group(StunnableBody.HOOK_GROUP):
		var body: StunnableBody = node as StunnableBody
		if body == null or not body.can_be_hooked():
			continue
		var point: Vector2 = body.hook_point()
		var dist: float = origin.distance_to(point)
		if dist < 1.0 or dist > hook_range:
			continue
		var score: float
		if use_cursor:
			score = cursor.distance_to(point)
			if score > cursor_enemy_radius:
				continue
		else:
			var angle: float = rad_to_deg(absf(aim_dir.angle_to(point - origin)))
			if angle > enemy_assist_degrees:
				continue
			score = dist + angle * 4.0
		if not _ray(origin, point, exclude_rid).is_empty():
			continue  # Hay una pared en medio.
		if score < best_score:
			best_score = score
			best = body
	return best


func _find_surface(origin: Vector2, aim_dir: Vector2, exclude_rid: RID) -> HookTarget:
	var hit: Dictionary = _ray(origin, origin + aim_dir * hook_range, exclude_rid)
	if hit.is_empty():
		return null
	var hit_position: Vector2 = hit.position
	if origin.distance_to(hit_position) < min_surface_distance:
		return null
	var block: SolidBlock = hit.collider as SolidBlock
	if block and block.is_metal:
		_metal_hit = true
		_metal_hit_position = hit_position
		return null
	return HookTarget.surface(hit_position, hit.normal)


func _ray(from: Vector2, to: Vector2, exclude_rid: RID) -> Dictionary:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, to, surface_mask)
	if exclude_rid.is_valid():
		query.exclude = [exclude_rid]
	return get_world_2d().direct_space_state.intersect_ray(query)


func _draw() -> void:
	if not show_reticle:
		return
	if preview and preview.kind == HookTarget.Kind.ENEMY:
		var e: Color = Color(1.0, 0.55, 0.2)
		var p: Vector2 = preview.current_position()
		draw_arc(p, 14.0, 0.0, TAU, 20, e, 2.0)
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			draw_line(p + corner * 10.0, p + corner * 17.0, e, 2.0)
	elif preview and preview.kind == HookTarget.Kind.SURFACE:
		var c: Color = Color(0.4, 0.9, 1.0)
		draw_arc(preview.position, 6.0, 0.0, TAU, 16, c, 1.5)
		draw_line(preview.position - Vector2(9, 0), preview.position + Vector2(9, 0), c, 1.0)
		draw_line(preview.position - Vector2(0, 9), preview.position + Vector2(0, 9), c, 1.0)
	elif _metal_hit:
		var r: Color = Color(1.0, 0.3, 0.3)
		draw_line(_metal_hit_position + Vector2(-5, -5), _metal_hit_position + Vector2(5, 5), r, 2.0)
		draw_line(_metal_hit_position + Vector2(-5, 5), _metal_hit_position + Vector2(5, -5), r, 2.0)
