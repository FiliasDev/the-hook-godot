extends UnitTest
## Vida y daño por caída.

var fall: FallDamageStats = load("res://resources/player/lizy_fall_damage.tres")


func test_short_or_slow_falls_do_not_hurt() -> void:
	expect(fall.damage_for(2000.0, 50.0) == 0, "caída corta no duele aunque sea rápida")
	expect(fall.damage_for(fall.safe_impact_speed, 500.0) == 0, "a velocidad segura no duele")


func test_faster_impacts_hurt_more() -> void:
	var low: int = fall.damage_for(1100.0, 400.0)
	var high: int = fall.damage_for(1650.0, 900.0)
	expect(low > 0 and high > low, "más velocidad = más daño (%d -> %d)" % [low, high])


func test_health_damage_and_death() -> void:
	var health: HealthComponent = HealthComponent.new()
	health.max_health = 5
	health.invulnerable_time = 0.0
	health._ready()
	var deaths: Array[int] = [0]
	health.died.connect(func() -> void: deaths[0] += 1)
	expect(health.damage(3) == 3 and health.current_health == 2, "resta vida")
	expect(health.damage(10) == 2 and health.is_dead(), "no baja de 0 y muere")
	expect(deaths[0] == 1, "emite died una sola vez")
	health.reset()
	expect(health.current_health == 5, "reset deja la vida llena")
	health.free()


func test_invulnerability_blocks_second_hit() -> void:
	var health: HealthComponent = HealthComponent.new()
	health._ready()
	health.damage(1)
	expect(health.damage(1) == 0, "invulnerable justo después de un golpe")
	health.free()
