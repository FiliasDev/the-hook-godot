class_name SharedCamera
extends Camera2D
## Cámara compartida (1J o coop 2J): sigue con lerp el punto medio de los jugadores activos.
## Correa suave (soft leash): si se separan mucho se aleja un poco (zoom) y se inclina
## hacia el líder. Si alguien queda fuera de pantalla demasiado tiempo, lo trae junto
## al líder (así nadie se queda trabado con el gancho fuera de cámara).

signal player_rescued(body: Node2D)

## Jugadores a seguir (los ocultos/inactivos se ignoran).
@export var targets: Array[Node2D] = []
## Índice en targets del líder (normalmente Lizy = 0).
@export var leader_index: int = 0
## Más alto = sigue más rápido.
@export var follow_speed: float = 6.0
## Apaga las Camera2D propias de los jugadores al empezar.
@export var disable_player_cameras: bool = true

@export_group("Zoom")
## Zoom con los jugadores juntos (1 = normal).
@export var near_zoom: float = 1.0
## Zoom máximo alejado (más bajo = se ve más mapa).
@export var far_zoom: float = 0.8
@export var zoom_out_start: float = 200.0
@export var zoom_out_end: float = 460.0
@export var zoom_speed: float = 3.0

@export_group("Correa suave")
## Separación a la que la cámara empieza a inclinarse hacia el líder.
@export var leash_start: float = 280.0
## Separación a la que ya solo sigue al líder.
@export var leash_end: float = 620.0
## Px fuera del borde de pantalla para contar como "fuera".
@export var offscreen_margin: float = 24.0
## Segundos fuera de pantalla antes de traerlo junto al líder (0 = nunca).
@export var rescue_after: float = 1.2
## Dónde aparece el rescatado, respecto al líder (x hacia atrás de donde mira).
@export var rescue_offset: Vector2 = Vector2(28.0, -6.0)

var _offscreen: Dictionary[Node2D, float] = {}


func _ready() -> void:
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	position_smoothing_enabled = false
	if disable_player_cameras:
		for t: Node2D in targets:
			var cam: Camera2D = t.get_node_or_null(^"Camera2D") as Camera2D
			if cam and cam != self:
				cam.enabled = false
	enabled = true
	make_current()
	var active: Array[Node2D] = active_targets()
	if not active.is_empty():
		global_position = focus_point(_positions(active), _leader(active).global_position, leash_start, leash_end)
		reset_smoothing()


## Punto que sigue la cámara: medio entre todos, inclinado al líder si se separan.
static func focus_point(positions: Array[Vector2], leader_pos: Vector2, start: float, end: float) -> Vector2:
	if positions.is_empty():
		return leader_pos
	var mid: Vector2 = Vector2.ZERO
	var spread: float = 0.0
	for p: Vector2 in positions:
		mid += p
		spread = maxf(spread, p.distance_to(leader_pos))
	mid /= float(positions.size())
	var w: float = smoothstep(start, end, spread) if end > start else 0.0
	return mid.lerp(leader_pos, w)


## Zoom según la separación (near cuando están juntos, far cuando se alejan).
static func zoom_for(spread: float, near: float, far: float, start: float, end: float) -> float:
	return lerpf(near, far, smoothstep(start, end, spread)) if end > start else near


func active_targets() -> Array[Node2D]:
	var out: Array[Node2D] = []
	for t: Node2D in targets:
		if is_instance_valid(t) and t.is_visible_in_tree():
			out.append(t)
	return out


## Rectángulo del mundo que se ve ahora.
func visible_rect() -> Rect2:
	var size: Vector2 = get_viewport_rect().size / zoom
	return Rect2(get_screen_center_position() - size * 0.5, size)


func _physics_process(delta: float) -> void:
	var active: Array[Node2D] = active_targets()
	if active.is_empty():
		return
	var leader: Node2D = _leader(active)
	var positions: Array[Vector2] = _positions(active)
	var spread: float = 0.0
	for p: Vector2 in positions:
		spread = maxf(spread, p.distance_to(leader.global_position))
	var focus: Vector2 = focus_point(positions, leader.global_position, leash_start, leash_end)
	var k: float = 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(focus, k)
	var z: float = zoom_for(spread, near_zoom, far_zoom, zoom_out_start, zoom_out_end)
	zoom = zoom.lerp(Vector2(z, z), 1.0 - exp(-zoom_speed * delta))
	_check_offscreen(active, leader, delta)


func _check_offscreen(active: Array[Node2D], leader: Node2D, delta: float) -> void:
	if rescue_after <= 0.0:
		return
	var rect: Rect2 = visible_rect().grow(offscreen_margin)
	for t: Node2D in active:
		if t == leader or rect.has_point(t.global_position):
			_offscreen[t] = 0.0
			continue
		_offscreen[t] = _offscreen.get(t, 0.0) + delta
		if _offscreen[t] >= rescue_after:
			_offscreen[t] = 0.0
			_rescue(t, leader)


func _rescue(body: Node2D, leader: Node2D) -> void:
	var back: float = -float(leader.get(&"facing")) if leader.get(&"facing") != null else -1.0
	var at: Vector2 = leader.global_position + Vector2(rescue_offset.x * back, rescue_offset.y)
	var physics_body: PhysicsBody2D = body as PhysicsBody2D
	if physics_body and physics_body.test_move(Transform2D(0.0, at), Vector2(0.0, -1.0)):
		at = leader.global_position  # Detrás no cabe: justo donde está el líder.
	if body.has_method(&"relocate"):
		body.call(&"relocate", at)
	else:
		body.global_position = at
	player_rescued.emit(body)


func _leader(active: Array[Node2D]) -> Node2D:
	if leader_index >= 0 and leader_index < targets.size() and active.has(targets[leader_index]):
		return targets[leader_index]
	return active[0]


func _positions(active: Array[Node2D]) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for t: Node2D in active:
		out.append(t.global_position)
	return out
