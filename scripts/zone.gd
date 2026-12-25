extends "res://scripts/geometry.gd"

const IRON = "343733"
const RUST = "85472e"
const AMBER = "e9ad45"
const CEMENT = "938d78"
const OLIVE = "505549"
const WHITE = "d1c9a9"
const HALLS = [
	[-18,23,"01","WARSZTAT"], [24,19,"02","POMPOWNIA"],
	[-39,-13,"03","KOTŁOWNIA"], [16,-19,"04","TURBINOWNIA"],
	[-13,-42,"05","LABORATORIUM"], [41,-42,"06","CHŁODNIA"],
	[44,-8,"07","MAGAZYN"], [-42,37,"08","STACJA"]
]
const CAMP = Vector3(3.2,0,42)
var sun = DirectionalLight3D.new()
var fire_light
var flames = []
var birds = []

func build():
	rng.seed = 9452
	setup()
	light_and_sky()
	box(0,-.17,0,420,.34,420,"777364",GROUND)
	solid(Vector3(0,-.17,0),Vector3(134,.34,134),false)
	for h in HALLS:
		hall(h[0],h[1],h[2],h[3])
	perimeter()
	landmarks()
	yard()
	camp()
	vegetation()
	flush()

func light_and_sky():
	var sky_mat = ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("clouds",noise_texture)
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.sky.process_mode = Sky.PROCESS_MODE_REALTIME
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c4d2d7")
	env.ambient_light_energy = .54
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true
	env.fog_light_color = Color("bdbaa2")
	env.fog_density = .0098
	env.fog_sky_affect = .06
	env.fog_sun_scatter = .076
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	sun.light_color = Color("ffdaaa")
	sun.light_energy = 1.43
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 88
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = .04
	add_child(sun)
	sun.look_at(Vector3(-.39,-.32,1))
	for i in 12:
		var bird = joint(self,Vector3(0,0,0))
		for s in [-1,1]:
			beam(bird,Vector3.ZERO,Vector3(s*.4,.13,0),.075,"191c1b")
			beam(bird,Vector3(s*.4,.13,0),Vector3(s*.73,.07,.07),.054,"191c1b")
		birds.append(bird)

func animate(t):
	fire_light.light_energy = 3.2 + sin(t*23.)*.31 + sin(t*9.)*.45
	for i in flames.size():
		flames[i].scale.y = .4+.19*sin(t*10.+i*42.)+.12*cos(t*13.+i)
		flames[i].rotation.z = .28*sin(t*7.+i)
	for i in birds.size():
		var a = t*.12+i*.32
		birds[i].position = Vector3(16+sin(a)*(9.+i),15.+i*.58+sin(t+i)*.45,-23+cos(a)*12.)
		birds[i].rotation = Vector3(.05,sin(a),.28*sin(t*1.7+i))

