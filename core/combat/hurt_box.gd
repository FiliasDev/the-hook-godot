class_name HurtBox
extends Area2D
## Zona donde un cuerpo recibe golpes. Pasa el daño a su HealthComponent y avisa.
## Va en jugadores y enemigos; la capa decide quién puede golpearla
## (capa 5 = hurtbox_jugador, capa 6 = hurtbox_enemigo).

## applied = daño que restó de verdad (0 si era invulnerable).
signal hit_received(hitbox: HitBox, applied: int)

@export var health: HealthComponent
## false = ignora todos los golpes (jugador fuera de partida, enemigo muerto...).
@export var enabled: bool = true


## La llama HitBox. Devuelve true si el golpe contó.
func receive_hit(hitbox: HitBox) -> bool:
	if not enabled:
		return false
	var applied: int = health.damage(hitbox.damage, hitbox.source_name) if health else hitbox.damage
	# El daño por contacto se repite cada frame: si no restó vida (invulnerable), no cuenta.
	if applied == 0 and hitbox.continuous:
		return false
	hit_received.emit(hitbox, applied)
	return true
