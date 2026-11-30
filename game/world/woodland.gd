extends Node3D
## Shared vegetation meshes, authored silhouettes along the route, and seeded woodland scatter.

const OVERLOOK_TREES: Array[Vector2] = [
	Vector2(-6.4, 40.9), Vector2(9.2, 37.1), Vector2(-10.7, 33.2),
	Vector2(10.1, 30.2), Vector2(-9.8, 23.8), Vector2(8.9, 24.2),
	Vector2(-8.0, 16.7), Vector2(10.2, 18.6), Vector2(14.4, 16.1),
]
const BATCH_SPAN: float = 32.0
const SPRUCE_COLORS: Array[Color] = [
	Color("#315249"), Color("#3f6052"), Color("#3b534d"), Color("#294441"),
]
const ROCK_GROUPS: Array[Vector2] = [
	Vector2(-10, 40), Vector2(12, 29), Vector2(-17, 22), Vector2(-28, 16),
	Vector2(-26, 2), Vector2(-15, -17), Vector2(-20, -29), Vector2(13, -25),
	Vector2(35, -9), Vector2(30, 9), Vector2(43, 17), Vector2(43, -19),
]

var _random: RandomNumberGenerator = RandomNumberGenerator.new()
var _material: StandardMaterial3D = FacetedMesh.material()


func _ready() -> void:
	_random.seed = 17253
	_plant_forest()
	_place_rocks()
	_plant_understory()


func _plant_forest() -> void:
	var spruce_meshes: Array[ArrayMesh] = []
	var pine_groups: Array[Array] = []
	for variant: int in range(SPRUCE_COLORS.size()):
		spruce_meshes.append(_spruce(variant))
		pine_groups.append([])
	var bare_trees: Array[Transform3D] = []
	for index: int in range(OVERLOOK_TREES.size()):
		var point: Vector2 = OVERLOOK_TREES[index]
		var tree: Transform3D = _placement(point, _random.randf_range(0.98, 1.37))
		pine_groups[index % spruce_meshes.size()].append(tree)
		_trunk_collision(tree)

	# Jittered broad spacing keeps trunks separated while leaving irregular openings.
	for z: int in range(-73, 74, 5):
		for x: int in range(-73, 74, 5):
			var point: Vector2 = Vector2(x, z) + Vector2(_random.randf_range(-1.8, 1.8), _random.randf_range(-1.8, 1.8))
			if not _can_plant_tree(point):
				continue
			var distance: float = maxf(absf(point.x), absf(point.y))
			var tree: Transform3D = _placement(point, _random.randf_range(0.63, 1.45))
			if _random.randf() < 0.086:
				bare_trees.append(tree)
			else:
				pine_groups[_random.randi_range(0, spruce_meshes.size() - 1)].append(tree)
			if distance < WatchlightTerrain.LIMIT:
				_trunk_collision(tree)
	for variant: int in range(spruce_meshes.size()):
		_batch("Spruce%s" % variant, spruce_meshes[variant], pine_groups[variant], true)
	_batch("BareBirch", _birch(), bare_trees, true)


func _can_plant_tree(point: Vector2) -> bool:
	var clearing: float = Vector2(point.x / 13.3, (point.y + 2.0) / 16.0).length()
	if clearing < 1.0 or WatchlightTerrain.pond_distance(point) < 1.13:
		return false
	if WatchlightTerrain.trail_distance(point) < 2.9:
		return false
	for tree: Vector2 in OVERLOOK_TREES:
		if point.distance_squared_to(tree) < 15.0:
			return false
	return _random.randf() > 0.30


