extends Node3D
## Static scenery is batched by mesh, material and 32 m cell. Dynamic models
## use the same metre-based primitives but keep their transforms independent.

const UP = Vector3.UP
const BOX = 0
const TUBE = 1
const SPIRE = 2
const ROCK = 3
const TUFT = 4
const PLAIN = 0
const GROUND = 1
const BRICK = 2
const SHEET = 3
const STEEL = 4
const GRASS = 5

var rng = RandomNumberGenerator.new()
var primitives = []
var surfaces = []
var batches = {}
var foliage = []
var scenery = []
var paints = {}
var noise_texture
var grid = AStarGrid2D.new()
var buildings = []
var footprint = []
var obstacles = {}

func setup():
	var noise = FastNoiseLite.new()
	noise.frequency = .028
	noise.fractal_octaves = 6
	noise.fractal_gain = .59
	var img = noise.get_seamless_image(512,512)
	img.generate_mipmaps()
	noise_texture = ImageTexture.create_from_image(img)
	var tube = CylinderMesh.new()
	tube.radial_segments = 12
	tube.rings = 0
	tube.height = 1
	var spire = CylinderMesh.new()
	spire.radial_segments = 8
	spire.rings = 0
	spire.top_radius = .013
	spire.height = 1
	var rock = SphereMesh.new()
	rock.radial_segments = 7
	rock.rings = 3
	var blades = SurfaceTool.new()
	blades.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var s = Vector3(randf_range(-.42,.42),0,randf_range(-.42,.42))
		var w = Vector3.RIGHT.rotated(UP,randf()*TAU)*randf_range(.025,.065)
		blades.set_normal(UP)
		blades.add_vertex(s-w)
		blades.add_vertex(s+UP*randf_range(.45,1.05)+s*.6)
		blades.add_vertex(s+w)
	primitives = [BoxMesh.new(), tube, spire, rock, blades.commit()]
	for i in 6:
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://shaders/surface.gdshader")
		mat.set_shader_parameter("dirt",noise_texture)
		mat.set_shader_parameter("kind",i)
		surfaces.append(mat)
	grid.region = Rect2i(-59,-59,119,119)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()

func stamp(mesh_id, p, size, color, kind=PLAIN, rotation=Basis.IDENTITY):
	var key = Vector4i(mesh_id,kind,floori(p.x/32.),floori(p.z/32.))
	if not batches.has(key):
		batches[key] = []
	batches[key].append([Transform3D(rotation.scaled_local(size),p),Color(color)])

func box(x,y,z,w,h,d,c,kind=PLAIN,angle=0.0):
	stamp(BOX,Vector3(x,y,z),Vector3(w,h,d),c,kind,Basis(UP,angle))

func tube(x,y,z,r,h,c):
	stamp(TUBE,Vector3(x,y,z),Vector3(r*2,h,r*2),c)

func along(a,b):
	var y = (b-a).normalized()
	var x = y.cross(Vector3.FORWARD if abs(y.z)<.95 else Vector3.RIGHT).normalized()
	return Basis(x,y,x.cross(y))

func line(a,b,width,c,shape=BOX):
	stamp(shape,(a+b)*.5,Vector3(width,a.distance_to(b),width),c,PLAIN,along(a,b))

func flush():
	for key in batches:
		var items = batches[key]
		var mesh = MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.use_colors = true
		mesh.mesh = primitives[key.x]
		mesh.instance_count = items.size()
		for i in items.size():
			mesh.set_instance_transform(i,items[i][0])
			mesh.set_instance_color(i,items[i][1])
		var node = MultiMeshInstance3D.new()
		node.multimesh = mesh
		scenery.append(node)
		node.material_override = surfaces[key.y]
		if key.y == GRASS:
			foliage.append(node)
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end = 63
		add_child(node)
	batches.clear()

func solid(p,size,blocks_path=true):
	var body = StaticBody3D.new()
	var col = CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	col.shape.size = size
	body.add_child(col)
	body.position = p
	add_child(body)
	if blocks_path and p.y-size.y/2 < 1.75:
		var area = Rect2(Vector2(p.x-size.x*.5,p.z-size.z*.5), Vector2(size.x,size.z))
		footprint.append(area)
		# Nearby clearance queries (vegetation and spawn points) use margins up to 2.3 m.
		var bounds = area.grow(2.5)
		for i in range(floori(bounds.position.x/8),floori(bounds.end.x/8)+1):
			for j in range(floori(bounds.position.y/8),floori(bounds.end.y/8)+1):
				var cell = Vector2i(i,j)
				if not obstacles.has(cell):
					obstacles[cell] = []
				obstacles[cell].append(area)
		var rect = area.grow(.4)
		for x in range(ceili(rect.position.x),floori(rect.end.x)+1):
			for z in range(ceili(rect.position.y),floori(rect.end.y)+1):
				if grid.is_in_bounds(x,z):
					grid.set_point_solid(Vector2i(x,z))

func block(x,y,z,w,h,d,c,kind=PLAIN):
	box(x,y,z,w,h,d,c,kind)
	solid(Vector3(x,y,z),Vector3(w,h,d))

func paint(c,glow=false):
	var key = str(c)+str(glow)
	if not paints.has(key):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(c)
		mat.roughness = .74
		if glow:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paints[key] = mat
	return paints[key]

func part(parent,p,size,c,shape=BOX,rot=Vector3.ZERO,glow=false):
	var n = MeshInstance3D.new()
	n.mesh = primitives[shape]
	n.material_override = paint(c,glow)
	parent.add_child(n)
	n.transform = Transform3D(Basis.from_euler(rot).scaled_local(size),p)
	return n

func joint(parent,p):
	var node = Node3D.new()
	parent.add_child(node)
	node.position = p
	return node

func beam(parent,a,b,width,c,shape=BOX,glow=false):
	var n = part(parent,(a+b)*.5,Vector3(width,a.distance_to(b),width),c,shape,Vector3.ZERO,glow)
	n.basis = along(a,b).scaled_local(n.scale)
	return n

func sign_text(p,s,height,c,angle=0.0):
	var label = Label3D.new()
	label.text = s
	label.font = preload("res://assets/fonts/Anton-Regular.ttf")
	label.font_size = 100
	label.pixel_size = height*.01
	label.modulate = Color(c)
	label.outline_size = 0
	label.position = p
	label.rotation.y = angle
	label.shaded = true
	add_child(label)

func lamp(parent,p,c,r,power):
	var node = OmniLight3D.new()
	node.light_color = Color(c)
	node.light_energy = power
	node.omni_range = r
	parent.add_child(node)
	node.position = p
	return node
