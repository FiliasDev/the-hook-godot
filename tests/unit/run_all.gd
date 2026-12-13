extends SceneTree
## Corre todas las pruebas sin abrir el editor:
##   godot --headless -s res://tests/unit/run_all.gd

const TESTS: Array[String] = [
	"res://tests/unit/test_horizontal_motor.gd",
	"res://tests/unit/test_fall_motor.gd",
	"res://tests/unit/test_health_and_fall_damage.gd",
	"res://tests/unit/test_combat_and_coop.gd",
]


func _init() -> void:
	var total_fails: int = 0
	for path: String in TESTS:
		print(path.get_file())
		var test: UnitTest = (load(path) as GDScript).new()
		total_fails += test.run()
	print("OK" if total_fails == 0 else "FALLARON %d pruebas" % total_fails)
	quit(total_fails)
