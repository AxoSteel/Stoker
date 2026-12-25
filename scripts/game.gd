extends Node3D
const Pack = preload("res://scripts/pack.gd")
const Raider = preload("res://scripts/raider.gd")
const Models = preload("res://scripts/models.gd")
const UI = preload("res://scripts/hud.gd")
const SFX = {
	"step":preload("res://assets/sfx/step.wav"),
	"reload":preload("res://assets/sfx/reload.wav"),
	"shot":preload("res://assets/sfx/shot.wav")
}
const SAVE_PATH = "user://wyprawa.sav"
const OPTIONS = "user://ustawienia.cfg"
const START = Vector3(0,.04,45)
const GRAPHICS = ["NISKA","ŚREDNIA","WYSOKA"]
var zone = preload("res://scripts/zone.gd").new()
var pack = Pack.new()
var models = Models.new(zone)
var player = CharacterBody3D.new()
var camera = Camera3D.new()
var torch = SpotLight3D.new()
var ui = UI.new()
var session = Node3D.new()
var mode = "menu"
var previous = "menu"
var enemies = []
var caches = []
var current = {}
var focus = {}
var health = 100.
var stamina = 100.
var exhausted = false
var kills = 0
var time = 0.
var elapsed = 0.
var aim = 0.
var trigger = false
var pressed_shot = false
var zoom = false
var shot_time = 0.
var reload_time = 0.
var recoil = 0.
var gait = 0.
var last_step = 0.
var running = false
var last_hit = 0.
var hitmark = 0.
var damage_angle = 0.
var pain = 0.
var weapon
var flash
var muzzle_light
var hazard = 0.
var radiation = 0.
var message = ""
var message_time = 0.
var quality = 1
var resolution = .85
var sensitivity = 1.
var volume = .7
var shadows = true
var settings = ConfigFile.new()
var quitting = false

func _ready():
	get_tree().auto_accept_quit = false
	add_child(zone)
	zone.build()
	add_child(session)
	add_child(player)
	player.collision_layer = 4
	player.collision_mask = 3
	collider(player)
	player.add_child(camera)
	camera.near = .016
	camera.far = 230.
	camera.add_child(torch)
	torch.light_color = Color("fff3dc")
	torch.light_energy = 4.
	torch.spot_range = 23
	torch.spot_angle = 28
	torch.visible = false
	muzzle_light = zone.lamp(camera,Vector3(.14,-.12,-.55),"ffab49",3.1,0.)
	var trader = models.human(zone,true)[0]
	trader.position = zone.CAMP
	trader.rotation.y = PI
	zone.solid(zone.CAMP+Vector3.UP*.85,Vector3(.59,1.7,.58))
	player.position = Vector3(-1.3,1.88,27)
	camera.rotation = Vector3(.09,.18,0)
	camera.fov = 63.
	var ambient = AudioStreamPlayer.new()
	ambient.stream = preload("res://assets/sfx/wind.ogg")
	ambient.volume_db = -12
	add_child(ambient)
	if DisplayServer.get_name()!="headless":
		ambient.play()
	settings.load(OPTIONS)
	quality = clampi(settings.get_value("video","preset",1),0,2)
	resolution = clampf(settings.get_value("video","scale",.85),.5,1.)
	shadows = settings.get_value("video","shadows",true)
	if "--low" in OS.get_cmdline_user_args():
		quality = 0
		resolution = .6
		shadows = false
	sensitivity = clampf(settings.get_value("controls","mouse",1.),.25,2.5)
	volume = clampf(settings.get_value("controls","volume",.7),0.,1.)
	if settings.get_value("video","fullscreen",false):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	apply_options(false)
	var layer = CanvasLayer.new()
	add_child(layer)
	ui.game = self
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func apply_options(save=true):
	zone.sun.shadow_enabled = shadows
	zone.sun.directional_shadow_max_distance = [29,52,88][quality]
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_4X][quality]
	get_viewport().scaling_3d_scale = resolution
	for item in zone.foliage:
		item.multimesh.visible_instance_count = int(item.multimesh.instance_count*[.15,.57,1.][quality])
		item.visibility_range_end = [22.,42.,68.][quality]
	for item in zone.scenery:
		if item.multimesh.mesh==zone.primitives[zone.SPIRE]:
			item.visibility_range_end = [62.,99.,0.][quality]
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(volume,.00001)))
	if save:
		settings.set_value("video","preset",quality)
		settings.set_value("video","scale",resolution)
		settings.set_value("video","shadows",shadows)
		settings.set_value("video","fullscreen",fullscreen())
		settings.set_value("controls","volume",volume)
		settings.set_value("controls","mouse",sensitivity)
		settings.save(OPTIONS)

