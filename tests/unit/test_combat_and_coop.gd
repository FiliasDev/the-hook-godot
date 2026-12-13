extends UnitTest
## Parálisis, mandos por jugador, cámara compartida y arco de la voltereta.

const ReturnFlip: GDScript = preload("res://entities/player/states/return_flip_state.gd")


func test_stun_lasts_full_duration() -> void:
	var body: StunnableBody = StunnableBody.new()
	var events: Array[String] = []
	body.stun_ended.connect(func(broken: bool) -> void: events.append("roto" if broken else "fin"))
	expect(body.apply_stun(2.0), "se puede paralizar")
	expect(not body.apply_stun(2.0), "no se renueva si ya está paralizado")
	for i: int in 119:
		body.process_stun(DT)
	expect(body.is_stunned(), "sigue paralizado justo antes de 2 s")
	body.process_stun(DT * 2.0)
	expect(not body.is_stunned() and events == ["fin"], "termina sola a los 2 s")
	body.free()


func test_armored_breaks_stun_early() -> void:
	var body: StunnableBody = StunnableBody.new()
	body.can_break_stun = true
	body.break_stun_after = 0.5
	body.break_warning_time = 0.2
	var warned: Array[bool] = [false]
	var broken: Array[bool] = [false]
	body.stun_break_warning.connect(func() -> void: warned[0] = true)
	body.stun_ended.connect(func(was_broken: bool) -> void: broken[0] = was_broken)
	body.apply_stun(2.0)
	for i: int in 20:
		body.process_stun(DT)
	expect(warned[0] and body.is_stunned(), "avisa antes de romperla")
	for i: int in 12:
		body.process_stun(DT)
	expect(broken[0] and not body.is_stunned(), "la rompe a los 0.5 s")
	body.free()


func test_stun_multiplier() -> void:
	var body: StunnableBody = StunnableBody.new()
	body.stun_multiplier = 0.5
	body.apply_stun(2.0)
	expect(is_equal_approx(body.stun_total, 1.0), "multiplicador 0.5 = 1 s")
	body.stun_multiplier = 0.0
	body.end_stun()
	expect(not body.apply_stun(2.0), "multiplicador 0 = inmune")
	body.free()


func test_joypad_auto_assignment() -> void:
	var none: Array[int] = []
	var one: Array[int] = [0]
	var two: Array[int] = [0, 1]
	var J: = InputDevices.Joypad
	expect(InputDevices.resolve(J.AUTO, 1, 1, one) == InputDevices.ANY_DEVICE, "1J: Lizy usa cualquier mando")
	expect(InputDevices.resolve(J.AUTO, 1, 2, one) == InputDevices.NO_DEVICE
			and InputDevices.resolve(J.AUTO, 2, 2, one) == 0, "2J con un mando: Lizy teclado, Net mando")
	expect(InputDevices.resolve(J.AUTO, 1, 2, two) == 0 and InputDevices.resolve(J.AUTO, 2, 2, two) == 1,
			"2J con dos mandos: uno cada uno")
	expect(InputDevices.resolve(J.AUTO, 2, 2, none) == InputDevices.NO_DEVICE, "sin mandos: teclado")
	expect(InputDevices.resolve(J.MANDO_2, 1, 2, none) == 1, "MANDO_2 = device 1")
	expect(InputDevices.action(2, &"jump") == &"p2_jump", "nombres p2_*")


func test_shared_camera_focus() -> void:
	var leader: Vector2 = Vector2.ZERO
	var near: Array[Vector2] = [leader, Vector2(100, 0)]
	var far: Array[Vector2] = [leader, Vector2(1000, 0)]
	expect(SharedCamera.focus_point(near, leader, 280.0, 620.0).is_equal_approx(Vector2(50, 0)),
			"juntos: punto medio")
	expect(SharedCamera.focus_point(far, leader, 280.0, 620.0).is_equal_approx(leader),
			"muy separados: sigue al líder")
	expect(is_equal_approx(SharedCamera.zoom_for(0.0, 1.0, 0.8, 200.0, 460.0), 1.0)
			and is_equal_approx(SharedCamera.zoom_for(999.0, 1.0, 0.8, 200.0, 460.0), 0.8), "zoom según separación")


func test_return_flip_arc() -> void:
	var from: Vector2 = Vector2(100, 0)
	var to: Vector2 = Vector2(0, 0)
	expect(ReturnFlip.path_point(from, to, 0.0, 36.0).is_equal_approx(from), "empieza donde se suelta")
	expect(ReturnFlip.path_point(from, to, 1.0, 36.0).is_equal_approx(to), "termina en el origen")
	expect(ReturnFlip.path_point(from, to, 0.5, 36.0).y < -30.0, "hace un arco hacia arriba")
