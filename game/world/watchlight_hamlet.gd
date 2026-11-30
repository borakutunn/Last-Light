extends Node3D
## Hand-placed buildings and props. Meshes are batched per structure, with simple local colliders.

const TIMBER: Color = Color("#544a46")
const TRIM: Color = Color("#67554a")
const STONE: Color = Color("#686964")

var _material: StandardMaterial3D = FacetedMesh.material()
var _glass: StandardMaterial3D = FacetedMesh.material()
var _random: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 6216
	_glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cabin("Watchhouse", Vector2(-7.0, -0.1), 0.33, Vector3(6.8, 3.05, 5.1), Color("#755445"), Color("#605054"), true)
	_cabin("ForestersCottage", Vector2(7.0, -6.5), -0.58, Vector3(5.4, 2.62, 4.15), Color("#644d44"), Color("#464e54"), false)
	_cabin("NorthCabin", Vector2(-6.0, -10.0), 0.88, Vector3(4.65, 2.50, 3.8), Color("#66574c"), Color("#53515b"), false)
	_woodshed()
	_well()
	_trail_marker()
	_fence(Vector2(-10.8, 5.7), Vector2(-7.1, 7.3), 2)
	_fence(Vector2(-7.1, 7.3), Vector2(-3.8, 6.2), 2)
	_fence(Vector2(5.5, -1.9), Vector2(9.0, -1.4), 2)
	_fence(Vector2(-6.0, 29.3), Vector2(-4.4, 34.5), 3)
	_fence(Vector2(-4.4, 34.5), Vector2(-2.4, 37.2), 2)
	_lantern(Vector2(-2.4, 4.8), 2.28, -0.15)
	_lantern(Vector2(3.2, -9.2), 1.92, 0.1)
	_dock()


func _cabin(label: String, point: Vector2, yaw: float, size: Vector3, siding: Color,
		roof: Color, lit: bool) -> void:
	var body: StaticBody3D = _body(label, point, yaw)
	var build: FacetedMesh = FacetedMesh.new()
	var w: float = size.x * 0.5
	var d: float = size.z * 0.5
	var h: float = size.y
	var rise: float = w * 0.66
	var sill: float = 0.35
	build.box(Vector3(0, 0.045, 0), Vector3(size.x + 0.08, 0.65, size.z + 0.08), STONE.darkened(0.20))
	build.box(Vector3(0, (h + sill) * 0.5, 0), Vector3(size.x, h - sill, size.z), siding.darkened(0.25))

	var courses: int = 10
	var course_height: float = (h - sill) / float(courses)
	for index: int in range(courses):
		var y: float = sill + (float(index) + 0.5) * course_height
		var tint: Color = _weather(siding, 0.18)
		for side: float in [-1.0, 1.0]:
			build.box(Vector3(0, y, d * side), Vector3(size.x + 0.01, course_height * 0.94, 0.105), _weather(tint, 0.10))
			build.box(Vector3(w * side, y, 0), Vector3(0.105, course_height * 0.94, size.z), _weather(tint, 0.10))
	for side: float in [-1.0, 1.0]:
		for edge: float in [-1.0, 1.0]:
			build.box(Vector3(w * side, (h + sill) * 0.5, d * edge),
				Vector3(0.21, h - sill + 0.10, 0.21), TRIM.darkened(0.18))
		var end: float = d * side
		var left: Vector3 = Vector3(-w, h - 0.04, end)
		var right: Vector3 = Vector3(w, h - 0.04, end)
		var ridge: Vector3 = Vector3(0, h + rise, end)
		if side > 0.0:
			build.triangle(left, ridge, right, siding.darkened(0.22))
		else:
			build.triangle(right, ridge, left, siding.darkened(0.22))
		for index: int in range(7):
			var elevation: float = float(index) * rise / 7.0
			var span: float = (1.0 - (elevation + 0.14) / rise) * w * 2.0
			build.box(Vector3(0, h + elevation + 0.09, end + side * 0.025),
				Vector3(span, rise / 7.0 * 0.87, 0.1), _weather(siding.darkened(0.12), 0.19))
		build.beam(Vector3(0, h, end + side * 0.08), ridge + Vector3(0, -0.12, side * 0.08), 0.18, 0.14, TRIM)

	_foundation_faces(build, w, d)
	_gable_roof(build, w, d, h, rise, roof)
	var door_x: float = -w * 0.29
	_door(build, door_x, d + 0.08, h * 0.74, lit)
	_window(build, body, Vector3(w * 0.46, h * 0.62, d + 0.09), 0.0, lit)
	_window(build, body, Vector3(w + 0.09, h * 0.59, d * 0.30), PI * 0.5, false)
	if lit:
		_chimney(build, Vector3(-w * 0.54, h + rise * 0.50, -d * 0.57))
	if w > 3.0:
		build.box(Vector3(w * 0.46, h * 0.85, d + 0.16), Vector3(1.34, 0.13, 0.33), TRIM.darkened(0.16))
	FacetedMesh.add_mesh(body, "TimberAndStone", build.mesh(_material))
	FacetedMesh.box_collision(body, Vector3(0, (h - 0.40) * 0.5, 0), Vector3(size.x + 0.12, h + 0.4, size.z + 0.12))
	FacetedMesh.box_collision(body, Vector3(door_x, 0.045, d + 0.38), Vector3(1.27, 0.34, 0.72))