func _spruce(variant: int) -> ArrayMesh:
	var build: FacetedMesh = FacetedMesh.new()
	var lean: Vector3 = Vector3(_random.randf_range(-0.54, 0.54), 0.0, _random.randf_range(-0.54, 0.54))
	var tiers: int = [5, 5, 4, 6][variant]
	var lowest: float = [2.35, 2.17, 2.95, 2.77][variant]
	var crown_height: float = [7.6, 7.05, 8.7, 7.9][variant]
	var breadth: float = [1.65, 1.89, 1.55, 1.28][variant]
	var trunk: Color = Color("#514544")
	build.rings(FacetedMesh.ellipse(Vector3(0.0, -0.35, 0.0), Vector2(0.28, 0.24), 7),
		FacetedMesh.ellipse(Vector3(0.0, 2.15, 0.0), Vector2(0.16, 0.16), 7), trunk, 0.38)
	build.rings(FacetedMesh.ellipse(Vector3(0.0, 2.15, 0.0), Vector2(0.16, 0.16), 7),
		FacetedMesh.ellipse(Vector3(0.0, crown_height - 0.3, 0.0) + lean, Vector2(0.035, 0.035), 7), trunk, 0.38)
	var foliage: Color = SPRUCE_COLORS[variant]
	for tier: int in range(tiers):
		var t: float = float(tier) / float(tiers - 1)
		var center: Vector3 = Vector3(0.0, lerpf(lowest, crown_height - 1.68, t), 0.0) + lean * t
		var radius: float = lerpf(breadth, 0.42, t)
		var phase: float = _random.randf_range(0.0, TAU)
		var skirt: PackedVector3Array = FacetedMesh.ellipse(center - Vector3.UP * 0.10, Vector2.ONE * radius * 0.44, 8, phase)
		var edge: PackedVector3Array = FacetedMesh.ellipse(center, Vector2(radius, radius * 0.90), 8, phase)
		var crown: PackedVector3Array = FacetedMesh.ellipse(center + Vector3.UP * (1.70 - t * 0.24) + lean * 0.4,
			Vector2.ONE * (0.27 - t * 0.20), 8, phase)
		for index: int in range(edge.size()):
			var push: float = _random.randf_range(0.81, 1.15)
			edge[index] = center + (edge[index] - center) * push + Vector3.UP * _random.randf_range(-0.30, 0.31)
		build.rings(skirt, edge, foliage.darkened(0.26), 0.20)
		build.rings(edge, crown, foliage.lightened(t * 0.065), 0.20)
		build.cap(crown, center + Vector3.UP * (1.91 - t * 0.24) + lean * 0.4, foliage.lightened(0.10))
		build.cap(skirt, center - Vector3.UP * 0.10, foliage.darkened(0.29), false)
	build.beam(Vector3(0.0, 1.4, 0.0), Vector3(0.80, 1.85, -0.26), 0.10, 0.09, trunk)
	return build.mesh(_material)


func _birch() -> ArrayMesh:
	var build: FacetedMesh = FacetedMesh.new()
	var bark: Color = Color("#a7a79b")
	var shadow: Color = Color("#535853")
	var elbow: Vector3 = Vector3(0.09, 3.14, -0.12)
	var crown: Vector3 = Vector3(-0.18, 6.5, 0.11)
	build.rings(FacetedMesh.ellipse(Vector3(0.0, -0.28, 0.0), Vector2(0.20, 0.19), 6),
		FacetedMesh.ellipse(elbow, Vector2(0.14, 0.12), 6), bark, 0.26)
	build.rings(FacetedMesh.ellipse(elbow, Vector2(0.14, 0.12), 6),
		FacetedMesh.ellipse(crown, Vector2(0.033, 0.03), 6), bark, 0.23)
	var branches: Array[Vector3] = [Vector3(1.45, 5.28, 0.1), Vector3(-1.48, 4.93, -0.19), Vector3(0.53, 6.05, -0.87)]
	for index: int in range(branches.size()):
		var twig: Vector3 = branches[index]
		var start: Vector3 = elbow + Vector3.UP * index * 0.63
		var fork: Vector3 = start.lerp(twig, 0.72)
		build.beam(start, fork, 0.15, 0.12, bark)
		build.beam(fork, twig, 0.080, 0.067, bark)
		build.beam(fork, twig + Vector3(-0.5, 0.4, 0.33), 0.05, 0.045, shadow)
	for index: int in range(13):
		var height: float = 0.36 + float(index) * 0.38
		var side: float = 1.0 if index % 2 == 0 else -1.0
		var width: float = 0.179 - height * 0.018
		build.box(Vector3(0.08 * sin(height), height, width * side), Vector3(width * 1.22, 0.039 + float(index % 3) * 0.023, 0.018), shadow)
	return build.mesh(_material)


