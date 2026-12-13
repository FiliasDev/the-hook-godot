class_name CornerArrow
extends Node2D
## Flecha que aparece junto al jugador (Lizy o Net) cuando está en el suelo y el mouse apunta a
## un gancho de esquina. Solo escucha la señal corner_prompt_changed del jugador.
## Clic (acción "hook") la activa: subir o rapel.

@export var lizy: Player
## Distancia desde el centro de Lizy hasta la flecha.
@export var distance: float = 34.0
@export var arrow_length: float = 18.0
@export var climb_color: Color = Color(0.35, 1.0, 0.5)
@export var rappel_color: Color = Color(0.4, 0.85, 1.0)
@export var show_hint_text: bool = true

var _anchor: CornerAnchor = null
var _action: Player.CornerAction = Player.CornerAction.NONE
var _time: float = 0.0


func _ready() -> void:
	if lizy == null:
		lizy = owner as Player
	assert(lizy != null, "CornerArrow: asigna 'lizy' en el Inspector.")
	lizy.corner_prompt_changed.connect(_on_corner_prompt_changed)
	visible = false


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _on_corner_prompt_changed(anchor: CornerAnchor, action: Player.CornerAction) -> void:
	_anchor = anchor
	_action = action
	visible = anchor != null
	_time = 0.0


func _draw() -> void:
	if not is_instance_valid(_anchor):
		return
	var dir: Vector2 = to_local(_anchor.anchor_position()).normalized()
	var col: Color = climb_color if _action == Player.CornerAction.CLIMB else rappel_color
	var pulse: float = sin(_time * 8.0) * 3.0
	var base: Vector2 = dir * (distance + pulse)
	var tip: Vector2 = base + dir * arrow_length
	var side: Vector2 = dir.orthogonal() * 6.0
	draw_line(base, tip - dir * 6.0, col, 3.0)
	draw_colored_polygon(PackedVector2Array([tip, tip - dir * 9.0 + side, tip - dir * 9.0 - side]), col)
	if show_hint_text:
		var hint: String = "Clic: subir" if _action == Player.CornerAction.CLIMB else "Clic: rapel"
		draw_string(ThemeDB.fallback_font, tip + Vector2(-24.0, -10.0), hint,
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, col)
