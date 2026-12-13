class_name CoopHud
extends CanvasLayer
## HUD simple de pruebas: un recuadro por jugador (vida + estado) y el modo actual.
## Crea los PlayerStatusPanel solo; asigna los jugadores en el Inspector.

@export var players: Array[Player] = []
@export var margin: Vector2 = Vector2(8.0, 8.0)
@export var show_controls: bool = true

var _mode_label: Label


func _ready() -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.position = margin
	row.add_theme_constant_override(&"separation", 8)
	add_child(row)
	for p: Player in players:
		var panel: PlayerStatusPanel = PlayerStatusPanel.new()
		panel.player = p
		row.add_child(panel)
	_mode_label = Label.new()
	_mode_label.add_theme_font_size_override(&"font_size", 9)
	add_child(_mode_label)
	_mode_label.position = Vector2(margin.x, 48.0)
	GameSession.player_count_changed.connect(_on_player_count_changed)
	_on_player_count_changed(GameSession.player_count)


func _on_player_count_changed(count: int) -> void:
	var text: String = "Modo: %s · F2 / +: %s Net" % ["1 jugador" if count < 2 else "Coop 2J",
			"entra" if count < 2 else "sale"]
	if show_controls:
		text += "\nJ1: WASD · Espacio · Shift · J/clic izq gancho · K/clic der ataque"
		text += "\nJ2: flechas · . salto · , gancho · - ataque · M correr  (o mando)"
	_mode_label.text = text