func _place_rocks() -> void:
	var small: Array[Transform3D] = []
	var slate: Array[Transform3D] = []
	for center: Vector2 in ROCK_GROUPS:
		for index: int in range(6):
			var point: Vector2 = center + Vector2(_random.randf_range(-3.4, 3.4), _random.randf_range(-3.0, 3.0))
			if WatchlightTerrain.trail_distance(point) < 1.65:
				continue
			var scale_factor: float = _random.randf_range(0.78, 2.25)
			var transform_at: Transform3D = _placement(point, scale_factor, 0.05)
			slate.append(transform_at)
			if scale_factor > 1.25:
				var body: StaticBody3D = StaticBody3D.new()
				body.position = transform_at.origin
				add_child(body)
				FacetedMesh.cylinder_collision(body, Vector3(0.0, scale_factor * 0.25, 0.0), scale_factor * 0.59, scale_factor * 0.98)
	for index: int in range(310):
		var point: Vector2 = Vector2(_random.randf_range(-49.0, 48.0), _random.randf_range(-42.0, 50.0))
		if WatchlightTerrain.pond_distance(point) > 0.82 and WatchlightTerrain.trail_distance(point) > 0.86:
			small.append(_placement(point, _random.randf_range(0.09, 0.50)))
	_batch("SlateOutcrops", _rock(Color("#6a7175")), slate, true)
	_batch("LooseStone", _rock(Color("#696b5f")), small, false)


func _rock(color: Color) -> ArrayMesh:
	var build: FacetedMesh = FacetedMesh.new()
	var foot: PackedVector3Array = FacetedMesh.ellipse(Vector3(0, -0.34, 0), Vector2(0.63, 0.48), 7, 0.3)
	var middle: PackedVector3Array = FacetedMesh.ellipse(Vector3(0, 0.17, 0), Vector2(0.78, 0.62), 7, 0.12)
	var crown: PackedVector3Array = FacetedMesh.ellipse(Vector3(-0.16, 0.75, 0.1), Vector2(0.52, 0.42), 7, 0.32)
	for index: int in range(crown.size()):
		middle[index].y += _random.randf_range(-0.18, 0.20)
		crown[index].y += _random.randf_range(-0.20, 0.20)
	build.rings(foot, middle, color.darkened(0.28), 0.23)
	build.rings(middle, crown, color, 0.34)
	build.cap(crown, Vector3(-0.18, 0.84, 0.17), color.lerp(Color("#637259"), 0.47))
	return build.mesh(_material)


func _plant_understory() -> void:
	var grass: Array[Transform3D] = []
	var reeds: Array[Transform3D] = []
	var ferns: Array[Transform3D] = []
	var bracken: Array[Transform3D] = []
	for index: int in range(1750):
		var point: Vector2 = Vector2(_random.randf_range(-46.0, 46.0), _random.randf_range(-42.0, 51.0))
		var path: float = WatchlightTerrain.trail_distance(point)
		var pond: float = WatchlightTerrain.pond_distance(point)
		if path < 1.20 or pond < 0.89:
			continue
		if index % 6 == 0 and path > 2.25:
			var fern: Transform3D = _placement(point, _random.randf_range(0.62, 1.3), -0.025)
			if index % 18 == 0:
				bracken.append(fern)
			else:
				ferns.append(fern)
		else:
			grass.append(_placement(point, _random.randf_range(0.45, 1.4), -0.025))
	for index: int in range(88):
		var angle: float = float(index) * TAU / 88.0
		var radial: Vector2 = Vector2.from_angle(angle) * WatchlightTerrain.POND_SIZE * _random.randf_range(0.98, 1.09)
		var point: Vector2 = WatchlightTerrain.POND + radial
		if point.distance_to(Vector2(24.0, 8.0)) > 2.7:
			reeds.append(_placement(point, _random.randf_range(0.80, 1.47), -0.06))
	_batch("Tussocks", _grass(Color("#616d55"), 0.52, 0.15), grass, false)
	_batch("ShoreReeds", _grass(Color("#8b8663"), 1.12, 0.095), reeds, false)
	_batch("WoodFern", _fern(Color("#5b7058"), Color("#7d8766")), ferns, false)
	_batch("RustBracken", _fern(Color("#756447"), Color("#8d7e56")), bracken, false)