func fullscreen():
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]

func option(action,step):
	match action:
		"quality":
			quality = posmod(quality+step,3)
			resolution = [.6,.85,1.][quality]
			shadows = quality>0
		"scale": resolution = clampf(resolution+step*.05,.5,1.)
		"shadows": shadows = not shadows
		"fullscreen": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen() else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"sensitivity": sensitivity = clampf(sensitivity+step*.125,.25,2.5)
		"volume": volume = clampf(volume+step*.1,0.,1.)
	apply_options()

func collider(node):
	var shape = CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = .34
	shape.shape.height = 1.84
	shape.position.y = .92
	node.add_child(shape)

func sound(key,db,pitch,point=null):
	if DisplayServer.get_name()=="headless":
		return
	var s
	if point==null:
		s = AudioStreamPlayer.new()
		add_child(s)
	else:
		s = AudioStreamPlayer3D.new()
		session.add_child(s)
		s.position = point
		s.unit_size = 9
	s.stream = SFX[key]
	s.pitch_scale = pitch*randf_range(.96,1.04)
	s.volume_db = db
	s.finished.connect(s.queue_free)
	s.play()

func notify(text):
	message = text
	message_time = 2.4

func screen(next):
	trigger = false
	pressed_shot = false
	zoom = false
	mode = next
	if next=="play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.actions.clear()

func start(saved={}):
	session.free()
	session = Node3D.new()
	add_child(session)
	enemies.clear()
	caches.clear()
	current = {}
	focus = {}
	pack = Pack.new()
	health = 100.
	stamina = 100.
	kills = 0
	elapsed = 0.
	player.position = START
	player.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	camera.position = Vector3.UP*1.63
	camera.rotation = Vector3.ZERO
	camera.fov = 70.
	torch.visible = false
	exhausted = false
	hazard = 0.
	radiation = 0.
	shot_time = 0.
	reload_time = 0.
	last_hit = 0.
	hitmark = 0.
	pain = 0.
	recoil = 0.
	aim = 0.
	message_time = 0.
	muzzle_light.light_energy = 0.
	if saved.is_empty():
		populate()
	else:
		for key in ["bag","loaded","equipped","cash","charm","won"]:
			pack.set(key,saved[key])
		health = saved.health
		stamina = saved.stamina
		kills = saved.kills
		elapsed = saved.elapsed
		player.position = saved.pos
		player.rotation.y = saved.yaw
		camera.rotation.x = saved.pitch
		for e in saved.enemies:
			spawn_enemy(e.pos,e.gun,e.hp)
		for c in saved.caches:
			cache(c.pos,c.title,c.items,c.kind)
	equip(pack.equipped,false)
	screen("play")
	pose(0.,0.)

