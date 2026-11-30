class_name FacetedMesh
extends RefCounted
## Builds clockwise, flat-shaded triangles with a color per face.

var _vertices: PackedVector3Array = PackedVector3Array()
var _normals: PackedVector3Array = PackedVector3Array()
var _colors: PackedColorArray = PackedColorArray()


func triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	var normal: Vector3 = (c - a).cross(b - a).normalized()
	_vertices.append(a)
	_vertices.append(b)
	_vertices.append(c)
	for index: int in range(3):
		_normals.append(normal)
		_colors.append(tint)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	triangle(a, b, c, tint)
	triangle(a, c, d, tint)


func box(center: Vector3, size: Vector3, tint: Color, basis: Basis = Basis.IDENTITY) -> void:
	var h: Vector3 = size * 0.5
	var a: Vector3 = center + basis * Vector3(-h.x, -h.y, -h.z)
	var b: Vector3 = center + basis * Vector3(h.x, -h.y, -h.z)
	var c: Vector3 = center + basis * Vector3(h.x, -h.y, h.z)
	var d: Vector3 = center + basis * Vector3(-h.x, -h.y, h.z)
	var e: Vector3 = center + basis * Vector3(-h.x, h.y, -h.z)
	var f: Vector3 = center + basis * Vector3(h.x, h.y, -h.z)
	var g: Vector3 = center + basis * Vector3(h.x, h.y, h.z)
	var i: Vector3 = center + basis * Vector3(-h.x, h.y, h.z)
	quad(e, f, g, i, tint.lightened(0.035))
	quad(d, c, b, a, tint.darkened(0.1))
	quad(a, b, f, e, tint)
	quad(b, c, g, f, tint)
	quad(c, d, i, g, tint)
	quad(d, a, e, i, tint)


func beam(from: Vector3, to: Vector3, width: float, depth: float, tint: Color) -> void:
	var up: Vector3 = (to - from).normalized()
	var cross_axis: Vector3 = Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT
	var right: Vector3 = up.cross(cross_axis).normalized()
	var basis: Basis = Basis(right, up, right.cross(up))
	box((from + to) * 0.5, Vector3(width, from.distance_to(to), depth), tint, basis)


func rings(lower: PackedVector3Array, upper: PackedVector3Array, tint: Color,
		facets: float = 0.08) -> void:
	for index: int in range(lower.size()):
		var next: int = (index + 1) % lower.size()
		var shade: Color = tint.darkened(facets * float((index * 3) % 5) * 0.25)
		quad(lower[index], lower[next], upper[next], upper[index], shade)


func cap(ring: PackedVector3Array, center: Vector3, tint: Color, top: bool = true) -> void:
	for index: int in range(ring.size()):
		var next: int = (index + 1) % ring.size()
		if top:
			triangle(center, ring[index], ring[next], tint)
		else:
			triangle(center, ring[next], ring[index], tint)


func mesh(material: Material) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	var result: ArrayMesh = ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	result.surface_set_material(0, material)
	return result


static func material() -> StandardMaterial3D:
	var result: StandardMaterial3D = StandardMaterial3D.new()
	result.vertex_color_use_as_albedo = true
	result.vertex_color_is_srgb = true
	result.roughness = 0.88
	return result


static func ellipse(center: Vector3, radius: Vector2, sides: int, angle: float = 0.0) -> PackedVector3Array:
	var ring: PackedVector3Array = PackedVector3Array()
	for index: int in range(sides):
		var theta: float = angle + TAU * float(index) / float(sides)
		ring.append(center + Vector3(cos(theta) * radius.x, 0.0, sin(theta) * radius.y))
	return ring


static func add_mesh(parent: Node3D, label: String, geometry: ArrayMesh) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = label
	instance.mesh = geometry
	parent.add_child(instance)
	return instance


static func box_collision(body: StaticBody3D, center: Vector3, size: Vector3,
		orientation: Basis = Basis.IDENTITY) -> void:
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	var collider: CollisionShape3D = CollisionShape3D.new()
	collider.shape = shape
	collider.transform = Transform3D(orientation, center)
	body.add_child(collider)


static func cylinder_collision(body: StaticBody3D, center: Vector3, radius: float, height: float) -> void:
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var collider: CollisionShape3D = CollisionShape3D.new()
	collider.shape = shape
	collider.position = center
	body.add_child(collider)