func hall(x,z,num,title):
	var brick = int(num)%2 == 1
	var high = 6.7 if brick else 4.7
	var material = BRICK if brick else PLAIN
	var wall = "935d43" if brick else "9d9985"
	buildings.append(Rect2(x-8,z-6,16,12))
	box(x,.011,z,16,.022,12,"69665c")
	for s in [-1,1]:
		var f = z+s*6
		block(x, (high+2.9)*.5, f,16,high-2.9,.34,wall,material)
		block(x+s*8,high*.5,z,.35,high,12.3,wall,material)
		for side in [-1,1]:
			var mid = x+side*4.85
			block(mid,.5,f,6.3,1,.34,wall,material)
			for offset in [-2.56,2.56]:
				block(mid+offset,1.95,f,1.18,1.9,.34,wall,material)
			box(mid,1,f,4.1,.14,.53,CEMENT)
			for k in range(-2,3):
				box(mid+k*.97,1.96,f,.07,1.94,.11,IRON)
			box(mid,2.35,f,4,.065,.09,IRON)
			box(mid,.23,f,6.3,.46,.39,"58574c")
			box(x+side*1.68,1.45,f,.18,2.9,.48,IRON)
			box(x+side*7.85,high*.5,f,.52,high,.55,CEMENT)
		box(x,high-.35,f,16,.18,.51,CEMENT)
		box(x,2.94,f,3.8,.24,.63,IRON)
		box(x,3.13,f+s*.62,4.4,.11,1.55,"5c625b",SHEET)
		if brick:
			for u in [-5,5]:
				box(x+u,4.76,f+s*.19,4.1,1.56,.075,"303737")
				for k in 6:
					box(x+u-2.+k*.8,4.76,f+s*.24,.06,1.57,.08,IRON)
				box(x+u,4.76,f+s*.24,4.15,.06,.085,IRON)
		for k in [-4,0,4]:
			box(x+8*s,high*.5,z+k,.55,high,.45,CEMENT)
		# Interior steel shelves and a divider leave two paths around cover.
		var a = x+7*s
		for j in 4:
			box(a,.32+j*.58,z,1.05,.08,4.3,"464940")
		for off in [-2.,2.]:
			box(a,.98,z+off,.12,2.1,.13,IRON)
		solid(Vector3(a,1,z),Vector3(1.05,2,4.3))
		for j in 3:
			box(a,.58+j*.58,z+rng.randf_range(-1.5,1.5),.67,.43,.72,OLIVE)
		box(x+s*5.2,high-.48,z, .22,.16,11.9,IRON)
		line(Vector3(x+s*7,high+.35,z+5.85),Vector3(x+s*7,.1,z+5.85),.18,RUST,TUBE)
	machinery(x,z,int(num),high)
	for i in range(-1,2):
		box(x+5.9,.44,z+2+i*.57,.53,.82,.52,"5c4931")
	block(x,high+.08,z,16.9,.22,12.9,"383e3c",SHEET)
	for i in 4:
		box(x,high+.32,z-5.8+i*3.86,16.4,.34,.15,IRON)
	# Rooftop ventilation, rusted stacks and stencil lettering.
	tube(x-5,high+.94,z-3,.42,2.1,IRON)
	tube(x-5,high+2.,z-3,.62,.15,"61655c")
	box(x,3.79,z+6.21,6.2,.92,.1,"28312f")
	sign_text(Vector3(x,3.8,z+6.28),num+"   /   "+title,.58,"e1d7b4")
	sign_text(Vector3(x+8.22,2.7,z+2.1),num,2.42,WHITE,PI/2)
	sign_text(Vector3(x-8.22,2.7,z-2.1),num,2.42,WHITE,-PI/2)
	if int(num)%2 == 0:
		for i in 8:
			box(x+4+i*.44,high+.74,z-2,.36,1.28,2.5,"626860",SHEET)
	lamps(x,z,high)

func lamps(x,z,h):
	for s in [-1,1]:
		line(Vector3(x,snappedf(h,.1),z+s*3.),Vector3(x,3.,z+s*3.),.04,IRON)
		box(x,3.05,z+s*3,1.7,.14,.38,IRON)
		part(self,Vector3(x,2.96,z+s*3),Vector3(1.54,.06,.31),"ffe0a2",BOX,Vector3.ZERO,true)
	lamp(self,Vector3(x,2.58,z+2),"ffd091",6.,1.4)

func pallet(x,z):
	block(x,.76,z,2.2,1.52,1.84,"705741")
	for i in 7:
		box(x,.12+i*.22,z,2.25,.195,1.9,"876846")
	for s in [-1,1]:
		box(x+s*.87,.77,z,.11,1.58,1.96,"514538")
		line(Vector3(x-.94,.1,z+s*.968),Vector3(x+.94,1.38,z+s*.968),.14,"94724c")

func perimeter():
	for s in [-1,1]:
		block(s*61,1.4,0,.4,2.8,122,"75776a")
		block(0,1.4,s*61,122,2.8,.4,"75776a")
		for i in range(-60,61,5):
			box(i,1.7,s*61,.23,3.4,.5,IRON)
			box(s*61,1.7,i,.5,3.4,.23,IRON)
		for h in [3.,3.3]:
			box(s*61,h,0,.025,.025,122,IRON)
			box(0,h,s*61,122,.025,.025,IRON)
	for i in 56:
		var p = Vector3(0,0,rng.randf_range(112,155)).rotated(UP,i*2.39)
		stamp(ROCK,p,Vector3(82,rng.randf_range(15,62),73),"4c554d")

