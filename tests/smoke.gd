extends SceneTree
## Headless check that the temporary boot scene can be instanced.
## This does not open a visible window and is not a gameplay test.

func _initialize() -> void:
	_run_checks()


func _run_checks() -> void:
	var project_name: String = str(ProjectSettings.get_setting("application/config/name", ""))
	var renderer: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))
	if project_name != "The Last Light":
		_fail("Unexpected project name: %s" % project_name)
		return
	if renderer != "gl_compatibility":
		_fail("Unexpected renderer: %s" % renderer)
		return

	var packed: PackedScene = load("res://tests/smoke_fixture.tscn") as PackedScene
	if packed == null:
		_fail("Could not load res://tests/smoke_fixture.tscn")
		return

	var fixture: Node = packed.instantiate()
	root.add_child(fixture)
	var label: Label = fixture.get_node_or_null("Label") as Label
	if label == null:
		_fail("Smoke fixture has no Label")
		return
	if label.text != "The Last Light":
		_fail("Unexpected label text: %s" % label.text)
		return

	var window: Window = get_root()
	print("SMOKE_OK name=%s renderer=%s title=%s" % [project_name, renderer, window.title])
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	print("SMOKE_FAIL %s" % message)
	quit(1)