func populate():
	var rewards = ["pm","p12","r7","s12","r7","k4","s12","pm"]
	for i in zone.HALLS.size():
		var h = zone.HALLS[i]
		var pos = Vector3(h[0],.04,h[1])
		var id = rewards[i]
		var contents = {"kit":1,"wire":randi_range(1,2)}
		contents[id] = 1
		contents[pack.GUNS[id].ammo] = pack.GUNS[id].cap+randi_range(2,9)
		if randf()<.45:
			contents.chip = 1
		cache(pos+Vector3(-5.,0,3.8),"Skrytka   /   "+h[3],contents)
		if i<6:
			var stone = pack.RELICS[i%3]
			cache(pos+Vector3(4.6,0,-3.3),pack.info(stone).name,{stone:1},"artifact")
		if i in [2,3,4,5,6]:
			spawn_enemy(pos+Vector3(1.6,0,-2.8),id)
	cache(Vector3(-2.,.03,39.),"Porzucone zapasy",{"nine":14,"kit":1,"rifle":10})
	for i in randi_range(9,13):
		spawn_enemy(spawn_point(),pack.GUNS.keys().pick_random())

func spawn_point(origin=Vector3.ZERO,radius=57.):
	for i in 55:
		var p = origin+Vector3(randf_range(-radius,radius),0,randf_range(-radius,radius))
		p.y = .04
		if abs(p.x)>58 or abs(p.z)>58 or in_sanctuary(p,17.) or not zone.free_patch(p.x,p.z,.8):
			continue
		var valid = true
		for e in enemies:
			if p.distance_to(e.position)<3.:
				valid = false
				break
		if valid:
			return p
	return Vector3(0,.04,21) if origin==Vector3.ZERO else origin

func spawn_enemy(p,id,life=-1):
	var e = Raider.new()
	session.add_child(e)
	e.setup(self,p,id,life)
	enemies.append(e)
	return e

func cache(p,title,items,kind="chest"):
	var node = zone.joint(session,p)
	var stone = null
	if kind=="artifact":
		stone = models.artifact(node,pack.info(items.keys()[0]).color)
	elif kind=="body":
		var body = models.human(node)[0]
		body.rotation.x = -PI*.5
		body.position = Vector3(0,.32,.71)
		zone.part(node,Vector3(0,.55,.23),Vector3(.23,.044,.086),"eeb054",0,Vector3.ZERO,true)
	else:
		models.cache(node)
	caches.append({"node":node,"pos":p,"title":title,"kind":kind,"items":items,"stone":stone})

func defeated(enemy):
	var id = enemy.gun
	var items = {id:1}
	items[pack.GUNS[id].ammo] = randi_range(5,pack.GUNS[id].cap+5)
	if randf()<.45:
		items.kit = 1
	if randf()<.35:
		items.chip = 1
	cache(enemy.position,"Plecak szabrownika",items,"body")
	enemies.erase(enemy)
	enemy.queue_free()
	kills += 1
	notify("Cel zneutralizowany")

func save_game(path=SAVE_PATH):
	var save = {
		"version":1,"pos":player.position,"yaw":player.rotation.y,"pitch":camera.rotation.x,
		"health":health,"stamina":stamina,"kills":kills,"elapsed":elapsed,
		"enemies":[],"caches":[]
	}
	for key in ["bag","loaded","equipped","cash","charm","won"]:
		save[key] = pack.get(key)
	for e in enemies:
		save.enemies.append({"pos":e.position,"gun":e.gun,"hp":e.hp})
	for c in caches:
		save.caches.append({"pos":c.pos,"title":c.title,"kind":c.kind,"items":c.items})
	var out = FileAccess.open(path+".tmp",FileAccess.WRITE)
	if out:
		out.store_var(save)
		out.flush()
		if out.get_error()==OK:
			out.close()
			if DirAccess.rename_absolute(path+".tmp",path)==OK:
				notify("Zapisano wyprawę")
				return true
	notify("Błąd zapisu")
	return false

func load_game(path=SAVE_PATH):
	if FileAccess.file_exists(path):
		var file = FileAccess.open(path,FileAccess.READ)
		var data = file.get_var() if file else null
		if data is Dictionary and data.get("version")==1 and data.has_all(["pos","health","enemies","caches","bag","equipped","loaded","yaw","pitch","won","charm","cash","stamina","elapsed","kills"]):
			start(data)
			notify("Wczytano wyprawę")
			return true
	notify("Brak prawidłowego zapisu")
	return false