func cooling_tower(x,z,height):
	# A hollow hyperboloid assembled from sloping concrete panels.
	var steps = 32
	for i in steps:
		var dir = Vector3.FORWARD.rotated(UP,i*TAU/steps)
		var prev = Vector3(x,0,z)+dir*19
		for j in range(1,13):
			var t = j/12.
			var r = 11.+15*pow(t-.76,2)
			var next = Vector3(x,t*height,z)+dir*r
			var tangent = dir.cross(UP)
			var axis = (next-prev).normalized()
			var basis = Basis(tangent,axis,tangent.cross(axis))
			stamp(BOX,(prev+next)*.5,Vector3((r+1.)*.202,next.distance_to(prev)+.13,.53),"898878" if j<12 else "774e3b",PLAIN,basis)
			prev = next
		line(prev,prev+UP*.45,.68,IRON)
	tube(x,height,z,11.98,.65,"514c43")

func pylon(x,z,h):
	var p = Vector3(x,0,z)
	for i in 4:
		var d = Vector3(1,0,1).rotated(UP,PI*.5*i)
		var e = d.rotated(UP,PI*.5)
		for j in 7:
			var r = 2.45-j*.29
			var a = p+UP*h*j/7.
			var b = a+UP*h/7.
			line(a+d*r,b+d*(r-.29),.18,IRON)
			line(a+d*r,b+e*(r-.29),.085,IRON)
			line(a+e*r,b+d*(r-.29),.085,IRON)
			line(a+d*r,a+e*r,.1,IRON)
	for i in 3:
		var y = h-i*3.65
		box(x,y,z,11,.17,.22,IRON)
		for s in [-1,1]:
			line(Vector3(x,y-2,z),Vector3(x+s*5.4,y,z),.14,IRON)
			tube(x+s*5.2,y-.5,z,.16,1.05,"252926")
	if abs(x)<60 and abs(z)<60:
		solid(p+UP*1.5,Vector3(4.5,3,4.5))

func cable(a,b,sag):
	var prev = a
	for i in range(1,15):
		var t = i/14.
		var pt = a.lerp(b,t)-UP*(t*(1.-t)*4.*sag)
		line(prev,pt,.04,"272721")
		prev = pt

func landmarks():
	cooling_tower(18,-86,54.)
	cooling_tower(-49,-99,44.)
	cooling_tower(97,39,42.)
	for x in [-9,-3,54,-69]:
		var h = rng.randf_range(40.,61.)
		var z = -73 if x>-60 else 9
		tube(x,h*.5,z,1.94,h,"99836c")
		for i in 5:
			tube(x,h-1.6-i*5.45,z,1.99,2.84,"914634")
		tube(x,h,z,2.11,.48,IRON)
	for z in [-78,-25,28,81]:
		pylon(-30,z,26.)
		if z>-78:
			for i in 3:
				for side in [-1,1]:
					var a = Vector3(-30+side*5.2,25.-i*3.65,z)
					cable(a,a-Vector3(0,0,53),3.5)
	for i in range(-3,4):
		var z = i*17.
		var x = -5.3
		tube(x,3.7,z,.14,7.4,"544736")
		solid(Vector3(x,3.7,z),Vector3(.3,7.4,.3))
		box(x,6.88,z,2.8,.14,.13,IRON)
		for k in [-1,0,1]:
			tube(x+k*1.14,7.04,z,.08,.28,"302f28")
			if i<3:
				cable(Vector3(x+k*1.14,7.15,z),Vector3(x+k*1.14,7.15,z+17),1.2)
		line(Vector3(x,5.25,z),Vector3(x+1.84,6.2,z),.085,IRON)
		box(x+1.84,6.2,z,.94,.18,.34,IRON)
		part(self,Vector3(x+1.84,6.09,z),Vector3(.76,.05,.27),"ffde95",BOX,Vector3.ZERO,true)
	for z in [-31,8]:
		for x in range(-56,57,14):
			for s in [-1,1]:
				var px = x+6*s
				box(px,2.62,z,.23,5.24,.32,IRON)
				solid(Vector3(px,2.62,z),Vector3(.26,5.24,.3))
				line(Vector3(px,3.56,z),Vector3(px+s,5.,z),.16,IRON)
		box(0,5,z,124,.2,1.45,IRON)
		for side in [-1,1]:
			line(Vector3(-62,5.57,z+side*.37),Vector3(62,5.57,z+side*.37),.68,RUST,TUBE)
			for i in range(-60,61,5):
				line(Vector3(i-.08,5.57,z+side*.37),Vector3(i+.08,5.57,z+side*.37),.83,"56473b",TUBE)

