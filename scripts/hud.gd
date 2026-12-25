extends Control

const HEAVY = preload("res://assets/fonts/Anton-Regular.ttf")
const FACE = preload("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
const MONO = preload("res://assets/fonts/IBMPlexMono-Medium.ttf")
const PAPER = Color("efecdc")
const INK = Color("141a19")
const GREY = Color("afb5a8")
const GOLD = Color("f5b451")
const SEA = Color("7cd8c2")
const RED = Color("ff7752")
const PANEL = Color("101715f7")
const LINE = Color("9ba78c42")
const TINT = Color("111613aa")
const KEYS = [
	["WASD","Ruch"],["SHIFT","Bieg"],["LPM  /  PPM","Strzał  /  Celowanie"],
	["R","Przeładuj"],["1–6  /  KÓŁKO","Zmień broń"],["E","Interakcja  /  Zabierz wszystko"],
	["TAB","Ekwipunek"],["M","Mapa"],["H  /  F","Apteczka  /  Latarka"],["F5  /  F9","Zapisz  /  Wczytaj"]
]

var game
var pack
var actions = []
var w
var h
var center
var mouse
var info = ""
var fade = GradientTexture2D.new()
var finish = ColorRect.new()

func _ready():
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([Color("090e0df7"),Color("0c100ed9"),Color("0c0f0d00")])
	fade.gradient.offsets = PackedFloat32Array([0.,.32,1.])
	finish.material = ShaderMaterial.new()
	finish.material.shader = preload("res://shaders/finish.gdshader")
	finish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(finish)
	finish.show_behind_parent = true
	finish.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func text(s,x,y,sz=20,col=PAPER,font=FACE,align=0,shadow=false):
	if align:
		x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x * align*.5
	var p = Vector2(round(x),round(y))
	if shadow:
		draw_string_outline(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,Color("11130fc0"))
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func mono(s,x,y,col=GREY,sz=14,align=0):
	text(s,x,y,sz,col,MONO,align)

func rect(x,y,a,b,c):
	draw_rect(Rect2(x,y,a,b),c)

func bar(x,y,a,frac,c,height=6):
	rect(x,y,a,height,LINE)
	rect(x,y,a*clampf(frac,0,1),height,c)

func active(r,action):
	actions.append([r,action])
	return r.has_point(mouse)

func button(s,x,y,a,callback,hot=false,b=44):
	var hover = active(Rect2(x,y,a,b),callback)
	rect(x,y,a,b,PAPER if hover else (GOLD if hot else Color("27302df1")))
	var c = INK if hover or hot else PAPER
	text(s,x+16,y+b*.5+7,21,c)
	text("›",x+a-23,y+b*.5+8,26,c)

func click(event):
	if event.button_index!=MOUSE_BUTTON_LEFT:
		return
	for entry in actions.duplicate():
		if entry[0].has_point(event.position):
			entry[1].call()
			return

func settings():
	game.previous = game.mode
	game.screen("settings")

func _draw():
	if not game:
		return
	pack = game.pack
	w = size.x
	h = size.y
	center = size*.5
	mouse = get_local_mouse_position()
	actions.clear()
	info = ""
	finish.material.set_shader_parameter("damage",game.pain if game.mode=="play" else 0.)
	match game.mode:
		"menu","pause","dead","won": main_menu()
		"play": hud()
		"settings": options()
		"map": map_view()
		"bag","trade","loot": inventory()
	if game.message_time>0 and game.mode!="menu":
		var y = h-148 if game.mode=="play" else h-42
		var length = MONO.get_string_size(game.message,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+42
		rect(center.x-length*.5,y-23,length,34,PANEL)
		mono(game.message,center.x,y,GOLD,15,1)

func logo(x,y):
	var pts = [Vector2(-6,-21),Vector2(-27,16),Vector2(-9,16)]
	for s in [-1,1]:
		for i in 2:
			draw_line(Vector2(x+s*pts[i].x,y+pts[i].y),Vector2(x+s*pts[i+1].x,y+pts[i+1].y),GOLD,3.8,true)
	draw_arc(Vector2(x,y),6,0,TAU,32,GOLD,3.5,true)
	draw_line(Vector2(x,y+6),Vector2(x,y+25),GOLD,4,true)

func main_menu():
	var mode = game.mode
	var x = 86
	var y = center.y-256
	if mode!="menu":
		rect(0,0,w,h,Color("080f0cd0"))
	draw_texture_rect(fade,Rect2(0,0,905,h),false)
	logo(x+26,y+9)
	mono("K O M B I N A T    /    1 7",x+72,y+14,GOLD,16)
	if mode=="menu":
		text("STOKER",x-3,y+169,147,PAPER,HEAVY)
		rect(x,y+199,38,3,GOLD)
		mono("STREFA PRZEMYSŁOWA",x+54,y+206,PAPER,14)
		text("Znajdź trzy artefakty w halach kombinatu.",x,y+259,24)
		text("Wróć z nimi do Borysa w obozie.",x,y+289,24)
	else:
		var title = {"pause":"PAUZA","dead":"POLEGŁEŚ","won":"ZLECENIE WYKONANE"}[mode]
		text(title,x,y+123,70,RED if mode=="dead" else PAPER,HEAVY)
		mono("CZAS   %02d:%02d     /     ZABICI   %02d" % [int(game.elapsed/60.),int(game.elapsed)%60,game.kills],x,y+176,PAPER,16)
		if mode=="won":
			text("Borys odebrał trzy artefakty. Otrzymujesz 1200 żetonów.",x,y+229,24,GOLD)
			text("Możesz dalej przeszukiwać kombinat.",x,y+264,24)
		else:
			controls(w-477,center.y-227)
	var by = y+(330 if mode=="menu" else (315 if mode=="won" else 215))
	var entries = []
	if mode in ["pause","won"]:
		entries.append(["WZNÓW GRĘ",game.screen.bind("play")])
		entries.append(["ZAPISZ WYPRAWĘ",game.save_game])
	if FileAccess.file_exists(game.SAVE_PATH):
		entries.append(["WCZYTAJ WYPRAWĘ",game.load_game])
	if mode!="won":
		entries.append(["NOWA WYPRAWA",game.start])
		entries.append(["USTAWIENIA",settings])
	entries.append(["WYJDŹ Z GRY",game.exit_game])
	for i in entries.size():
		button(entries[i][0],x,by+i*53,314,entries[i][1],i==0)
	if mode=="menu":
		mono("WERSJA  0.1.0",x,h-32,GREY,12)
		text("SEKTOR  17    /    05:40",w-56,h-34,14,PAPER,MONO,2,true)

func controls(x,y):
	mono("STEROWANIE",x,y,GOLD)
	for i in KEYS.size():
		rect(x,y+16+i*39,381,1,LINE)
		mono(KEYS[i][0],x,y+42+i*39,PAPER,15)
		text(KEYS[i][1],x+150,y+42+i*39,20,GREY)

func panel(title,width,height):
	rect(0,0,w,h,Color("080f0caa"))
	var corner = center-Vector2(width,height)*.5
	draw_set_transform(corner)
	mouse -= corner
	rect(0,0,width,height,PANEL)
	rect(0,0,75,4,GOLD)
	text(title,34,64,39,PAPER,HEAVY)
	rect(34,89,width-68,1,LINE)
	return corner

func end_panel(corner):
	draw_set_transform(Vector2(0,0))
	for a in actions:
		a[0].position += corner

func options():
	var origin = panel("USTAWIENIA",1090,586)
	var rows = [
		["Jakość grafiki",game.GRAPHICS[game.quality],"quality"],
		["Rozdzielczość 3D","%d%%" % roundi(game.resolution*100),"scale"],
		["Cienie","WŁ." if game.shadows else "WYŁ.","shadows"],
		["Pełny ekran","WŁ." if game.fullscreen() else "WYŁ.","fullscreen"],
		["Czułość myszy","%.2f" % game.sensitivity,"sensitivity"],
		["Głośność","%d%%" % roundi(game.volume*100),"volume"]
	]
	for i in rows.size():
		var y = 124+i*53
		text(rows[i][0],36,y+22,23)
		mono(rows[i][1],402,y+20,GOLD,16,1)
		for s in [-1,1]:
			var x = 383+s*112
			var hover = active(Rect2(x,y-6,38,38),game.option.bind(rows[i][2],s))
			rect(x,y-6,38,38,GOLD if hover else LINE)
			text("‹" if s<0 else "›",x+19,y+22,30,INK if hover else PAPER,FACE,1)
	mono("NISKA   /   mniej trawy, krótszy zasięg drzew",36,465,GREY,13)
	mono("Ustawienia zapisują się automatycznie.",36,488,GREY,13)
	button("WRÓĆ",36,514,216,game.screen.bind(game.previous),true)
	controls(649,130)
	end_panel(origin)

func hud():
	var p = game.player.position
	var id = pack.equipped
	var gun = pack.info(id)
	var cross = center
	if id=="r7" and game.aim>.89:
		var r = h*.43
		draw_arc(cross,r+w*.5,0,TAU,180,Color("080b0afe"),w,true)
		draw_arc(cross,r,0,TAU,144,INK,7,true)
		for s in [-1,1]:
			draw_line(cross+Vector2(s*6,0),cross+Vector2(s*r,0),INK,1.6)
			draw_line(cross+Vector2(0,s*6),cross+Vector2(0,s*r),INK,1.6)
		for i in range(-5,6):
			draw_line(cross+Vector2(-5,i*22),cross+Vector2(5,i*22),INK,2.)
	elif game.aim<.75:
		var spread = 6+game.recoil*143.
		for i in 4:
			var dir = Vector2(0,1).rotated(i*PI*.5)
			draw_line(cross+dir*spread,cross+dir*(spread+6),Color("151b17a9"),3.)
			draw_line(cross+dir*spread,cross+dir*(spread+6),PAPER,1.4)
	draw_circle(cross,2.1,RED if game.aim>.7 else PAPER)
	if game.hitmark>0:
		for i in 4:
			var dir = Vector2(1,1).rotated(i*PI*.5)
			draw_line(cross+dir*5,cross+dir*11,RED,2.)
	if game.pain>.12:
		var angle = game.damage_angle-PI/2
		draw_arc(cross,87,angle-.43,angle+.43,26,Color(1,.26,.12,game.pain),4,true)
	# Compass with ticks indexed by true bearing.
	var bearing = fposmod(-rad_to_deg(game.player.rotation.y),360.)
	for i in range(-6,7):
		var head = int(round(bearing/15.)+i)*15
		var x = center.x+(head-bearing)*2.34
		var primary = head%45==0
		if primary:
			var label = ["N","NE","E","SE","S","SW","W","NW"][posmod(head,360)/45]
			text(label,x,39,16,PAPER,MONO,1,true)
		else:
			rect(x,30,1,7,Color("eee9d9cc"))
	draw_colored_polygon([Vector2(center.x,43),Vector2(center.x-4,51),Vector2(center.x+4,51)],GOLD)
	var objective = "ZNAJDŹ ARTEFAKTY"
	if pack.won:
		objective = "SWOBODNA EKSPLORACJA"
	elif pack.artifacts()>=3:
		objective = "WRÓĆ DO BORYSA"
	else:
		objective += "   %d / 3" % pack.artifacts()
	rect(32,27,269,64,TINT)
	rect(32,27,3,64,GOLD)
	text(objective,49,54,20)
	mono("M  MAPA    /    TAB  PLECAK",49,78,GOLD,13)
	if game.at_camp():
		text("OBÓZ   /   BEZPIECZNIE",w-36,53,15,SEA,MONO,2,true)
	elif game.hazard>0:
		text("UWAGA    /    SKAŻENIE",w-36,53,16,RED,MONO,2,true)
	if game.focus:
		var s = game.focus.title.to_upper()
		if game.focus.kind=="artifact":
			s = "ZABIERZ ARTEFAKT   /   "+s
		var length = FACE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+89
		var x = center.x-length*.5
		rect(x,center.y+76,length,52,PANEL)
		rect(x+9,center.y+85,34,34,GOLD)
		text("E",x+26,center.y+110,22,INK,FACE,1)
		text(s,x+58,center.y+109,22)
	rect(32,h-103,253,73,PANEL)
	rect(46,h-78,20,6,RED)
	rect(53,h-85,6,20,RED)
	text(str(ceili(game.health)),75,h-63,30,PAPER,HEAVY)
	bar(132,h-84,132,game.health*.01,RED,8)
	bar(132,h-69,132,game.stamina*.01,SEA,5)
	mono("H   APTECZKA × %d" % pack.count("kit"),47,h-41,PAPER,13)
	if pack.charm:
		mono(pack.info(pack.charm).name.to_upper(),265,h-41,SEA,13,2)
	rect(w-281,h-103,249,73,PANEL)
	text(gun.name.to_upper(),w-264,h-71,23)
	mono(pack.info(gun.ammo).name,w-264,h-46,GREY,13)
	text("%02d" % pack.loaded[id],w-105,h-54,38,PAPER if pack.loaded[id]>0 else RED,HEAVY,2)
	mono("/ %d" % pack.count(gun.ammo),w-47,h-56,GREY,15,2)
	if game.reload_time>0.:
		bar(w-281,h-34,249,1.-game.reload_time/gun.reload,GOLD,4)
		text("PRZEŁADOWANIE",center.x,h-96,14,GOLD,MONO,1,true)
	elif not pack.loaded[id]:
		text("R   PRZEŁADUJ",center.x,h-96,16,GOLD,MONO,1,true)

func map_view():
	var origin = panel("MAPA   /   KOMBINAT 17",1000,620)
	var m = Vector2(274,348)
	var scale_m = 3.75
	rect(45,119,458,458,Color("27312b"))
	for i in range(-6,7):
		for dir in [Vector2(1,0),Vector2(0,1)]:
			var off = dir.rotated(PI*.5)*i*scale_m*10
			draw_line(m+off-dir*229,m+off+dir*229,LINE)
			if i==0:
				draw_line(m-dir*229,m+dir*229,LINE,21)
	for a in game.zone.footprint:
		if a.size.x>20 or a.size.y>20:
			continue
		draw_rect(Rect2(m+a.position*scale_m,a.size*scale_m),Color("747967"))
	for i in game.zone.HALLS.size():
		var v = game.zone.HALLS[i]
		var point = m+Vector2(v[0],v[1])*scale_m
		rect(point.x-30,point.y-23,60,46,INK)
		mono(v[2],point.x-4,point.y+6,PAPER,16,1)
		mono(v[2],566+(i%2)*190,309+floori(i/2.)*34,GOLD,15)
		text(v[3],599+(i%2)*190,309+floori(i/2.)*34,19)
	for c in game.caches:
		if c.kind=="artifact":
			dot(m+Vector2(c.pos.x,c.pos.z)*scale_m,SEA)
	var trader = game.zone.CAMP
	dot(m+Vector2(trader.x,trader.z)*scale_m,GOLD)
	var p = m+Vector2(game.player.position.x,game.player.position.z)*scale_m
	var d = Vector2(0,-1).rotated(-game.player.rotation.y)
	var side = d.rotated(PI*.5)
	draw_colored_polygon([p+d*12,p-d*7+side*7,p-d*4,p-d*7-side*7],PAPER)
	mono("ZLECENIE  /  BORYS",566,143,GOLD,16)
	text("Zabierz trzy dowolne artefakty i wróć",566,183,24)
	text("do stoiska w południowym obozie.",566,211,24)
	mono("WYKONANO" if pack.won else "ZEBRANO   %d / 3" % pack.artifacts(),566,247,SEA)
	dot(Vector2(575,458),SEA)
	mono("ARTEFAKT",596,463,PAPER)
	dot(Vector2(765,458),GOLD)
	mono("HANDLARZ",785,463,PAPER)
	mono("Skrzynie ze sprzętem są w każdej hali.",566,513)
	button("WRÓĆ",566,539,200,game.screen.bind("play"),true)
	end_panel(origin)

func dot(p,c):
	draw_colored_polygon([p+Vector2(0,-7),p+Vector2(6,0),p+Vector2(0,7),p-Vector2(6,0)],c)

func exchange(id,qty,buying):
	game.notify(pack.buy(id) if buying else pack.sell(id,qty))
	game.sound("reload",-14,1.78)

func row_button(x,y,title,action,width=83):
	var hover = active(Rect2(x,y,width,26),action)
	rect(x,y,width,26,GOLD if hover else LINE)
	mono(title,x+width*.5,y+18,INK if hover else PAPER,13,1)

func inventory():
	var trade = game.mode=="trade"
	var loot = game.mode=="loot"
	var title = "HANDEL   /   BORYS" if trade else ("PRZESZUKIWANIE" if loot else "EKWIPUNEK")
	var origin = panel(title,1150,646)
	mono("%.1f / %d KG" % [pack.mass(),pack.LIMIT],709,56,PAPER,16)
	mono("%d ŻET." % pack.cash,944,56,GOLD,16,2)
	row_button(983,38,"ESC   WRÓĆ",game.screen.bind("play"),132)
	mono("TWÓJ PLECAK",36,121,GOLD)
	mono("SPRZEDAJ" if trade else "AKCJE",554,121,GREY,13,2)
	var items = pack.ids()
	for i in items.size():
		var id = items[i]
		var y = 134+i*29
		var selected = id in [pack.equipped,pack.charm]
		var gun = id in pack.GUNS
		var qty = mini(pack.count(id),pack.info(id).get("unit",1))
		if Rect2(34,y,525,28).has_point(mouse):
			rect(34,y,525,28,Color("34423a"))
			info = pack.description(id)
		elif selected:
			rect(34,y,525,28,Color("27332c"))
			rect(34,y,3,28,SEA)
		if gun:
			mono(str(pack.GUNS.keys().find(id)+1),44,y+19,GOLD,13)
		elif id in pack.RELICS:
			dot(Vector2(49,y+14),Color(pack.info(id).color))
		text(pack.info(id).name,66,y+21,19,SEA if selected else PAPER)
		mono("×%d" % pack.count(id),273,y+19,GREY,13,2)
		if trade:
			var price = int(pack.info(id).price*.5)*qty
			row_button(392,y,"×%d    +%d" % [qty,price],exchange.bind(id,qty,false),160)
		else:
			if gun or id in pack.RELICS or id=="kit":
				var tag = "W RĘKU" if selected else "ZAŁÓŻ"
				if id=="kit":
					tag = "UŻYJ"
				elif selected and not gun:
					tag = "ZDEJMIJ"
				row_button(342,y,tag,game.use.bind(id),109)
			row_button(459,y,"ODŁÓŻ",game.drop_item.bind(id),93)
	rect(575,107,1,477,LINE)
	if trade or loot:
		mono("OFERTA BORYSA" if trade else game.current.title.to_upper(),602,121,GOLD)
		var store = pack.SHOP if trade else game.current.items.keys()
		for i in store.size():
			var id = store[i]
			var data = pack.info(id)
			var qty = data.get("unit",1) if trade else game.current.items[id]
			var y = 135+i*34
			if Rect2(599,y,517,32).has_point(mouse):
				rect(599,y,517,31,Color("34423a"))
				info = pack.description(id)
			text(data.name,609,y+22,21)
			mono("×%d" % qty,881,y+20,GREY,14,2)
			if trade:
				row_button(947,y+2,"KUP   %d" % (qty*data.price),exchange.bind(id,qty,true),166)
			else:
				row_button(947,y+2,"ZABIERZ",game.take.bind(id),166)
		if loot:
			button("E    ZABIERZ WSZYSTKO",604,520,277,game.key.bind(KEY_E),true)
		elif not pack.won:
			mono("ZLECENIE   /   %d Z 3 ARTEFAKTÓW" % pack.artifacts(),604,510,SEA)
			if pack.artifacts()>=3:
				button("ODDAJ TRZY   /   +1200 ŻET.",604,528,314,game.finish_contract,true)
			else:
				text("Przynieś trzy artefakty. Zapłacę 1200 żetonów.",604,551,21)
	else:
		var gun = pack.info(pack.equipped)
		mono("AKTYWNA BROŃ",606,121,GOLD)
		text(gun.name.to_upper(),606,190,49,PAPER,HEAVY)
		mono(gun.type.to_upper()+"    /    "+pack.info(gun.ammo).name,606,222)
		var stats = [["OBRAŻENIA","8 × 16" if pack.equipped=="s12" else str(gun.hit)],["MAGAZYNEK","%d / %d" % [pack.loaded[pack.equipped],gun.cap]],["PRZEŁADOWANIE","%.2f s" % gun.reload],["TRYB","AUTO" if gun.auto else "POJEDYNCZY"]]
		for i in stats.size():
			mono(stats[i][0],606,279+i*36)
			mono(stats[i][1],1105,279+i*36,PAPER,15,2)
		rect(606,418,494,1,LINE)
		mono("AKTYWNY ARTEFAKT",606,458,GOLD)
		text(pack.info(pack.charm).name if pack.charm else "Brak",606,499,30,SEA)
		text(pack.description(pack.charm) if pack.charm else "Załóż artefakt, by skorzystać z jego mocy.",606,533,21)
	rect(34,601,1082,1,LINE)
	mono(info if info else "Najedź na przedmiot, aby zobaczyć szczegóły.",36,628,PAPER)
	end_panel(origin)
