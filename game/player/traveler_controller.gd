class_name TravelerController
extends CharacterBody3D

const WALK_SPEED: float = 2.65
const SPRINT_SPEED: float = 5.0
const ACCELERATION: float = 22.0
const DECELERATION: float = 28.0
const TURN_SPEED: float = 13.0
const MOUSE_SENSITIVITY: float = 0.0027
const PITCH_LIMITS: Vector2 = Vector2(deg_to_rad(-57.0), deg_to_rad(-4.0))

@onready var _visual: Node3D = $Visual
@onready var _pivot: Node3D = $CameraPivot
@onready var _arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var _animations: AnimationPlayer = $Visual/Traveler/AnimationPlayer

var _playing: StringName = &""
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var _spawn: Vector3


func _ready() -> void:
	_spawn = global_position
	_arm.add_excluded_object(get_rid())
	_update_animation(false)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		_pivot.rotation.y = wrapf(_pivot.rotation.y - motion.screen_relative.x * MOUSE_SENSITIVITY, -PI, PI)
		_arm.rotation.x = clampf(_arm.rotation.x - motion.screen_relative.y * MOUSE_SENSITIVITY,
			PITCH_LIMITS.x, PITCH_LIMITS.y)


func _physics_process(delta: float) -> void:
	var axis: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var direction: Vector3 = Vector3(axis.x, 0.0, axis.y).rotated(Vector3.UP, _pivot.rotation.y)
	var wants_sprint: bool = Input.is_action_pressed(&"sprint")
	var target: Vector3 = direction * (SPRINT_SPEED if wants_sprint else WALK_SPEED)
	var horizontal: Vector2 = Vector2(velocity.x, velocity.z)
	var response: float = ACCELERATION if axis != Vector2.ZERO else DECELERATION
	horizontal = horizontal.move_toward(Vector2(target.x, target.z), response * delta)

	velocity.x = horizontal.x
	velocity.z = horizontal.y
	if is_on_floor():
		velocity.y = minf(velocity.y, 0.0)
	else:
		velocity.y -= _gravity * delta
	if axis != Vector2.ZERO:
		var heading: float = atan2(-direction.x, -direction.z)
		_visual.rotation.y = lerp_angle(_visual.rotation.y, heading, 1.0 - exp(-TURN_SPEED * delta))

	move_and_slide()
	if global_position.y < -18.0:
		global_position = _spawn
		reset_physics_interpolation()
		velocity = Vector3.ZERO
	_update_animation(wants_sprint)


func _update_animation(wants_sprint: bool) -> void:
	var planar_speed: float = Vector2(get_real_velocity().x, get_real_velocity().z).length()
	var clip: StringName = &"idle"
	if planar_speed > 0.17:
		clip = &"sprint" if wants_sprint and planar_speed > WALK_SPEED * 1.1 else &"walk"
	if clip != _playing:
		_animations.play(clip, 0.16)
		_playing = clip
	if clip == &"idle":
		_animations.speed_scale = 1.0
	else:
		var nominal_speed: float = SPRINT_SPEED if clip == &"sprint" else WALK_SPEED
		_animations.speed_scale = clampf(planar_speed / nominal_speed, 0.62, 1.18)
