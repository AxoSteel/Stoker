extends CharacterBody3D

var game
var hp
var gun
var actor
var legs
var elite
var cooldown = 1.0
var memory = 0.
var destination = Vector3.ZERO
var sight_timer = 0.
var patrol_time = 0.
var path = PackedVector2Array()
var phase = 0.
var sees = false
var flinch = 0.

func setup(owner_game,p,id,life):
	game = owner_game
	position = p
	gun = id
	elite = gun in ["r7","s12"]
	hp = life if life>0 else (118 if elite else 82)
	collision_layer = 2
	collision_mask = 7
	game.collider(self)
	var rig = game.models.human(self,false,elite)
	actor = rig[0]
	legs = rig[1]
	cooldown = randf_range(.8,1.5)
	sight_timer = randf_range(.02,.24)

func damage(points):
	hp -= points
	flinch = .16
	memory = 6.
	destination = game.player.position
	if hp<=0:
		collision_layer = 0
		game.defeated(self)

func tile(p):
	return Vector2i(clampi(roundi(p.x),-59,59),clampi(roundi(p.z),-59,59))

func closest(p):
	var cell = tile(p)
	var grid = game.zone.grid
	if not grid.is_point_solid(cell):
		return cell
	for x in range(-1,2):
		for z in range(-1,2):
			var q = cell+Vector2i(x,z)
			if grid.is_in_boundsv(q) and not grid.is_point_solid(q):
				return q
	return cell

func think(distance):
	var p = game.player.position
	var safe = game.at_camp()
	var eye = position+Vector3.UP*1.52
	var target = game.camera.global_position
	sees = not safe and distance<(38. if memory>0 else 26.) and game.ray(eye,target,1).is_empty()
	if sees:
		destination = p
		memory = 5.
	elif memory<=0 and (patrol_time<=0 or position.distance_to(destination)<1.3):
		patrol_time = randf_range(5.,10.)
		destination = game.spawn_point(position,12.)
	if safe:
		sees = false
		memory = 0.
		if game.in_sanctuary(destination,15.):
			destination = Vector3(0,0,20)
	if not sees or distance>15.:
		path = game.zone.grid.get_point_path(closest(position),closest(destination),true)
		if path.size()>1:
			path.remove_at(0)
	else:
		path.clear()

func tick(dt):
	var distance = game.player.position.distance_to(position)
	cooldown = maxf(0.,cooldown-dt)
	memory = maxf(0.,memory-dt)
	sight_timer -= dt
	patrol_time -= dt
	flinch = maxf(0.,flinch-dt)
	if sight_timer<=0.:
		think(distance)
		sight_timer = randf_range(.19,.34) if distance<40 else .95
	var goal = destination
	if not path.is_empty():
		goal = Vector3(path[0].x,position.y,path[0].y)
		if position.distance_to(goal)<.3:
			path.remove_at(0)
	var dir = (goal-position).slide(Vector3.UP).normalized()
	var walking = not path.is_empty() and (not sees or distance>15)
	if game.in_sanctuary(position+dir*.6,10.):
		walking = false
	var face = (game.player.position-position).slide(Vector3.UP) if sees else dir
	if face.length_squared()>.001:
		rotation.y = lerp_angle(rotation.y,atan2(-face.x,-face.z),minf(dt*8,1.))
	velocity = dir*(2.62 if memory>0 else 1.18) if walking else Vector3.ZERO
	velocity.y = -2.
	move_and_slide()
	if walking:
		phase += dt*(10 if memory>0 else 6)
	else:
		phase = 0.
	legs[0].rotation.x = sin(phase)*.36
	legs[1].rotation.x = -sin(phase)*.36
	actor.rotation.x = flinch
	if sees and not game.at_camp() and cooldown<=0 and flinch<=0.:
		var from = position+Vector3.UP*1.41
		var point = game.camera.global_position-Vector3.UP*.28
		if not game.ray(from,point,1).is_empty():
			return
		cooldown = randf_range(.96,1.66)
		var accuracy = clampf(.85-distance*.021,.22,.77)
		var hit = randf() < accuracy
		if not hit:
			point += Vector3(randf_range(-1.,1.),randf_range(.6,1.4),randf_range(-1.,1.))
		game.tracer(from-global_basis.z*.78,point)
		game.sound("shot",-11,game.pack.GUNS[gun].pitch,from)
		if hit:
			game.take_hit(randf_range(8.,13.)*(1.3 if elite else 1.),position)
