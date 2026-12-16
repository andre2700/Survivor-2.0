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

# Hand-shaped armor & organic meshes. Cache topology across all instanced actors.
static func poly(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(Vector2(p[0],p[1]))
	return out

static func plate(parent:Node3D,p:Vector3,points:Array,depth:float,color:Color,metal:=.45,bevel:=.16,ridge:=.04) -> MeshInstance3D:
	var pts=poly(points)
	if Geometry2D.is_polygon_clockwise(pts):
		pts.reverse()
	var key="plate"+str(pts)+str([depth,bevel,ridge])
	if not meshes.has(key):
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var center=Vector2.ZERO
		for v in pts: center+=v
		center/=float(pts.size())
		var outer:Array[Vector3]=[]
		var inner:Array[Vector3]=[]
		var back:Array[Vector3]=[]
		for v in pts:
			var iv=v.lerp(center,bevel)
			outer.append(Vector3(v.x,v.y,depth*.08))
			inner.append(Vector3(iv.x,iv.y,depth*.5))
			back.append(Vector3(iv.x,iv.y,-depth*.5))
		for i in range(pts.size()):
			var j=(i+1)%pts.size()
			# Beveled front, back, and raised forged central ridge.
			for v in [outer[i],inner[i],inner[j],outer[i],inner[j],outer[j],
					inner[i],Vector3(center.x,center.y,depth*.5+ridge),inner[j],
					back[i],outer[i],outer[j],back[i],outer[j],back[j],
					back[i],back[j],Vector3(center.x,center.y,-depth*.5)]:
				st.add_vertex(v)
		st.generate_normals()
		meshes[key]=st.commit()
	return inst(parent,meshes[key],p,color,Vector3.ZERO,metal)

static func loft(parent:Node3D,p:Vector3,profiles:Array,color:Color,metal:=0.,sides:=12,glow:=0.) -> MeshInstance3D:
	var key="loft"+str([profiles,sides])
	if not meshes.has(key):
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rings:Array=[]
		for pr in profiles:
			var ring_points:Array[Vector3]=[]
			for i in range(sides):
				var a=TAU*i/float(sides)
				ring_points.append(Vector3(cos(a)*pr[1]+(pr[4] if pr.size()>4 else 0.),pr[0],sin(a)*pr[2]+pr[3]))
			rings.append(ring_points)
		st.set_smooth_group(0)
		for k in range(rings.size()-1):
			for i in range(sides):
				var j=(i+1)%sides
				for v in [rings[k][i],rings[k][j],rings[k+1][j],rings[k][i],rings[k+1][j],rings[k+1][i]]:
					st.add_vertex(v)
		for i in range(1,sides-1):
			for v in [rings[0][0],rings[0][i+1],rings[0][i],rings[-1][0],rings[-1][i],rings[-1][i+1]]:
				st.add_vertex(v)
		st.generate_normals()
		meshes[key]=st.commit()
	return inst(parent,meshes[key],p,color,Vector3.ZERO,metal,glow)

static func horn(parent:Node3D,points:Array,radius:float,color:Color,metal:=0.) -> void:
	# Organic curved taper, not a single cone.
	var n=points.size()
	for i in range(n-1):
		var a:Vector3=points[i]
		var b:Vector3=points[i+1]
		var r=radius*(1.-float(i)/float(n))
		var rr=radius*(1.-float(i+1)/float(n)) if i<n-2 else .004
		link(parent,a,b,r,color,rr,metal)

static func cloth(parent:Node3D,p:Vector3,width:float,length:float,color:Color,flare:=.6,folds:=4.) -> MeshInstance3D:
	var key="cloth"+str([width,length,flare,folds])
	if not meshes.has(key):
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rows:Array=[]
		for i in range(11):
			var t=i/10.
			var row:Array[Vector3]=[]
			for j in range(17):
				var u=j/16.*2.-1.
				var bottom=pow(t,5.)*(.045*cos(u*19.)+.04*absf(u))
				row.append(Vector3(u*width*(1.+flare*t),-length*t+bottom,-.09*t-.13*t*t+.035*sin(u*PI*folds+t*.7)*(.5+t)))
			rows.append(row)
		for i in range(10):
			for j in range(16):
				var a:Vector3=rows[i][j];var b:Vector3=rows[i][j+1]
				var c:Vector3=rows[i+1][j+1];var d:Vector3=rows[i+1][j]
				for v in [a,b,c,a,c,d]:st.add_vertex(v)
		st.generate_normals()
		meshes[key]=st.commit()
	var obj=inst(parent,meshes[key],p,color)
	var material:StandardMaterial3D=obj.material_override.duplicate()
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	obj.material_override=material
	return obj

static func edge_path(parent:Node3D,points:Array,r:float,c:Color,metal:=.45,glow:=0.) -> void:
	for i in range(points.size()-1):link(parent,points[i],points[i+1],r,c,r,metal,glow)

static var batch_mats:Dictionary={}
static var combined_meshes:Dictionary={}
# Convert static decorations into a few colored meshes per animated joint.
# Opaque materials remain separated by finish; no transparent/texture shader is merged.
static func batch_parts(node:Node3D,recursive:=true) -> void:
	var buckets:Dictionary={}
	var originals:Array[MeshInstance3D]=[]
	var signatures:Dictionary={}
	for child in node.get_children():
		if child is MeshInstance3D:
			var m=child.material_override
			if not m is StandardMaterial3D or m.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED or m.cull_mode==BaseMaterial3D.CULL_DISABLED or m.emission_enabled or m.albedo_texture!=null:continue
			if not child.mesh or child.mesh.get_surface_count()==0:continue
			var key="metal" if m.metallic>.18 else "matte"
			if child.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:key+="_no_shadow"
			if not buckets.has(key):
				signatures[key]=""
				var arrays=[]
				arrays.resize(Mesh.ARRAY_MAX)
				arrays[Mesh.ARRAY_VERTEX]=PackedVector3Array()
				arrays[Mesh.ARRAY_NORMAL]=PackedVector3Array()
				arrays[Mesh.ARRAY_COLOR]=PackedColorArray()
				arrays[Mesh.ARRAY_INDEX]=PackedInt32Array()
				buckets[key]=arrays
			var dest=buckets[key]
			var tr:Transform3D=child.transform
			signatures[key]+=str(child.mesh.get_instance_id())+str(tr)+str(m.albedo_color)+";"
			var normal_basis=tr.basis.inverse().transposed()
			for si in range(child.mesh.get_surface_count()):
				var arr=child.mesh.surface_get_arrays(si)
				var verts:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
				var norms:PackedVector3Array=arr[Mesh.ARRAY_NORMAL]
				var offset:int=dest[Mesh.ARRAY_VERTEX].size()
				for j in range(verts.size()):
					dest[Mesh.ARRAY_VERTEX].append(tr*verts[j])
					dest[Mesh.ARRAY_NORMAL].append((normal_basis*norms[j]).normalized() if norms.size()>j else Vector3.UP)
					var vtx=verts[j]
					var nrm=norms[j] if norms.size()>j else Vector3.UP
					var shade=clampf(.87+.13*nrm.y+.055*sin(vtx.x*14.+vtx.y*9.+vtx.z*11.),.60,1.)
					dest[Mesh.ARRAY_COLOR].append(m.albedo_color.darkened(1.-shade))
				if arr[Mesh.ARRAY_INDEX]!=null:
					for j in arr[Mesh.ARRAY_INDEX]:dest[Mesh.ARRAY_INDEX].append(offset+j)
				else:
					for j in range(verts.size()):dest[Mesh.ARRAY_INDEX].append(offset+j)
			buckets[key]=dest
			originals.append(child)
		elif recursive and child is Node3D:batch_parts(child,true)
	for child in originals:
		node.remove_child(child)
		child.queue_free()
	for key in buckets:
		var arr=buckets[key]
		if arr[Mesh.ARRAY_VERTEX].is_empty():continue
		var cache_key=key+str(signatures[key].hash())
		var mesh:ArrayMesh
		if combined_meshes.has(cache_key):mesh=combined_meshes[cache_key]
		else:
			mesh=ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
			combined_meshes[cache_key]=mesh
		if not batch_mats.has(key):
			var m=StandardMaterial3D.new()
			m.vertex_color_use_as_albedo=true
			m.vertex_color_is_srgb=true
			m.metallic=.48 if key.begins_with("metal") else 0.
			m.roughness=.46 if key.begins_with("metal") else .86
			batch_mats[key]=m
		var obj=MeshInstance3D.new()
		obj.mesh=mesh
		obj.material_override=batch_mats[key]
		if key.ends_with("_no_shadow"):obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(obj)

static var glow_mesh:QuadMesh
static var glow_shader:Shader
static func halo(parent:Node3D,p:Vector3,size:float,color:Color) -> MeshInstance3D:
	if not glow_shader:
		glow_shader=Shader.new()
		glow_shader.code="""shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec4 tint: source_color;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0].xyz),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1].xyz),INV_VIEW_MATRIX[2]*length(MODEL_MATRIX[2].xyz),MODEL_MATRIX[3]);}
void fragment(){float d=length(UV-.5)*2.; float a=pow(max(0.,1.-d),2.7); ALBEDO=tint.rgb; ALPHA=tint.a*a;}
"""
		glow_mesh=QuadMesh.new()
		glow_mesh.size=Vector2.ONE
	var m=ShaderMaterial.new()
	m.shader=glow_shader
	m.set_shader_parameter("tint",color)
	var o=MeshInstance3D.new()
	o.mesh=glow_mesh
	o.material_override=m
	o.scale=Vector3.ONE*size
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(o)
	o.position=p
	return o