func _grass(tint: Color, height: float, width: float) -> ArrayMesh:
	var build: FacetedMesh = FacetedMesh.new()
	for index: int in range(8):
		var direction: Vector2 = Vector2.from_angle(float(index) * 2.399)
		var side: Vector3 = Vector3(direction.x, 0.0, direction.y) * width * _random.randf_range(0.75, 1.25)
		var center: Vector3 = side.cross(Vector3.UP) * _random.randf_range(0.2, 1.3)
		var knee: Vector3 = center + Vector3.UP * height * _random.randf_range(0.38, 0.63) + side.cross(Vector3.UP) * 0.35
		var tip: Vector3 = center + Vector3.UP * height * _random.randf_range(0.63, 1.13) + side.cross(Vector3.UP) * 1.05
		build.quad(center - side * 0.38, center + side * 0.38, knee + side * 0.18, knee - side * 0.18, tint.darkened(0.21))
		build.triangle(knee - side * 0.18, knee + side * 0.18, tip, tint.lightened(float(index % 3) * 0.06))
	return build.mesh(_plant_material())


func _fern(base: Color, tip: Color) -> ArrayMesh:
	var build: FacetedMesh = FacetedMesh.new()
	for index: int in range(7):
		var angle: float = float(index) * TAU / 7.0
		var stem: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		var side: Vector3 = stem.cross(Vector3.UP)
		var tint: Color = base.lerp(tip, float(index % 3) * 0.26)
		for leaf: int in range(4):
			var distance: float = float(leaf) * 0.133 + 0.14
			var leaf_center: Vector3 = stem * distance + Vector3.UP * (distance * 1.48 - distance * distance)
			var edge: float = (0.25 - float(leaf) * 0.045)
			build.triangle(leaf_center - stem * 0.09, leaf_center + side * edge, leaf_center + stem * 0.11, tint)
			build.triangle(leaf_center + stem * 0.11, leaf_center - side * edge, leaf_center - stem * 0.09, tint.darkened(0.11))
	return build.mesh(_plant_material())


func _plant_material() -> StandardMaterial3D:
	var material: StandardMaterial3D = FacetedMesh.material()
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


func _placement(point: Vector2, scale_factor: float, y_offset: float = 0.0) -> Transform3D:
	var basis: Basis = Basis(Vector3.UP, _random.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale_factor)
	return Transform3D(basis, WatchlightTerrain.ground_position(point) + Vector3.UP * y_offset)


func _trunk_collision(placement: Transform3D) -> void:
	var scale_factor: float = placement.basis.x.length()
	var trunk: StaticBody3D = StaticBody3D.new()
	trunk.position = placement.origin
	add_child(trunk)
	FacetedMesh.cylinder_collision(trunk, Vector3.UP * (2.4 * scale_factor), 0.24 * scale_factor, 5.1 * scale_factor)


func _batch(label: String, geometry: ArrayMesh, transforms: Array, shadows: bool) -> void:
	# A forest-wide MultiMesh would submit every tree whenever any one is on screen.
	var patches: Dictionary[Vector2i, Array] = {}
	for placement: Transform3D in transforms:
		var cell: Vector2i = Vector2i(floori(placement.origin.x / BATCH_SPAN), floori(placement.origin.z / BATCH_SPAN))
		if not patches.has(cell):
			patches[cell] = []
		patches[cell].append(placement)
	for cell: Vector2i in patches:
		var patch: Array = patches[cell]
		var batch: MultiMesh = MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = geometry
		batch.instance_count = patch.size()
		for index: int in range(patch.size()):
			batch.set_instance_transform(index, patch[index])
		var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
		instance.name = "%s_%s_%s" % [label, cell.x, cell.y]
		instance.multimesh = batch
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
