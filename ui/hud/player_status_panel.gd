class_name PlayerStatusPanel
extends Control
## Recuadro del HUD de un jugador: nombre, vida y estado actual.
## Solo escucha señales del jugador; se puede quitar sin romper nada.

@export var player: Player
@export var lizy_color: Color = Color(0.95, 0.95, 1.0)
@export var net_color: Color = Color(0.45, 0.75, 1.0)

var _state: StringName = &""
var _hp: int = 0
var _hp_max: int = 1
var _hurt_flash: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(150.0, 36.0)
	if player == null:
		push_warning("PlayerStatusPanel: asigna 'player'.")
		return
	_state = player.current_state() if player.is_node_ready() else &""
	player.state_changed.connect(func(_prev: StringName, cur: StringName) -> void:
		_state = cur
		queue_redraw())
	player.active_changed.connect(func(_a: bool) -> void: queue_redraw())
	player.hurt.connect(func(_amount: int, _from: Vector2) -> void: _hurt_flash = 0.3)
	if player.health:
		_on_health_changed(player.health.current_health, player.health.max_health)
		player.health.health_changed.connect(_on_health_changed)


func _process(delta: float) -> void:
	if _hurt_flash > 0.0:
		_hurt_flash -= delta
		queue_redraw()


func _on_health_changed(current: int, maximum: int) -> void:
	_hp = current
	_hp_max = maxi(1, maximum)
	queue_redraw()


func _draw() -> void:
	if player == null:
		return
	var font: Font = ThemeDB.fallback_font
	var col: Color = lizy_color if player.character == Player.Character.LIZY else net_color
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(Vector2.ZERO, Vector2(3, size.y)), col)
	var title: String = "J%d %s" % [player.player_index, player.display_name()]
	draw_string(font, Vector2(8, 12), title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10, col)
	if not player.active:
		draw_string(font, Vector2(8, 28), "F2 o + para entrar", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9,
				Color(1, 1, 1, 0.6))
		return
	var bar: Rect2 = Rect2(Vector2(60, 5), Vector2(size.x - 68, 7))
	draw_rect(bar, Color(0.15, 0.15, 0.15))
	var hp_col: Color = Color(1, 0.4, 0.4) if _hurt_flash > 0.0 else Color(0.35, 0.9, 0.45)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * float(_hp) / float(_hp_max), bar.size.y)), hp_col)
	draw_string(font, Vector2(60, 24), "%d / %d" % [_hp, _hp_max], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 8)
	draw_string(font, Vector2(8, 32), "Estado: %s" % String(_state), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9,
			Color(1, 1, 0.7))
