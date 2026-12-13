class_name HookController
extends Node2D
## El gancho de Lizy/Net. Une el apuntado (HookAim), la cuerda de esquina
## (HookRopeClimb), el impulso a paredes (HookZip) y a enemigos (HookEnemyPull). Va como hijo del jugador,
## en el punto desde donde sale la cuerda. Avisa todo con señales.

signal hook_fired(target: HookTarget)
signal attached(kind: HookTarget.Kind)
signal zip_finished(target: HookTarget)
signal detached
## null = no hay nada a tiro.
signal target_changed(target: HookTarget)
signal rope_length_changed(length: float)

@export var aim: HookAim
@export var rope: HookRopeClimb
@export var zip: HookZip
## Impulso hacia enemigos + duración de la parálisis.
@export var enemy_pull: HookEnemyPull
## Opcional, para dibujar la cuerda.
@export var rope_line: Line2D

## A qué está enganchado ahora (null = a nada).
var active_target: HookTarget = null


func _ready() -> void:
	assert(aim != null and rope != null and zip != null and enemy_pull != null,
			"HookController: asigna aim, rope, zip y enemy_pull.")
	rope.rope_length_changed.connect(rope_length_changed.emit)
	if rope_line:
		rope_line.visible = false


func _process(_delta: float) -> void:
	if rope_line and active_target:
		rope_line.points = PackedVector2Array([Vector2.ZERO, to_local(active_target.current_position())])


func is_attached() -> bool:
	return active_target != null


## Actualiza la mira. aim_dir en coordenadas globales.
## cursor: posición del mouse en el mundo (Vector2.INF = sin mouse).
func update_aim(aim_dir: Vector2, cursor: Vector2 = Vector2.INF) -> void:
	var exclude: CornerAnchor = rope.anchor if rope.is_attached() else null
	var target: HookTarget = aim.find_target(global_position, aim_dir, exclude, _body_rid(), cursor)
	var changed: bool = not _same_target(target, aim.preview)
	aim.set_preview(target)
	if changed:
		target_changed.emit(target)


func clear_aim() -> void:
	if aim.preview != null:
		aim.set_preview(null)
		target_changed.emit(null)


## Lanza el gancho al objetivo de la mira. Devuelve el objetivo o null.
func fire() -> HookTarget:
	var target: HookTarget = aim.preview
	if target == null:
		return null
	clear_aim()
	_release(false)
	active_target = target
	if target.kind == HookTarget.Kind.CORNER:
		rope.attach(target.anchor, global_position)
		target.anchor.notify_hooked(owner as Node2D)
	if rope_line:
		rope_line.visible = true
	hook_fired.emit(target)
	attached.emit(target.kind)
	return target


func finish_zip() -> void:
	if active_target:
		zip_finished.emit(active_target)


func detach() -> void:
	_release(true)


func _release(emit: bool) -> void:
	if active_target == null:
		return
	var point: CornerAnchor = rope.release()
	if is_instance_valid(point):
		point.notify_released(owner as Node2D)
	active_target = null
	if rope_line:
		rope_line.visible = false
	if emit:
		detached.emit()


func _body_rid() -> RID:
	var body: CollisionObject2D = owner as CollisionObject2D
	return body.get_rid() if body else RID()


func _same_target(a: HookTarget, b: HookTarget) -> bool:
	if a == null or b == null:
		return a == b
	if a.kind != b.kind:
		return false
	if a.kind == HookTarget.Kind.CORNER:
		return a.anchor == b.anchor
	if a.kind == HookTarget.Kind.ENEMY:
		return a.enemy == b.enemy
	return a.position.distance_to(b.position) < 6.0
