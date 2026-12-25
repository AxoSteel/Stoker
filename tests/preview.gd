extends SceneTree
## Capture the real renderer and compare the amount of geometry in two presets.
var game
var output
var failed = false

func _initialize():
	seed(417)
	output = OS.get_environment("STOKER_CAPTURES")
	if not output:
		output = ProjectSettings.globalize_path("user://captures")
	DirAccess.make_dir_recursive_absolute(output)
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	run.call_deferred()

func capture(label):
	await process_frame
	await RenderingServer.frame_post_draw
	var filename = output.path_join(label+".png")
	if root.get_texture().get_image().save_png(filename)!=OK:
		failed = true
	var faces = root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
	print(label,"  primitives ",faces,"  ",filename)
	return faces

func run():
	await physics_frame
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	await capture("menu")
	game.start()
	await physics_frame
	await physics_frame
	game.set_physics_process(false)
	game.quality = 2
	game.shadows = true
	game.resolution = 1.
	game.apply_options(false)
	await capture("setup")
	var high = await capture("fps")
	game.quality = 0
	game.shadows = false
	game.resolution = .6
	game.apply_options(false)
	await capture("setup")
	var low = await capture("low")
	if low>=high or game.zone.sun.shadow_enabled:
		push_error("Quality setting has not reduced geometry")
		failed = true
	for view in ["settings","trade","map","bag"]:
		game.screen(view)
		await capture(view)
	# Exercise the active hitbox, including centering of the inventory panel.
	var event = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = game.ui.size*.5-Vector2(575,323)+Vector2(390,146)
	game._input(event)
	if game.pack.equipped!="p9":
		push_error("Inventory click failed")
		failed = true
	game.quality = 1
	game.shadows = true
	game.resolution = 1.
	game.apply_options(false)
	game.screen("play")
	game.pose(0.,0.)
	await capture("pistol")
	game.player.position = Vector3(15,.02,-14)
	game.player.rotation.y = -.37
	game.equip("k4")
	game.pose(0.,0.)
	game.shot_time = 0.
	await capture("hall")
	game.aim = 1.
	game.pose(0.,0.)
	await capture("sights")
	game.pack.add("r7",1)
	game.equip("r7")
	game.pose(0.,0.)
	await capture("scope")
	game.exit_game(1 if failed else 0)
