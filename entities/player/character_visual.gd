class_name CharacterVisual
extends Node2D
## Dibujo provisional de Lizy / Net y sus efectos de ataque.
## Solo escucha señales del jugador. Cuando haya arte, cambia esto por un
## AnimatedSprite2D/AnimationPlayer conectado a las mismas señales:
##   player.state_changed, player.facing_changed, player.hurt,
##   player.melee.attack_started / attack_hit, player.hook.attached / detached.

@export var player: Player
## Polígono del cuerpo (se colorea según el personaje).
@export var body: Polygon2D
## Opcional: sprite real (p. ej. res://entities/player/net.png). Oculta los polígonos.
@export var sprite_texture: Texture2D
@export var body_color_lizy: Color = Color(0.95, 0.95, 1.0)
@export var body_color_net: Color = Color(0.45, 0.75, 1.0)
## Corte de la daga de Lizy.
@export var slash_color: Color = Color(0.85, 0.95, 1.0)
## Descarga eléctrica de Net.
@export var shock_color: Color = Color(1.0, 0.92, 0.25)
@export var hurt_flash_time: float = 0.3

var _attack_time: float = -1.0
var _attack_length: float = 0.15
var _hurt_left: float = 0.0


func _ready() -> void:
	if player == null:
		player = owner as Player
	assert(player != null, "CharacterVisual: asigna 'player' en el Inspector.")
	if body:
		body.color = body_color_lizy if player.character == Player.Character.LIZY else body_color_net
	if sprite_texture:
		for child: Node in get_children():
			var poly: Polygon2D = child as Polygon2D
			if poly:
				poly.visible = false
	if player.melee:
		_attack_length = maxf(player.melee.active_time + 0.05, 0.1)
		player.melee.attack_started.connect(_on_attack_started)
	player.hurt.connect(_on_hurt)


func _process(delta: float) -> void:
	var redraw: bool = false
	if _attack_time >= 0.0:
		_attack_time += delta
		if _attack_time > _attack_length:
			_attack_time = -1.0
		redraw = true
	if _hurt_left > 0.0:
		_hurt_left -= delta
		# Parpadeo de daño.
		modulate = Color(1, 0.4, 0.4) if int(_hurt_left * 20.0) % 2 == 0 else Color.WHITE
		if _hurt_left <= 0.0:
			modulate = Color.WHITE
	if redraw:
		queue_redraw()


func _on_attack_started(_direction: int) -> void:
	_attack_time = 0.0
	queue_redraw()


func _on_hurt(_amount: int, _from: Vector2) -> void:
	_hurt_left = hurt_flash_time


func _draw() -> void:
	if sprite_texture:
		draw_texture(sprite_texture, -sprite_texture.get_size() * 0.5)
	elif player and player.character == Player.Character.NET:
		# Antenas de Net (placeholder).
		draw_line(Vector2(-4, -18), Vector2(-7, -26), shock_color, 1.5)
		draw_line(Vector2(4, -18), Vector2(7, -26), shock_color, 1.5)
	if _attack_time < 0.0 or player == null:
		return
	var t: float = clampf(_attack_time / _attack_length, 0.0, 1.0)
	# Se dibuja hacia +x: el nodo ya está volteado según hacia dónde mira.
	if player.character == Player.Character.LIZY:
		_draw_dagger_slash(t)
	else:
		_draw_shock(t)


## Corte rápido en arco (daga de Lizy).
func _draw_dagger_slash(t: float) -> void:
	var start: float = lerpf(-1.4, -0.2, t)
	var end: float = lerpf(-0.6, 1.3, t)
	var col: Color = slash_color
	col.a = 1.0 - t * 0.7
	draw_arc(Vector2(6, -2), 26.0, start, end, 12, col, 4.0)
	draw_arc(Vector2(6, -2), 20.0, start, end, 12, Color(col, col.a * 0.5), 2.0)


## Descarga eléctrica en las manos (Net): zigzag con chispas.
func _draw_shock(t: float) -> void:
	var col: Color = shock_color
	col.a = 1.0 - t * 0.6
	var seed_offset: float = floorf(_attack_time * 40.0)
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 7:
		var x: float = 10.0 + i * 5.0
		var y: float = -2.0 + sin(seed_offset + i * 2.3) * 7.0
		points.append(Vector2(x, y))
	draw_polyline(points, col, 2.0)
	draw_circle(Vector2(12, -2), 5.0 + t * 3.0, Color(col, col.a * 0.35))
	draw_circle(points[points.size() - 1], 3.0, col)
