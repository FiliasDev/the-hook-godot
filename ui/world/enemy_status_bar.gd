class_name EnemyStatusBar
extends Node2D
## Barra sobre un enemigo: vida (rojo/verde) y parálisis (amarillo que se vacía).
## Muestra "!" cuando está por romper la parálisis. Solo lee al enemigo.

@export var enemy: StunnableBody
@export var width: float = 30.0
## Posición sobre el centro del enemigo.
@export var offset: Vector2 = Vector2(0.0, -26.0)
@export var show_name: bool = true

var _name: String = ""


func _ready() -> void:
	if enemy == null:
		enemy = get_parent() as StunnableBody
	assert(enemy != null, "EnemyStatusBar: asigna 'enemy' en el Inspector.")
	var e: Enemy = enemy as Enemy
	_name = e.display_name if e else ""
	z_index = 10


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not enemy.is_alive() or enemy.health == null:
		return
	var h: HealthComponent = enemy.health
	var top_left: Vector2 = offset - Vector2(width * 0.5, 0.0)
	var ratio: float = float(h.current_health) / float(h.max_health)
	draw_rect(Rect2(top_left, Vector2(width, 4.0)), Color(0.1, 0.1, 0.1, 0.8))
	draw_rect(Rect2(top_left, Vector2(width * ratio, 4.0)), Color(1.0 - ratio, 0.4 + ratio * 0.5, 0.25))
	if enemy.is_stunned():
		draw_rect(Rect2(top_left + Vector2(0, 5), Vector2(width * enemy.stun_ratio(), 2.0)), Color(1, 0.9, 0.3))
		draw_string(ThemeDB.fallback_font, top_left + Vector2(0, -2), "PARALIZADO",
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, 7, Color(1, 0.9, 0.3))
	elif show_name and _name != "":
		draw_string(ThemeDB.fallback_font, top_left + Vector2(0, -2), _name,
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, 7, Color(1, 1, 1, 0.7))
	if enemy.break_warning:
		draw_string(ThemeDB.fallback_font, offset + Vector2(width * 0.5 + 3, 6), "!",
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, Color(1, 0.3, 0.2))
