class_name UnitTest
extends RefCounted
## Base mínima para pruebas. Hereda, escribe métodos test_* y usa expect().

const DT: float = 1.0 / 60.0

var fails: int = 0


func run() -> int:
	for method: Dictionary in get_method_list():
		var method_name: String = method.name
		if method_name.begins_with("test_"):
			call(method_name)
	return fails


func expect(ok: bool, label: String) -> void:
	print(("  ✓ " if ok else "  ✗ ") + label)
	if not ok:
		fails += 1