func truck(x,z):
	solid(Vector3(x,1.12,z),Vector3(2.46,2.24,5.83))
	box(x,.73,z,2.45,.52,5.8,IRON)
	box(x,1.37,z+1.65,2.36,.98,2.45,"777047",SHEET)
	box(x,2.69,z+1.,2.46,.14,1.69,OLIVE)
	box(x,2.21,z+1.,2.16,.83,1.42,"222e2b")
	box(x,1.84,z-1.22,2.45,1.92,3.54,"615e45",SHEET)
	for j in 5:
		box(x,1.96,z-2.85+j*.82,2.53,1.82,.094,"3c4035")
	for s in [-1,1]:
		for t in [-.74,.74]:
			box(x+s*1.14,2.19,z+1+t,.14,.95,.1,"6e6945")
		for t in [-2.31,-1.23,1.92]:
			line(Vector3(x+s*1.01,.54,z+t),Vector3(x+s*1.42,.54,z+t),1.08,"21221e",TUBE)
			line(Vector3(x+s*1.39,.54,z+t),Vector3(x+s*1.46,.54,z+t),.6,"655439",TUBE)
		line(Vector3(x+s*.88,1.37,z+2.81),Vector3(x+s*.88,1.37,z+2.96),.34,"c2b588",TUBE)
	box(x,1.38,z+2.9,1.19,.66,.06,"242724")
	for i in 7:
		box(x-.54+i*.18,1.38,z+2.94,.054,.66,.05,"554b37")
	box(x,.82,z+2.93,2.69,.2,.17,"4f3c30")

func yard():
	for p in [Vector3(1.95,0,16),Vector3(-17,0,-8),Vector3(32,0,-25),Vector3(-43,0,5),Vector3(4,0,-48)]:
		truck(p.x,p.z)
	for p in [Vector3(-9,0,12),Vector3(-10,0,-21),Vector3(31,0,32),Vector3(7,0,-37),Vector3(-48,0,-46),Vector3(14,0,5)]:
		for i in 3:
			var x = p.x+i*2.7
			if i==2:
				pallet(x,p.z)
			else:
				block(x,1.47,p.z,2.65,2.94,5.25,RUST if i==0 else OLIVE,SHEET)
				for s in [-1,1]:
					box(x+s*.73,1.47,p.z+2.66,.08,2.86,.11,IRON)
					box(x+s*1.3,1.47,p.z+2.66,.1,2.96,.14,IRON)
	for p in [Vector3(1,0,30),Vector3(-3,0,29),Vector3(-2,0,-9),Vector3(2,0,-23),Vector3(-24,0,2),Vector3(23,0,2),Vector3(6,0,24),Vector3(-2,0,-52)]:
		block(p.x,.49,p.z,2.84,.98,.46,CEMENT)
		box(p.x,.16,p.z,2.98,.32,.82,"827f72")
		for i in 6:
			stamp(BOX,p+Vector3(i*.44-1.12,.64,.24),Vector3(.23,.66,.018),IRON if i%2 else "cf9539",PLAIN,Basis(Vector3.FORWARD,.36))
	for i in 14:
		var x = -51.+i*8
		var z = 52. if i%2==0 else -54.
		for k in 3:
			var b = x+k*.75
			tube(b,.54,z,.35,1.08,OLIVE if k%2 else RUST)
			for y in [.18,.87]:
				tube(b,y,z,.37,.056,IRON)
		solid(Vector3(x+.75,.54,z),Vector3(2.23,1.08,.7))
	for side in [-1,1]:
		block(side*5.,2.6,34,.48,5.2,.54,"534d40")
		line(Vector3(side*5.,3.45,34),Vector3(side*3.4,5.1,34),.2,IRON)
	box(0,5.55,34,11.4,1.26,.4,"333b37",SHEET)
	box(0,4.92,34,11.72,.13,.71,IRON)
	sign_text(Vector3(0,5.57,34.24),"K O M B I N A T    /    1 7",.83,"efdda9")
	for x in [-4.78,4.78]:
		box(x,5.55,34.24,.6,.92,.05,AMBER)