func _foundation_faces(build: FacetedMesh, w: float, d: float) -> void:
	for side: float in [-1.0, 1.0]:
		for row: int in range(2):
			for index: int in range(10):
				var x: float = lerpf(-w + 0.25, w - 0.25, float(index) / 9.0)
				build.box(Vector3(x + _random.randf_range(-0.09, 0.09), row * 0.23 - 0.08, d * side),
					Vector3(w * 0.21, 0.22, 0.19), _weather(STONE, 0.21))
			for index: int in range(7):
				var z: float = lerpf(-d + 0.26, d - 0.26, float(index) / 6.0)
				build.box(Vector3(w * side, row * 0.23 - 0.08, z + _random.randf_range(-0.06, 0.06)),
					Vector3(0.19, 0.23, d * 0.26), _weather(STONE, 0.21))


func _gable_roof(build: FacetedMesh, w: float, d: float, h: float, rise: float, tint: Color) -> void:
	var eaves: float = w + 0.44
	var edge: float = d + 0.38
	var ridgeline: float = h + rise + 0.12
	var lip: float = h - 0.16
	for side: float in [-1.0, 1.0]:
		var pitch: float = atan2(lip - ridgeline, side * eaves)
		# Each slat is part of the same mesh. Varied tile lengths break up the two roof planes.
		var boards: int = 18
		var width: float = edge * 2.0 / float(boards)
		for index: int in range(boards):
			var z: float = -edge + (float(index) + 0.5) * width
			var start: Vector3 = Vector3(0, ridgeline + _random.randf_range(0.0, 0.027), z)
			var end: Vector3 = Vector3(eaves * side + _random.randf_range(-0.055, 0.055), lip, z)
			var length: float = start.distance_to(end)
			var base: Basis = Basis(Vector3.BACK, pitch)
			build.box((start + end) * 0.5, Vector3(length, 0.13, width * 1.012), _weather(tint, 0.22), base)
			var split: float = _random.randf_range(0.33, 0.67)
			build.box(start.lerp(end, split) + Vector3.UP * 0.062, Vector3(length * 0.56, 0.045, width * 0.95), _weather(tint, 0.21), base)
		for end: float in [-edge, edge]:
			build.beam(Vector3(0, ridgeline, end), Vector3(eaves * side, lip, end), 0.18, 0.19, TRIM.darkened(0.13))
		build.box(Vector3(eaves * side, lip - 0.06, 0), Vector3(0.14, 0.22, edge * 2.0 + 0.06), TRIM.darkened(0.25))
	build.box(Vector3(0, ridgeline + 0.08, 0), Vector3(0.23, 0.17, edge * 2.0 + 0.12), TRIM.darkened(0.28))


