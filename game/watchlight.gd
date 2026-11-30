extends Node3D

const SPAWN: Vector2 = Vector2(2.05, 38.9)

@onready var _player: TravelerController = $Player
@onready var _hud: ExplorationHud = $HUD
@onready var _air: AudioStreamPlayer = $WoodlandAir


func _enter_tree() -> void:
	var player: TravelerController = $Player
	player.position = WatchlightTerrain.ground_position(SPAWN) + Vector3.UP * 0.06


func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		_air.play()


func _process(_delta: float) -> void:
	var point: Vector3 = _player.position
	if point.z > 24.0:
		_hud.show_location("South Ridge")
	elif point.x > 14.0 and point.z > -20.0 and point.z < 15.5:
		_hud.show_location("Stillwater Pond")
	elif absf(point.x) < 13.4 and point.z > -14.3 and point.z < 12.8:
		_hud.show_location("Watchlight Hamlet")
	else:
		_hud.show_location("Woodland Trail")