func camp():
	for s in [-1,1]:
		for k in [39.6,44.4]:
			block(5.3+s*3.,1.62,k,.19,3.24,.17,IRON)
	box(5.3,3.26,42,6.6,.19,5.43,"4c5045",SHEET)
	block(8.27,1.5,42,.16,3.,4.85,OLIVE,SHEET)
	block(5.28,1.5,39.6,5.94,3.,.16,OLIVE,SHEET)
	box(5.24,2.52,39.74,4.86,.73,.11,IRON)
	sign_text(Vector3(5.24,2.52,39.82),"SKUP   /   ZAOPATRZENIE",.43,AMBER)
	pallet(6.9,41.2)
	block(3.2,.45,42.96,2.04,.9,.65,"695136")
	box(3.2,.92,42.96,2.22,.13,.79,OLIVE)
	part(self,Vector3(3.86,1.21,43),Vector3(.19,.46,.19),"ffe39a",TUBE,Vector3.ZERO,true)
	lamp(self,Vector3(3.86,1.49,43),"ffb243",3.,2.8)
	var p = Vector3(-3,0,42)
	tube(p.x,.41,p.z,.45,.82,RUST)
	solid(p+UP*.45,Vector3(.9,.9,.9))
	for y in [.14,.58,.81]:
		tube(p.x,y,p.z,.466,.044,IRON)
	for i in 32:
		var a = p+Vector3(.33-i*.008,.87,0).rotated(UP,i*2.39)
		var hue = ["e6661c","ff9228","ffb935","ffdf64","fff2a1"][i%5]
		flames.append(part(self,a,Vector3(.128,.56,.14),hue,SPIRE,Vector3.ZERO,true))
	fire_light = lamp(self,p+UP*1.29,"ff8833",6.,3.2)

func free_patch(x,z,margin):
	for a in obstacles.get(Vector2i(floori(x/8),floori(z/8)),[]):
		if a.grow(margin).has_point(Vector2(x,z)):
			return false
	for a in buildings:
		if a.grow(margin).has_point(Vector2(x,z)):
			return false
	return true

func vegetation():
	for i in 690:
		var x = rng.randf_range(-103,103)
		var z = rng.randf_range(-103,103)
		if abs(x)<7 or abs(z)<6 or not free_patch(x,z,2.3):
			continue
		var h = rng.randf_range(5.5,15)
		if abs(x)<60 and abs(z)<60:
			solid(Vector3(x,h*.5,z),Vector3(.53,h,.53))
		var p = Vector3(x,0,z)
		if i%4==0:
			var tip = p+Vector3(rng.randf_range(-1.,1.),h*.74,0.)
			line(p,tip,.25,"4b4739",TUBE)
			for j in 8:
				var a = p.lerp(tip,.33+j*.078)
				var b = a+Vector3(rng.randf_range(.8,2.5),1.1,0).rotated(UP,j*2.39)
				line(a,b,.096,"423e35")
				line(b,b+(b-a)*.53+UP*.9,.054,"423e35")
				line(b,b+(b-a).rotated(UP,.8)*.51,.045,"423e35")
		else:
			tube(x,h*.35,z,.26,h*.71,"473d31")
			for j in 6:
				var w = h*(.42-j*.05)
				var a = p+UP*h*(.37+j*.102)
				var size = Vector3(w,h*.35,w)
				stamp(SPIRE,a,size,["303d34","394637","414b36","48513e"][i%4],PLAIN,Basis(UP,float(j)))
				for k in 3:
					var v = Vector3(w*.32,0,0).rotated(UP,j*2.4+k*2.1)
					stamp(SPIRE,a+v-UP*h*.092,size*.49,"36422f",PLAIN,Basis(v.normalized().cross(UP),.77))
	for i in 13000:
		var x = rng.randf_range(-65,65)
		var z = rng.randf_range(-65,65)
		if min(abs(x),abs(z))<rng.randf_range(2.9,5.3) or not free_patch(x,z,.1):
			continue
		var size = rng.randf_range(.29,1.29)
		if i%15==0:
			stamp(ROCK,Vector3(x,0,z),Vector3(size,size*.45,size*.84),"646051")
		else:
			var col = ["98854a","756c3e","a59661","6d723d","696236"][i%5]
			stamp(TUFT,Vector3(x,0,z),Vector3(size,size*.65,size),col,GRASS,Basis(UP,x))
	for i in 2100:
		var p = Vector3(rng.randf_range(-60,60),.008,rng.randf_range(-60,60))
		var s = rng.randf_range(.035,.22)
		stamp(ROCK,p,Vector3(s,.32*s,s*.78),"554f42")