func in_sanctuary(p,r):
	return p.distance_to(START)<r

func at_camp():
	return in_sanctuary(player.position,9.)

func ray(a,b,mask):
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,mask))

func nearby():
	var best = 2.5
	focus = {}
	for c in caches:
		var distance = player.position.distance_to(c.pos)
		if distance<best and ray(camera.global_position,c.pos+Vector3.UP*.52,1).is_empty():
			focus = c
			best = distance
	if not focus and player.position.distance_to(zone.CAMP)<2.78:
		focus = {"kind":"merchant","title":"Handel   /   Borys"}

func interact():
	if not focus:
		return
	if focus.kind=="merchant":
		screen("trade")
	elif focus.kind=="artifact":
		current = focus
		take(current.items.keys()[0])
	else:
		current = focus
		screen("loot")

func take(id):
	if not current or not id in current.items:
		return
	var qty = current.items[id]
	if not pack.add(id,qty):
		notify("Brak miejsca w plecaku")
		return
	if id in Pack.RELICS and not pack.charm:
		pack.charm = id
	sound("reload",-11,1.7)
	notify("Zabrano  /  %s × %d" % [pack.info(id).name,qty])
	current.items.erase(id)
	if current.items.is_empty():
		current.node.queue_free()
		caches.erase(current)
		focus = {}
		current = {}
		screen("play")

func use(id):
	if id in Pack.GUNS:
		equip(id)
	elif id in Pack.RELICS:
		pack.charm = "" if pack.charm==id else id
	elif id=="kit":
		if health>=100.:
			notify("Pełne zdrowie")
		elif pack.remove("kit",1):
			health = minf(health+45.,100.)
			notify("Użyto apteczki")
			sound("reload",-9,.8)
		else:
			notify("Brak apteczek")

func drop_item(id):
	var qty = mini(pack.count(id),pack.info(id).get("unit",1))
	if not pack.remove(id,qty):
		notify("Najpierw wybierz inną broń")
		return
	cache(player.position,"Zostawiony sprzęt",{id:qty})
	notify("Odłożono  /  "+pack.info(id).name)

func finish_contract():
	if pack.finish():
		screen("won")

func equip(id,play_sound=true):
	if pack.count(id)<=0 or not id in Pack.GUNS:
		return
	pack.equipped = id
	reload_time = 0.
	trigger = false
	pressed_shot = false
	if weapon:
		weapon.free()
	var rig = models.weapon(camera,id)
	weapon = rig[0]
	flash = rig[1]
	if play_sound:
		shot_time = .24
		sound("reload",-11,1.51)

func cycle(step):
	var ids = Pack.GUNS.keys()
	var i = ids.find(pack.equipped)
	for j in ids.size():
		i = posmod(i+step,ids.size())
		if pack.count(ids[i]):
			equip(ids[i])
			break

func begin_reload():
	var w = Pack.GUNS[pack.equipped]
	if reload_time>0 or pack.loaded[pack.equipped]>=w.cap:
		return
	if pack.count(w.ammo)<=0:
		notify("Brak amunicji  /  "+pack.info(w.ammo).name)
		return
	reload_time = w.reload
	sound("reload",-5,.98)

func fire():
	if shot_time>0 or reload_time>0:
		return
	var id = pack.equipped
	if not pack.loaded[id]:
		trigger = false
		begin_reload()
		return
	var w = Pack.GUNS[id]
	shot_time = w.delay
	pack.loaded[id] -= 1
	sound("shot",-5,w.pitch)
	var from = camera.global_position
	for i in (8 if id=="s12" else 1):
		var dir = -camera.global_basis.z
		var deviation = w.spread*(1.-aim*(.32 if id=="s12" else .93))
		var jitter = Vector2.RIGHT.rotated(randf()*TAU)*sqrt(randf())*deviation
		dir += camera.global_basis.x*jitter.x+camera.global_basis.y*jitter.y
		var hit = ray(from,from+dir*134.,3)
		if hit:
			var target = hit.collider
			if target is Raider and target.hp>0:
				var head = hit.position.y-target.position.y>1.49
				target.damage(w.hit*(2 if head else 1))
				hitmark = .17
			elif not target is Raider:
				var mark = zone.part(session,hit.position,Vector3.ONE*.069,"3d372c",zone.ROCK)
				get_tree().create_timer(4.).timeout.connect(mark.queue_free)
		if i==0:
			tracer(flash.global_position,hit.position if hit else from+dir*55)
	for e in enemies:
		if e.position.distance_to(player.position)<33.:
			e.memory = 5.
			e.destination = player.position
	flash.visible = true
	muzzle_light.light_energy = 2.
	recoil = w.kick*(1.-aim*.45)
	camera.rotation.x = minf(1.48,camera.rotation.x+recoil)
	player.rotation.y += randf_range(-.31,.31)*recoil