func _door(build: FacetedMesh, x: float, z: float, height: float, lit: bool) -> void:
	var bottom: float = 0.31
	var y: float = bottom + height * 0.5
	build.box(Vector3(x, y, z), Vector3(1.28, height + 0.17, 0.17), TRIM.darkened(0.12))
	for index: int in range(6):
		var board_x: float = x - 0.49 + float(index) * 0.195
		build.box(Vector3(board_x, y, z + 0.10), Vector3(0.187, height - 0.08, 0.09), _weather(TIMBER.darkened(0.24), 0.17))
	build.box(Vector3(x + 0.35, y - 0.045, z + 0.19), Vector3(0.10, 0.12, 0.08), Color("#96815e"))
	if not lit:
		build.beam(Vector3(x - 0.64, bottom + height * 0.28, z + 0.18),
			Vector3(x + 0.64, bottom + height * 0.63, z + 0.18), 0.20, 0.11, TRIM)
	build.box(Vector3(x, 0.18, z + 0.30), Vector3(1.28, 0.21, 0.72), STONE)
	build.box(Vector3(x, 0.28, z + 0.17), Vector3(1.23, 0.15, 0.54), TRIM)


func _window(build: FacetedMesh, body: StaticBody3D, center: Vector3, yaw: float, lit: bool) -> void:
	var frame: Basis = Basis(Vector3.UP, yaw)
	build.box(center, Vector3(1.15, 1.00, 0.20), TRIM, frame)
	if lit:
		var glass: FacetedMesh = FacetedMesh.new()
		glass.box(center + frame.z * 0.112, Vector3(0.90, 0.77, 0.055), Color("#f1b267"), frame)
		FacetedMesh.add_mesh(body, "AmberPane", glass.mesh(_glass))
		for direction: float in [-1.0, 1.0]:
			build.box(center + frame.x * (0.22 * direction) + frame.z * 0.159,
				Vector3(0.060, 0.85, 0.065), TIMBER.darkened(0.24), frame)
		build.box(center + frame.z * 0.159, Vector3(0.98, 0.07, 0.07), TIMBER.darkened(0.24), frame)
		var sconce: OmniLight3D = _warm_light(4.25, 1.7)
		sconce.position = center + frame.z * 0.34 + Vector3.UP * 0.04
		body.add_child(sconce)
	else:
		build.box(center + frame.z * 0.106, Vector3(0.91, 0.77, 0.07), Color("#333c40"), frame)
		for direction: float in [-1.0, 1.0]:
			var shutter: Basis = frame * Basis(Vector3.BACK, direction * 0.07)
			build.box(center + frame.z * 0.15 + frame.y * direction * 0.163,
				Vector3(1.11, 0.17, 0.08), _weather(TRIM, 0.17), shutter)
	build.box(center - Vector3.UP * 0.51 + frame.z * 0.055, Vector3(1.30, 0.131, 0.28), TRIM, frame)


func _chimney(build: FacetedMesh, base: Vector3) -> void:
	build.box(base + Vector3.UP * 0.60, Vector3(0.70, 1.9, 0.63), STONE.darkened(0.25))
	for row: int in range(7):
		var y: float = float(row) * 0.20
		var shift: float = float(row % 2) * 0.10
		for side: float in [-1.0, 1.0]:
			build.box(base + Vector3(shift - 0.15, y, side * 0.32), Vector3(0.26, 0.18, 0.13), _weather(STONE, 0.28))
			build.box(base + Vector3(shift + 0.16, y, side * 0.32), Vector3(0.27, 0.18, 0.13), _weather(STONE, 0.28))
	build.box(base + Vector3.UP * 1.51, Vector3(0.86, 0.19, 0.79), STONE.darkened(0.19))


