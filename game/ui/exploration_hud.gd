class_name ExplorationHud
extends CanvasLayer

@onready var _location: Label = $Location/Stack/LocationName
@onready var _pause_menu: Control = $PauseMenu
@onready var _resume: Button = $PauseMenu/Center/Panel/Margin/Options/Resume
@onready var _quit: Button = $PauseMenu/Center/Panel/Margin/Options/Quit


func _ready() -> void:
	_resume.pressed.connect(_set_paused.bind(false))
	_quit.pressed.connect(get_tree().quit.bind(0))
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_set_paused(not get_tree().paused)


func show_location(location: String) -> void:
	if _location.text != location:
		_location.text = location


func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	_pause_menu.visible = paused
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
	if paused:
		_resume.grab_focus()