func machinery(x,z,index,high):
	# A clear central aisle always connects the two entrances.
	var accent = ["b48741","657e75","a45639","b08d54","649794","7b9291","81634c","a68740"][index-1]
	for s in [-1,1]:
		box(x+7.8*s,2.65,z,.08,.28,11.94,accent)
		box(x+7.8*s,2.34,z,.08,.052,11.94,accent)
		for j in [-1,1]:
			box(x+4.8*j,.68,z+5.8*s,6.1,.19,.07,accent)
		box(x+4.55*s,3.54,z-5.8,4.7,.74,.08,accent)
		sign_text(Vector3(x+4.55*s,3.54,z-5.734),"HALA   /   0"+str(index),.46,"eddfc1")
	for i in 5:
		box(x-2.45,.031,z+4.-i*1.94,.085,.014,1.38,"c19e54")
		box(x+2.45,.031,z+4.-i*1.94,.085,.014,1.38,"c19e54")
	if index in [1,7,8]:
		block(x-3.1,1.25,z-.15,3.95,2.5,.28,"696e63",SHEET)
		pallet(x+3.3,z+1.6)
		if index==7:
			pallet(x-4.,z-2.6)
			pallet(x+3.,z-.42)
		else:
			workbench(x-3.45,z+.59,accent)
	elif index in [3,6]:
		for i in 3:
			var a = x-4.1+i*3.85
			if i==1:
				continue
			var b = z+(1.45 if i==2 else -.7)
			tube(a,1.66,b,1.26,3.32,accent)
			for height in [.16,1.92,3.2]:
				tube(a,height,b,1.31,.125,IRON)
			tube(a,high*.5,b,.25,high,IRON)
			solid(Vector3(a,1.66,b),Vector3(2.42,3.32,2.42))
			sign_text(Vector3(a,1.3,b+1.27),"P–"+str(i+1),.6,WHITE)
		workbench(x-3.45,z-3.83,accent)
	elif index in [2,4]:
		for i in 2:
			var a = x-3.52+i*7.26
			var b = z-.5+i*2.2
			block(a,.39,b,3.48,.76,2.15,"55574f")
			line(Vector3(a-1.42,1.47,b),Vector3(a+1.39,1.47,b),1.69,accent,TUBE)
			for j in 9:
				var p = Vector3(a-1.46+j*.33,1.47,b)
				line(p,p+Vector3.RIGHT*.09,1.78,"4a534f",TUBE)
			solid(Vector3(a,1.47,b),Vector3(2.84,1.6,1.57))
			tube(a-1.,high*.5,b,.21,high,RUST)
			tube(a-1.,2.72,b,.29,.12,IRON)
			var screen = Vector3(a,1.35,b+.9)
			box(screen.x,screen.y,screen.z,1.24,.63,.18,IRON)
			for k in 6:
				part(self,screen+Vector3(-.49+k*.19,.14,.103),Vector3(.09,.06,.02),"f1ba6a" if k<2 else "87dfbf",BOX,Vector3.ZERO,true)
			sign_text(screen+Vector3(0,-.083,.112),"TURBO   0"+str(i+1),.16,WHITE)
	else:
		workbench(x-3.6,z+.74,accent)
		workbench(x+3.54,z+1.3,accent)
		for i in 4:
			var a = x-5.96+i*1.02
			block(a,1.27,z-3.8,.93,2.53,1.19,IRON,SHEET)
			for n in 10:
				box(a,.32+n*.198,z-3.17,.82,.16,.052,"434c48")
				part(self,Vector3(a-.32,.32+n*.198,z-3.13),Vector3(.045,.044,.024),"ff824a" if n%3==0 else "76ceb3",BOX,Vector3.ZERO,true)

func workbench(x,z,c):
	block(x,.49,z,3.17,.97,1.08,c,SHEET)
	box(x,1.,z,3.33,.12,1.12,IRON)
	for i in 2:
		var a = x-.79+i*1.58
		box(a,1.45,z-.14,.98,.79,.64,"868574")
		box(a,1.45,z+.2,.82,.67,.06,IRON)
		part(self,Vector3(a,1.45,z+.238),Vector3(.73,.55,.02),"31554c",BOX,Vector3.ZERO,true)
		for k in 4:
			part(self,Vector3(a-.12,1.61-k*.073,z+.253),Vector3(.36-k*.074,.027,.02),"84cf98",BOX,Vector3.ZERO,true)
		box(a,1.11,z+.38,.85,.1,.29,"646252")
		box(a,.57,z+.55,1.31,.55,.06,"464b44")
		box(a,.71,z+.59,.33,.06,.06,IRON)