func _woodshed() -> void:
	var body: StaticBody3D = _body("OpenWoodshed", Vector2(10.15, 1.22), -0.5)
	var build: FacetedMesh = FacetedMesh.new()
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			var post: Vector3 = Vector3(side * 1.50, 0, end * 1.13)
			var height: float = 2.45 + end * 0.34
			build.box(post + Vector3.UP * height * 0.5, Vector3(0.21, height + 0.30, 0.21), TRIM)
			FacetedMesh.box_collision(body, post + Vector3.UP * height * 0.5, Vector3(0.22, height, 0.22))
		build.beam(Vector3(side * 1.51, 1.55, 1.15), Vector3(side * 0.94, 2.67, 1.15), 0.16, 0.13, TRIM)
	for index: int in range(10):
		var x: float = -1.55 + float(index) * 0.341
		build.box(Vector3(x, 2.60, 0.0), Vector3(0.355, 0.14, 2.95),
			_weather(Color("#52575a"), 0.21), Basis(Vector3.RIGHT, -0.27))
	for index: int in range(5):
		var y: float = 0.24 + float(index) * 0.35
		build.box(Vector3(0, y, -1.17), Vector3(3.04, 0.31, 0.135), _weather(TIMBER, 0.20))
	FacetedMesh.box_collision(body, Vector3(0, 0.90, -1.17), Vector3(3.10, 1.8, 0.18))
	FacetedMesh.box_collision(body, Vector3(0, 2.63, 0), Vector3(3.35, 0.16, 2.78))
	_crate(build, Vector3(1.0, 0.30, -0.56), 0.65)
	_crate(build, Vector3(0.45, 0.23, -0.65), 0.46)
	FacetedMesh.box_collision(body, Vector3(0.83, 0.30, -0.60), Vector3(1.15, 0.60, 0.69))
	FacetedMesh.add_mesh(body, "TimberAndCrates", build.mesh(_material))


func _crate(build: FacetedMesh, center: Vector3, edge: float) -> void:
	build.box(center, Vector3.ONE * edge * 0.95, TIMBER.darkened(0.25))
	for side: float in [-1.0, 1.0]:
		for index: int in range(4):
			var x: float = (float(index) - 1.5) * edge * 0.25
			build.box(center + Vector3(x, 0, side * edge * 0.49),
				Vector3(edge * 0.23, edge, edge * 0.060), _weather(TRIM, 0.20))
			build.box(center + Vector3(side * edge * 0.49, 0, x),
				Vector3(edge * 0.06, edge, edge * 0.23), _weather(TRIM, 0.20))
		build.box(center + Vector3(0, side * edge * 0.34, edge * 0.54),
			Vector3(edge, edge * 0.14, edge * 0.07), TRIM.darkened(0.13))
	build.box(center + Vector3.UP * (edge * 0.51), Vector3(edge, edge * 0.056, edge), TRIM)


func _well() -> void:
	var body: StaticBody3D = _body("StoneWell", Vector2(3.6, 0.2), -0.2)
	var build: FacetedMesh = FacetedMesh.new()
	var blocks: int = 12
	var dark: Color = Color("#32393b")
	var water: PackedVector3Array = FacetedMesh.ellipse(Vector3(0, 0.27, 0), Vector2(0.83, 0.83), blocks)
	build.cap(water, Vector3(0, 0.27, 0), dark)
	for row: int in range(4):
		var top: float = row * 0.24 + 0.12
		var radius: float = 0.94 if row == 3 else 0.88
		for index: int in range(blocks):
			var theta: float = (float(index) + float(row % 2) * 0.5) * TAU / float(blocks)
			var outward: Vector3 = Vector3(cos(theta), 0, -sin(theta))
			build.box(outward * radius + Vector3.UP * top,
				Vector3(0.26, 0.235, 0.448), _weather(STONE, 0.23), Basis(Vector3.UP, theta))
	for side: float in [-1.0, 1.0]:
		build.box(Vector3(side * 0.94, 1.36, 0.0), Vector3(0.16, 1.42, 0.20), TRIM)
	build.box(Vector3(0, 1.65, 0), Vector3(1.93, 0.093, 0.092), TIMBER)
	build.box(Vector3(0, 1.23, 0), Vector3(0.029, 0.78, 0.029), Color("#9a886b"))
	_gable_roof(build, 1.16, 0.62, 2.0, 0.51, Color("#585455"))
	FacetedMesh.add_mesh(body, "MasonryAndCanopy", build.mesh(_material))
	FacetedMesh.cylinder_collision(body, Vector3.UP * 0.55, 1.0, 1.45)