func tracer(a,b):
	var streak = zone.beam(session,a,b,.012,"ffe999",zone.BOX,true)
	get_tree().create_timer(.048).timeout.connect(streak.queue_free)

func take_hit(points,source):
	if mode!="play":
		return
	health = maxf(0.,health-points*(.7 if pack.charm=="ice" else 1.))
	pain = .87
	last_hit = 4.
	var local = player.to_local(source)
	damage_angle = atan2(local.x,-local.z)
	if health<=0.:
		screen("dead")

func movement(dt):
	var input = Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized()
	if stamina>22:
		exhausted = false
	running = Input.is_key_pressed(KEY_SHIFT) and not exhausted and not zoom and input.length()>.1
	if running:
		stamina = maxf(0.,stamina-18.*dt)
		if stamina<=0:
			exhausted = true
	else:
		stamina = minf(100.,stamina+12.*dt)
	var speed = 7.3 if running else (2.27 if zoom else 4.35)
	if pack.charm=="spark":
		speed *= 1.25
	var dir = player.basis*Vector3(input.x,0,input.y)*speed
	player.velocity.x = move_toward(player.velocity.x,dir.x,dt*38)
	player.velocity.z = move_toward(player.velocity.z,dir.z,dt*38)
	player.velocity.y -= 20.*dt
	player.move_and_slide()
	var pace = player.get_real_velocity().slide(Vector3.UP).length()
	gait += pace*dt*1.72
	last_step -= pace*dt
	if pace>1 and last_step<=0 and player.is_on_floor():
		sound("step",-6 if running else -11,randf_range(.85,1.14))
		last_step = 2.25 if running else 1.81
	pose(dt,pace)

func pose(dt,pace):
	var id = pack.equipped
	aim = move_toward(aim,1. if zoom and reload_time<=0 else 0.,dt*6.4)
	camera.fov = lerpf(70.,25. if id=="r7" else 51.,aim)
	var bob = sin(gait)*.0019*pace
	camera.position.y = 1.63 + abs(bob)
	var reload_t = sin(PI*reload_time/Pack.GUNS[id].reload)
	var side = cos(gait*.5)*.0022*pace
	var pistol = id in ["p9","p12"]
	var home = Vector3(.169,-.167,-.402) if pistol else Vector3(.178,-.184,-.385)
	var sight = Vector3(0,-.068 if pistol else -.103,-.42)
	var dest = home.lerp(sight,aim)
	dest += Vector3(side,bob+sin(elapsed*2.35)*.002,0)*(1.-aim*.94)
	dest += Vector3(-reload_t*.036,-reload_t*.18,recoil*1.08)
	weapon.position = dest*.36
	weapon.rotation = Vector3(.084*(1.-aim)+recoil*1.8-.45*reload_t,.16*(1.-aim),-.06*(1.-aim)+reload_t*.85)
	weapon.scale = Vector3.ONE*.36
	weapon.visible = not (id=="r7" and aim>.89)
	flash.visible = shot_time>Pack.GUNS[id].delay-.045 and recoil>.001
	muzzle_light.light_energy = 1.92 if flash.visible else 0.

