extends RefCounted
class_name VeilArt
static var mats: Dictionary = {}
static var meshes: Dictionary = {}
static func mat(color: Color, metal: float = 0.0, glow: float = 0.0) -> StandardMaterial3D:
	var key = str(color) + "|" + str(metal) + "|" + str(glow)
	if mats.has(key): return mats[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = 0.58 if metal > 0.0 else 0.83
	if glow > 0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mats[key] = m
	return m

static func group(parent: Node3D, p := Vector3.ZERO) -> Node3D:
	var node = Node3D.new()
	parent.add_child(node)
	node.position = p
	return node

static func inst(parent: Node3D, mesh: Mesh, p: Vector3, color: Color, rot := Vector3.ZERO, metal := 0.0, glow := 0.0) -> MeshInstance3D:
	var obj = MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = mat(color, metal, glow)
	parent.add_child(obj)
	obj.position = p
	obj.rotation = rot
	return obj

static func box(parent: Node3D, p: Vector3, dim: Vector3, color: Color, rot := Vector3.ZERO, metal := 0.0, glow := 0.0) -> MeshInstance3D:
	var key = "box" + str(dim)
	if not meshes.has(key):
		var m = BoxMesh.new()
		m.size = dim
		meshes[key] = m
	return inst(parent, meshes[key], p, color, rot, metal, glow)

static func sphere(parent: Node3D, p: Vector3, size: Vector3, color: Color, metal := 0.0, glow := 0.0, detail := 12) -> MeshInstance3D:
	var key = "sphere" + str(detail)
	if not meshes.has(key):
		var m = SphereMesh.new()
		m.radius = 1
		m.height = 2
		m.radial_segments = detail
		m.rings = maxi(4, detail / 2)
		meshes[key] = m
	var s = inst(parent, meshes[key], p, color, Vector3.ZERO, metal, glow)
	s.scale = size
	return s

static func cylinder(parent: Node3D, p: Vector3, r1: float, r2: float, h: float, color: Color, sides := 10, rot := Vector3.ZERO, metal := 0.0, glow := 0.0) -> MeshInstance3D:
	var key = "cyl" + str([r1,r2,h,sides])
	if not meshes.has(key):
		var m = CylinderMesh.new()
		m.top_radius = r1
		m.bottom_radius = r2
		m.height = h
		m.radial_segments = sides
		meshes[key] = m
	return inst(parent, meshes[key], p, color, rot, metal, glow)

static func link(parent: Node3D, a: Vector3, b: Vector3, r: float, color: Color, end_r := -1.0, metal := 0.0, glow := 0.0) -> MeshInstance3D:
	var d = b - a
	var obj = cylinder(parent, (a+b)*0.5, r if end_r < 0 else end_r, r, d.length(), color, 8, Vector3.ZERO, metal, glow)
	var axis = d.normalized()
	if absf(axis.dot(Vector3.UP)) > 0.999:
		obj.rotation = Vector3.ZERO if axis.y > 0 else Vector3(PI,0,0)
	else:
		var x = axis.cross(Vector3.FORWARD).normalized()
		if x.length_squared() < 0.01: x = Vector3.RIGHT
		var z = x.cross(axis).normalized()
		obj.basis = Basis(x,axis,z)
	return obj

static func ring(parent: Node3D, p: Vector3, r: float, width: float, color: Color, glow := 0.0) -> MeshInstance3D:
	var key = "ring"+str([r,width])
	if not meshes.has(key):
		var m = TorusMesh.new()
		m.inner_radius = maxf(0.01,r-width)
		m.outer_radius = r+width
		m.rings = 48
		m.ring_segments = 6
		meshes[key] = m
	return inst(parent, meshes[key], p, color, Vector3.ZERO, 0, glow)

# Flat-sided, faceted object: a convex silhouette extruded into a low-poly prism.
static func prism(parent: Node3D, p: Vector3, pts: PackedVector2Array, depth: float, color: Color, metal := 0.0, glow := 0.0) -> MeshInstance3D:
	var key = "prism" + str(pts) + str(depth)
	if not meshes.has(key):
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var count = pts.size()
		for i in range(1,count-1):
			for id in [0,i+1,i]:
				st.add_vertex(Vector3(pts[id].x,pts[id].y,depth/2))
			for id in [0,i,i+1]:
				st.add_vertex(Vector3(pts[id].x,pts[id].y,-depth/2))
		for i in range(count):
			var j = (i+1)%count
			var a = Vector3(pts[i].x,pts[i].y,-depth/2)
			var b = Vector3(pts[j].x,pts[j].y,-depth/2)
			var c = Vector3(pts[j].x,pts[j].y,depth/2)
			var d = Vector3(pts[i].x,pts[i].y,depth/2)
			for v in [a,b,c,a,c,d]: st.add_vertex(v)
		st.generate_normals()
		meshes[key] = st.commit()
	return inst(parent,meshes[key],p,color,Vector3.ZERO,metal,glow)

static func blade(parent: Node3D, kind: int, tier: int) -> void:
	var dark = Color("#263943")
	var gold = Color("#d2a269")
	var steel = Color("#b9d1cf") if tier == 0 else Color("#7be5e0") if tier == 1 else Color("#f8ba7b")
	var energy = Color("#41e1d3") if tier == 1 else Color("#ff9b49")
	link(parent,Vector3(0,-.17,0),Vector3(0,.18,0),.065,dark)
	sphere(parent,Vector3(0,-.20,0),Vector3(.10,.11,.10),gold,.55)
	if kind == 0:
		box(parent,Vector3(0,.22,0),Vector3(.55,.095,.16),gold,Vector3.ZERO,.65)
		prism(parent,Vector3(0,.24,0),PackedVector2Array([Vector2(-.135,0),Vector2(.135,0),Vector2(.12,.83),Vector2(0,1.03),Vector2(-.12,.83)]),.07,steel,.6, .18 if tier else 0.0)
		box(parent,Vector3(0,.64,.045),Vector3(.033,.70,.025),energy,Vector3.ZERO,.25,.75 if tier else .05)
	elif kind == 1:
		link(parent,Vector3(0,-.16,0),Vector3(0,.98,0),.06,dark)
		prism(parent,Vector3(.13,.74,0),PackedVector2Array([Vector2(-.15,-.13),Vector2(.25,-.23),Vector2(.48,-.06),Vector2(.48,.26),Vector2(.21,.38),Vector2(-.15,.16)]),.14,steel,.6,.15 if tier else 0.0)
		box(parent,Vector3(0,.76,0),Vector3(.22,.35,.18),gold,Vector3.ZERO,.55)
	else:
		link(parent,Vector3(0,-.22,0),Vector3(0,1.14,0),.06,dark)
		ring(parent,Vector3(0,1.12,0),.24,.032,gold,.1).rotation.x = PI/2
		cylinder(parent,Vector3(0,1.12,0),0,.17,.36,energy,6,Vector3.ZERO,.25,1.8)
		for i in range(3):
			var a = i*TAU/3
			link(parent,Vector3(cos(a)*.10,.85,sin(a)*.10),Vector3(cos(a)*.23,1.27,sin(a)*.23),.027,gold)