func _trail_marker() -> void:
	var body: StaticBody3D = _body("Waypost", Vector2(3.4, 17.9), 0.23)
	var build: FacetedMesh = FacetedMesh.new()
	build.box(Vector3(0, 0.82, 0), Vector3(0.18, 1.92, 0.20), TRIM)
	build.box(Vector3(-0.25, 1.61, 0.15), Vector3(0.98, 0.24, 0.13), Color("#927d5b"), Basis(Vector3.BACK, 0.082))
	build.box(Vector3(0.34, 1.29, 0.16), Vector3(0.85, 0.21, 0.14), Color("#6e6b54"), Basis(Vector3.BACK, -0.16))
	build.box(Vector3(0, 0.045, 0), Vector3(0.42, 0.35, 0.42), STONE)
	build.box(Vector3(-0.51, 1.61, 0.228), Vector3(0.11, 0.18, 0.025), Color("#afa884"))
	build.box(Vector3(0.54, 1.26, 0.243), Vector3(0.10, 0.14, 0.025), Color("#a0a47c"))
	FacetedMesh.add_mesh(body, "PaintedWaypost", build.mesh(_material))
	FacetedMesh.box_collision(body, Vector3.UP * 0.73, Vector3(0.22, 1.8, 0.22))


func _fence(start: Vector2, end: Vector2, spans: int) -> void:
	var fence: StaticBody3D = StaticBody3D.new()
	add_child(fence)
	var build: FacetedMesh = FacetedMesh.new()
	var previous: Vector3 = WatchlightTerrain.ground_position(start)
	for index: int in range(spans + 1):
		var p: Vector3 = WatchlightTerrain.ground_position(start.lerp(end, float(index) / float(spans)))
		var reach: float = _random.randf_range(0.95, 1.09)
		build.box(p + Vector3.UP * 0.44, Vector3(0.17, reach, 0.19), _weather(TRIM, 0.20))
		if index > 0:
			for y: float in [0.37, 0.73]:
				build.beam(previous + Vector3.UP * y, p + Vector3.UP * (y + _random.randf_range(-0.045, 0.045)),
					0.12, 0.115, _weather(TRIM, 0.26))
			var direction: Vector3 = p - previous
			var center: Vector3 = previous.lerp(p, 0.5) + Vector3.UP * 0.44
			var yaw: float = atan2(direction.x, direction.z)
			var pitch: float = -atan2(direction.y, Vector2(direction.x, direction.z).length())
			FacetedMesh.box_collision(fence, center, Vector3(0.15, 0.94, direction.length()),
				Basis.from_euler(Vector3(pitch, yaw, 0)))
		previous = p
	FacetedMesh.add_mesh(fence, "SplitRail", build.mesh(_material))


