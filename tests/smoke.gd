extends SceneTree
## Integration checks against the actual collision space, inventory and save format.
const PATH = "user://test-wyprawa.sav"
var game
var failed = 0
var checks = 0

func _initialize():
	seed(417)
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	run.call_deferred()

func check(ok,label):
	checks += 1
	if not ok:
		failed += 1
		push_error("FAIL  "+label)

func visit(position):
	game.player.position = position
	game.player.velocity = Vector3.ZERO
	game.nearby()
	game.interact()

func run():
	await physics_frame
	check(game.mode=="menu","menu")
	game.key(KEY_ENTER)
	await physics_frame
	await physics_frame
	var pack = game.pack
	check(game.enemies.size()>=14 and game.enemies.size()<=18,"patrol count")
	check(game.at_camp() and game.health==100,"safe start")
	check(game.caches.size()==15,"initial loot count")
	var found = {}
	for c in game.caches:
		var tile = Vector2i(roundi(c.pos.x),roundi(c.pos.z))
		var route = game.zone.grid.get_id_path(Vector2i(0,45),tile)
		check(route.size()>0,"walkable route to "+c.title)
		for id in c.items:
			found[id] = true
	for id in ["s12","r7","p12","pm"]:
		check(found.has(id),"obtainable "+id)
	var p = game.player
	var initial = p.position
	var event = InputEventKey.new()
	event.keycode = KEY_W
	event.pressed = true
	Input.parse_input_event(event)
	for i in 12:
		await physics_frame
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame
	check(p.position.z<initial.z-.2,"movement")
	game.key(KEY_TAB)
	check(game.mode=="bag","open inventory")
	game.key(KEY_TAB)
	game.key(KEY_M)
	check(game.mode=="map","open map")
	game.key(KEY_ESCAPE)
	visit(Vector3(-2,.04,40))
	check(game.mode=="loot","loot prompt")
	game.key(KEY_E)
	check(pack.count("kit")==3 and game.mode=="play","take all")
	visit(Vector3(3.2,.04,43.85))
	check(game.mode=="trade","merchant")
	pack.buy("kit")
	check(pack.count("kit")==4 and pack.cash==160,"purchase")
	pack.sell("kit",1)
	check(pack.count("kit")==3 and pack.cash==195,"sale")
	pack.buy("r7")
	check(pack.cash==195 and not pack.count("r7"),"insufficient funds")
	check(not pack.add("kit",300),"weight limit")
	game.key(KEY_ESCAPE)
	game.health = 35
	game.key(KEY_H)
	check(game.health==80 and pack.count("kit")==2,"medkit")
	for e in game.enemies:
		e.free()
	game.enemies.clear()
	# The same wall must block enemy vision and bullets.
	var blocker = game.ray(Vector3(-27,1.4,23),Vector3(-23,1.4,23),1)
	check(not blocker.is_empty(),"wall collision")
	var enemy = game.spawn_enemy(Vector3(0,.04,21),"pm")
	p.position = Vector3(0,.04,26)
	await physics_frame
	enemy.think(5.)
	check(enemy.sees,"enemy vision")
	var old_hp = game.health
	for i in 8:
		enemy.cooldown = 0.
		enemy.tick(.016)
		if game.health<old_hp:
			break
	check(game.health<old_hp,"enemy damage")
	game.aim = 1.
	game.camera.rotation = Vector3.ZERO
	p.rotation = Vector3.ZERO
	for i in 4:
		if game.enemies.is_empty():
			break
		game.shot_time = 0.
		game.camera.rotation = Vector3.ZERO
		p.rotation = Vector3.ZERO
		game.fire()
	check(game.kills==1 and game.enemies.is_empty(),"aim and defeat bandit")
	check(game.caches.back().kind=="body" and game.caches.back().items.has("pm"),"gun from defeated bandit")
	visit(Vector3(0,.04,22))
	game.key(KEY_E)
	check(pack.count("pm")==1,"collect bandit gun")
	game.key(KEY_4)
	check(pack.equipped=="pm","equip on hotkey")
	game.begin_reload()
	check(game.reload_time>0,"timed reload")
	game.reload_time = .005
	await physics_frame
	await physics_frame
	check(pack.loaded.pm==32,"load magazine")
	for id in pack.GUNS:
		if not pack.count(id):
			pack.add(id,1)
		game.equip(id)
		pack.add(pack.info(id).ammo,10)
		pack.refill()
		check(pack.loaded[id]>0,"reload "+id)
		var before = pack.loaded[id]
		game.shot_time = 0.
		game.fire()
		check(pack.loaded[id]==before-1,"shoot "+id)
	game.equip("k4")
	game.drop_item("r7")
	check(pack.count("r7")==0 and game.caches.back().items.has("r7"),"drop equipment")
	for c in game.caches.duplicate():
		if c.kind=="artifact" and pack.artifacts()<3:
			visit(c.pos+Vector3.BACK)
	check(pack.artifacts()==3 and pack.charm=="ember","collect artifacts")
	game.use("ice")
	check(pack.charm=="ice","activate artifact")
	old_hp = game.health
	game.take_hit(10,p.position)
	check(is_equal_approx(game.health,old_hp-7.),"damage resistance")
	check(not pack.sell("ice",1).begins_with("Sprzedano"),"protect quest")
	var n = game.caches.size()
	game.spawn_enemy(Vector3(0,.04,-6),"r7",80)
	check(game.save_game(PATH),"save")
	game.start()
	check(game.pack.artifacts()==0,"restart")
	check(game.load_game(PATH),"load")
	pack = game.pack
	check(pack.artifacts()==3 and pack.charm=="ice" and game.kills==1,"restore player")
	check(game.enemies.size()==1 and game.caches.size()==n,"restore world")
	visit(Vector3(3.2,.04,43.85))
	var cash = pack.cash
	game.finish_contract()
	check(pack.won and pack.artifacts()==0 and game.mode=="won","contract fulfilled")
	game.finish_contract()
	check(pack.cash==cash+1200,"no duplicate reward")
	game.key(KEY_ESCAPE)
	game.take_hit(999,p.position)
	check(game.mode=="dead","death")
	game.key(KEY_ENTER)
	check(game.health==100 and game.mode=="play","new expedition")
	game.quality = 0
	game.shadows = false
	game.resolution = .6
	game.apply_options(false)
	check(not game.zone.sun.shadow_enabled and is_equal_approx(root.scaling_3d_scale,.6),"low quality")
	check(game.zone.foliage[0].multimesh.visible_instance_count < game.zone.foliage[0].multimesh.instance_count,"reduced grass")
	print("%d checks, %d failed" % [checks,failed])
	quit(1 if failed>0 else 0)
