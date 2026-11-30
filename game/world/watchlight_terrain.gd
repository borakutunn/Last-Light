class_name WatchlightTerrain
extends Node3D

const EXTENT: int = 76
const STEP: int = 2
const LIMIT: float = 58.0
const POND: Vector2 = Vector2(25.0, -3.0)
const POND_SIZE: Vector2 = Vector2(11.5, 12.5)
const WATER_HEIGHT: float = -1.18

const RIDGE_TRAIL: PackedVector2Array = [
	Vector2(4, 50), Vector2(2, 41), Vector2(2, 34), Vector2(-1, 27),
	Vector2(-4, 21), Vector2(-3, 14), Vector2(0, 7), Vector2(0, 0),
	Vector2(0, -7), Vector2(3, -13), Vector2(1, -22), Vector2(-4, -28),
	Vector2(-12, -30), Vector2(-19, -26), Vector2(-24, -17),
]
const POND_TRAIL: PackedVector2Array = [
	Vector2(0, 6), Vector2(7, 7), Vector2(12, 9), Vector2(17, 13),
	Vector2(25, 14), Vector2(33, 12), Vector2(39, 7), Vector2(40, 0),
	Vector2(39, -10), Vector2(34, -17), Vector2(25, -19),
	Vector2(16, -17), Vector2(9, -15), Vector2(3, -13),
]
const WEST_TRAIL: PackedVector2Array = [
	Vector2(-3, 14), Vector2(-11, 11), Vector2(-17, 6), Vector2(-20, -2),
	Vector2(-20, -10), Vector2(-24, -17),
]
const WATER_SHADER: Shader = preload("res://game/world/stillwater.gdshader")


func _ready() -> void:
	_build_ground()
	_build_pond()
	_build_boundary()


static func trail_distance(point: Vector2) -> float:
	return minf(_distance_to_path(point, RIDGE_TRAIL),
		minf(_distance_to_path(point, POND_TRAIL), _distance_to_path(point, WEST_TRAIL)))


static func pond_distance(point: Vector2) -> float:
	return ((point - POND) / POND_SIZE).length()


static func ground_position(point: Vector2) -> Vector3:
	var cell: Vector2 = (point / float(STEP)).floor()
	var origin: Vector2 = cell * float(STEP)
	var uv: Vector2 = (point - origin) / float(STEP)
	var a: float = _elevation(origin)
	var b: float = _elevation(origin + Vector2(STEP, 0))
	var c: float = _elevation(origin + Vector2(STEP, STEP))
	var d: float = _elevation(origin + Vector2(0, STEP))
	var height: float
	if (int(cell.x + cell.y) & 1) == 0:
		height = a + (b - a) * uv.x + (c - b) * uv.y if uv.x > uv.y 			else a + (c - d) * uv.x + (d - a) * uv.y
	else:
		height = a + (b - a) * uv.x + (d - a) * uv.y if uv.x + uv.y < 1.0 			else c + (d - c) * (1.0 - uv.x) + (b - c) * (1.0 - uv.y)
	return Vector3(point.x, height, point.y)


static func _elevation(point: Vector2) -> float:
	var x: float = point.x
	var z: float = point.y
	var hills: float = -0.15 + 0.55 * sin(x * 0.12 + z * 0.11) + 0.4 * cos(z * 0.21)
	hills += 0.20 * sin(x * 0.29 - z * 0.23)
	hills += 6.80 * exp(-pow((z - 43.0) / 20.0, 2.0)) * (0.75 + 0.25 * cos(x * 0.056))
	hills += 6.3 * exp(-Vector2((x + 36.0) / 15.0, (z - 17.0) / 18.0).length_squared())
	hills += 9.7 * exp(-Vector2((x + 29.0) / 21.0, (z + 47.0) / 15.0).length_squared())
	hills += 7.5 * exp(-Vector2((x - 32.0) / 25.0, (z + 52.0) / 16.0).length_squared())
	var clearing: float = Vector2(x / 17.5, (z + 2.0) / 19.0).length()
	hills = lerpf(0.26 + z * 0.021 + x * 0.008, hills, smoothstep(0.48, 1.18, clearing))
	var pond: float = pond_distance(point)
	hills = lerpf(-2.53 + pond * pond * 0.63, hills, smoothstep(0.70, 1.13, pond))
	var edge: float = maxf(absf(x), absf(z))
	hills += smoothstep(49.0, 67.0, edge) * (6.3 + 1.2 * sin(x * 0.21 + z * 0.2))
	return hills