func update_hazards(dt):
	hazard = 0.
	for c in caches:
		if c.kind!="artifact":
			continue
		c.stone.rotation.y = elapsed*1.2
		c.stone.position.y = 1.+sin(elapsed*2.3+c.pos.z)*.13
		var distance = player.position.distance_to(c.pos)
		if distance<4.2:
			hazard = 1.-distance/5.
			radiation -= dt
			if radiation<=0.:
				take_hit(4.,c.pos)
				radiation = 1.

func _physics_process(dt):
	if mode!="play":
		return
	elapsed += dt
	last_hit -= dt
	pain = maxf(0.,pain-dt*1.6)
	hitmark = maxf(0.,hitmark-dt)
	shot_time = maxf(0.,shot_time-dt)
	recoil = move_toward(recoil,0.,dt*.29)
	if pack.charm=="ember" and last_hit<=0.:
		health = minf(100.,health+dt*1.5)
	if reload_time>0:
		reload_time = maxf(0.,reload_time-dt)
		if reload_time==0.:
			pack.refill()
			sound("reload",-9,1.62)
	movement(dt)
	if trigger or pressed_shot:
		pressed_shot = false
		fire()
		if not Pack.GUNS[pack.equipped].auto:
			trigger = false
	for e in enemies:
		e.tick(dt)
	update_hazards(dt)
	nearby()

func _process(dt):
	time += dt
	message_time -= dt
	if mode in ["menu","play"]:
		zone.animate(time)
	ui.queue_redraw()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and is_node_ready():
		screen("pause")
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		exit_game()

func exit_game(status=0):
	if quitting:
		return
	quitting = true
	set_physics_process(false)
	set_process_input(false)
	for s in find_children("*","AudioStreamPlayer",true,false)+find_children("*","AudioStreamPlayer3D",true,false):
		s.stop()
	# Let the mixer release its playback references before tearing down the scene.
	await get_tree().create_timer(.12).timeout
	get_tree().quit(status)

func _input(event):
	if event is InputEventMouseMotion and mode=="play":
		var factor = .00235*sensitivity*(1.-aim*(.69 if pack.equipped=="r7" else .38))
		player.rotate_y(-event.relative.x*factor)
		camera.rotation.x = clampf(camera.rotation.x-event.relative.y*factor,-1.47,1.47)
	elif event is InputEventMouseButton:
		if mode=="play":
			match event.button_index:
				MOUSE_BUTTON_LEFT:
					trigger = event.pressed
					if event.pressed:
						pressed_shot = true
				MOUSE_BUTTON_RIGHT: zoom = event.pressed
				MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
					if event.pressed:
						cycle(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
		elif event.pressed:
			ui.click(event)
	elif event is InputEventKey and event.pressed and not event.echo:
		key(event.keycode)

func key(code):
	if code==KEY_F11:
		option("fullscreen",1)
		return
	if mode=="settings" and code==KEY_ESCAPE:
		screen(previous)
	elif mode=="menu" and code==KEY_ENTER:
		start()
	elif mode=="dead" and code==KEY_ENTER:
		start()
	elif code==KEY_F9 and mode in ["pause","play","menu","dead"]:
		load_game()
	elif mode=="play":
		match code:
			KEY_ESCAPE: screen("pause")
			KEY_TAB,KEY_I: screen("bag")
			KEY_M: screen("map")
			KEY_F5: save_game()
			KEY_F: torch.visible = not torch.visible
			KEY_E: interact()
			KEY_R: begin_reload()
			KEY_H: use("kit")
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6:
				var id = Pack.GUNS.keys()[code-KEY_1]
				if pack.count(id):
					equip(id)
				else:
					notify("Brak broni  /  "+pack.info(id).name)
	elif mode=="loot" and code in [KEY_E,KEY_SPACE]:
		for id in current.items.keys():
			take(id)
	elif mode in ["pause","trade","bag","loot","map","won"] and code in [KEY_ESCAPE,KEY_TAB,KEY_I,KEY_M]:
		screen("play")