func _lantern(point: Vector2, height: float, yaw: float) -> void:
	var body: StaticBody3D = _body("TrailLantern", point, yaw)
	var build: FacetedMesh = FacetedMesh.new()
	var iron: Color = Color("#36383d")
	var lantern: Vector3 = Vector3(0.46, height - 0.31, 0.0)
	build.box(Vector3.UP * height * 0.5, Vector3(0.15, height + 0.12, 0.18), TRIM)
	build.beam(Vector3(0, height * 0.67, 0), Vector3(0.38, height - 0.06, 0), 0.093, 0.10, TIMBER)
	build.box(Vector3(0.24, height, 0), Vector3(0.59, 0.11, 0.13), TRIM)
	build.box(lantern + Vector3.UP * 0.226, Vector3(0.04, 0.17, 0.04), iron)
	for y: float in [-0.14, 0.14]:
		build.box(lantern + Vector3.UP * y, Vector3(0.25, 0.077, 0.25), iron)
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			build.box(lantern + Vector3(side * 0.099, 0, end * 0.099), Vector3(0.03, 0.26, 0.03), iron)
	FacetedMesh.add_mesh(body, "LanternAndPost", build.mesh(_material))
	var glass: FacetedMesh = FacetedMesh.new()
	glass.box(lantern, Vector3(0.174, 0.245, 0.174), Color("#ffcb83"))
	FacetedMesh.add_mesh(body, "AmberGlass", glass.mesh(_glass))
	var glow: OmniLight3D = _warm_light(5.9, 2.35)
	glow.position = lantern + Vector3(0.22, 0.02, 0.12)
	body.add_child(glow)
	FacetedMesh.box_collision(body, Vector3.UP * height * 0.5, Vector3(0.18, height, 0.20))


func _dock() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "StillwaterLanding"
	add_child(body)
	var build: FacetedMesh = FacetedMesh.new()
	var start: Vector3 = WatchlightTerrain.ground_position(Vector2(24.0, 12.0)) + Vector3.UP * 0.09
	var finish: Vector3 = Vector3(24.0, WatchlightTerrain.WATER_HEIGHT + 0.62, 6.82)
	# Start the access ramp below the bank so the capsule never meets a vertical step.
	var entry: Vector3 = WatchlightTerrain.ground_position(Vector2(24.0, 13.55)) - Vector3.UP * 0.20
	_dock_deck(body, build, entry, start, 5)
	_dock_deck(body, build, start, finish, 17)
	for side: float in [-1.0, 1.0]:
		var shift: Vector3 = Vector3(side * 0.71, -0.17, 0)
		build.beam(start + shift, finish + shift, 0.17, 0.20, TIMBER)
		for t: float in [0.16, 0.51, 0.94]:
			var point: Vector3 = start.lerp(finish, t) + Vector3.RIGHT * side * 0.75
			build.box(point - Vector3.UP * 0.62, Vector3(0.19, 1.84, 0.21), TRIM.darkened(0.15))
	FacetedMesh.add_mesh(body, "PlankedJetty", build.mesh(_material))


func _dock_deck(body: StaticBody3D, build: FacetedMesh, start: Vector3, finish: Vector3, planks: int) -> void:
	var length: float = start.distance_to(finish)
	var pitch: float = atan2(finish.y - start.y, start.z - finish.z)
	var deck: Basis = Basis(Vector3.RIGHT, pitch)
	var spacing: float = length / float(planks)
	for index: int in range(planks):
		var point: Vector3 = start.lerp(finish, (float(index) + 0.5) / float(planks))
		var width: float = 1.78 + _random.randf_range(-0.12, 0.09)
		build.box(point, Vector3(width, 0.155, spacing * 0.96), _weather(TRIM, 0.23), deck)
	FacetedMesh.box_collision(body, start.lerp(finish, 0.5), Vector3(1.76, 0.155, length), deck)


func _body(label: String, point: Vector2, yaw: float) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = label
	body.position = WatchlightTerrain.ground_position(point)
	body.rotation.y = yaw
	add_child(body)
	return body


func _warm_light(radius: float, energy: float) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = Color("#ffba74")
	light.light_energy = energy
	light.omni_range = radius
	light.omni_attenuation = 1.2
	return light


func _weather(tint: Color, amount: float) -> Color:
	return tint.lerp(Color("#202326"), _random.randf() * amount).lightened(_random.randf() * amount * 0.22)