static func _distance_to_path(point: Vector2, path: PackedVector2Array) -> float:
	var minimum: float = INF
	for index: int in range(1, path.size()):
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(point, path[index - 1], path[index])
		minimum = minf(minimum, point.distance_squared_to(closest))
	return sqrt(minimum)


func _build_ground() -> void:
	var ground: FacetedMesh = FacetedMesh.new()
	for z: int in range(-EXTENT, EXTENT, STEP):
		for x: int in range(-EXTENT, EXTENT, STEP):
			var a: Vector3 = Vector3(x, _elevation(Vector2(x, z)), z)
			var b: Vector3 = Vector3(x + STEP, _elevation(Vector2(x + STEP, z)), z)
			var c: Vector3 = Vector3(x + STEP, _elevation(Vector2(x + STEP, z + STEP)), z + STEP)
			var d: Vector3 = Vector3(x, _elevation(Vector2(x, z + STEP)), z + STEP)
			if (x + z) % (STEP * 2) == 0:
				_ground_face(ground, a, b, c)
				_ground_face(ground, a, c, d)
			else:
				_ground_face(ground, a, b, d)
				_ground_face(ground, b, c, d)
	var geometry: ArrayMesh = ground.mesh(FacetedMesh.material())
	var ground_mesh: MeshInstance3D = FacetedMesh.add_mesh(self, "TerrainMesh", geometry)
	# Open ground receives scenery shadows. Excluding it from the shadow map avoids self-shadow stripes.
	ground_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var terrain_body: StaticBody3D = StaticBody3D.new()
	terrain_body.name = "TerrainCollision"
	add_child(terrain_body)
	var collider: CollisionShape3D = CollisionShape3D.new()
	collider.shape = geometry.create_trimesh_shape()
	terrain_body.add_child(collider)


func _ground_face(ground: FacetedMesh, a: Vector3, b: Vector3, c: Vector3) -> void:
	var center: Vector3 = (a + b + c) / 3.0
	var point: Vector2 = Vector2(center.x, center.z)
	var noise: float = 0.5 + 0.5 * sin(point.x * 0.77 + sin(point.y * 1.3)) * cos(point.y * 0.66)
	var trail: float = trail_distance(point)
	var grass: Color = Color("#30413d").lerp(Color("#53604b"), noise * 0.74)
	var dirt: Color = Color("#575451").lerp(Color("#77705e"), noise * 0.58)
	var slope: float = 1.0 - absf((b - a).cross(c - a).normalized().y)
	var tint: Color = grass.lerp(Color("#515959"), smoothstep(0.045, 0.29, slope))
	tint = tint.lerp(dirt, 1.0 - smoothstep(0.70, 2.55, trail + (noise - 0.5) * 0.94))
	var shore: float = 1.0 - smoothstep(0.92, 1.13, pond_distance(point))
	tint = tint.lerp(Color("#4c5350").lerp(Color("#636258"), noise), shore * 0.85)
	ground.triangle(a, b, c, tint)


func _build_pond() -> void:
	var water: FacetedMesh = FacetedMesh.new()
	var center: Vector3 = Vector3(POND.x, WATER_HEIGHT, POND.y)
	var edge: PackedVector3Array = FacetedMesh.ellipse(center, POND_SIZE * 1.19, 40)
	water.cap(edge, center, Color.WHITE)
	var surface: ShaderMaterial = ShaderMaterial.new()
	surface.shader = WATER_SHADER
	surface.set_shader_parameter(&"basin_center", POND)
	surface.set_shader_parameter(&"basin_size", POND_SIZE)
	var instance: MeshInstance3D = FacetedMesh.add_mesh(self, "StillwaterSurface", water.mesh(surface))
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_boundary() -> void:
	var boundary: StaticBody3D = StaticBody3D.new()
	boundary.name = "WoodedRidgeBoundary"
	boundary.collision_layer = 4
	add_child(boundary)
	for side: float in [-1.0, 1.0]:
		FacetedMesh.box_collision(boundary, Vector3(side * LIMIT, 6.0, 0.0), Vector3(1.0, 24.0, LIMIT * 2.0))
		FacetedMesh.box_collision(boundary, Vector3(0.0, 6.0, side * LIMIT), Vector3(LIMIT * 2.0, 24.0, 1.0))
