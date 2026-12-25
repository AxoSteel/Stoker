extends RefCounted

const LIMIT = 26.
const GUNS = {
	"p9": {name="Kruk P9", type="Pistolet", ammo="nine", cap=12, hit=25, delay=.245, kick=.018, spread=.016, auto=false, reload=1.2, pitch=1.25, mass=.9, price=180},
	"k4": {name="Żbik K4", type="Karabin szturmowy", ammo="rifle", cap=24, hit=32, delay=.125, kick=.014, spread=.022, auto=true, reload=1.85, pitch=.93, mass=3.6, price=480},
	"p12": {name="Osa P12", type="Ciężki pistolet", ammo="nine", cap=8, hit=44, delay=.39, kick=.042, spread=.012, auto=false, reload=1.35, pitch=1.05, mass=1.3, price=340},
	"pm": {name="Szerszeń", type="Pistolet maszynowy", ammo="nine", cap=32, hit=20, delay=.074, kick=.01, spread=.038, auto=true, reload=1.5, pitch=1.35, mass=2.2, price=520},
	"s12": {name="Grom 12", type="Strzelba", ammo="shell", cap=5, hit=16, delay=.83, kick=.085, spread=.093, auto=false, reload=2.3, pitch=.63, mass=3.7, price=640},
	"r7": {name="Ryś R7", type="Karabin wyborowy", ammo="rifle", cap=10, hit=83, delay=.68, kick=.052, spread=.012, auto=false, reload=2.05, pitch=.76, mass=4.5, price=950}
}
const STOCK = {
	"nine": {name="9 mm", mass=.012, price=2, unit=20, info="Kruk, Osa i Szerszeń"},
	"rifle": {name="7,62 mm", mass=.024, price=4, unit=15, info="Żbik i Ryś"},
	"shell": {name="Śrut 12/70", mass=.045, price=7, unit=8, info="Grom 12"},
	"kit": {name="Apteczka", mass=.45, price=70, info="Przywraca 45 pkt. zdrowia"},
	"wire": {name="Miedziany zwój", mass=.85, price=120, info="Surowiec na sprzedaż"},
	"chip": {name="Moduł radaru", mass=.55, price=200, info="Cenna elektronika na sprzedaż"},
	"ember": {name="Żar", mass=.35, price=420, info="Regeneruje zdrowie po walce", color="ff8e4d"},
	"ice": {name="Szron", mass=.35, price=420, info="Zmniejsza obrażenia o 30%", color="66fce1"},
	"spark": {name="Iskra", mass=.35, price=420, info="Przyspiesza bieg o 25%", color="b5a2ff"}
}
const RELICS = ["ember","ice","spark"]
const SHOP = ["kit","nine","rifle","shell","p9","k4","p12","pm","s12","r7"]
var bag = {"p9":1,"k4":1,"nine":36,"rifle":48,"kit":2}
var loaded = {"p9":12,"k4":24}
var cash = 230
var equipped = "k4"
var charm = ""
var won = false

func info(id):
	return GUNS[id] if id in GUNS else STOCK[id]

func description(id):
	var d = info(id)
	if id in GUNS:
		var hits = "8 × 16" if id=="s12" else str(d.hit)
		return "%s   /   %s   /   DMG %s   /   MAG %d" % [d.type,STOCK[d.ammo].name,hits,d.cap]
	return d.info

func ids():
	var result = []
	for id in GUNS.keys()+STOCK.keys():
		if count(id)>0:
			result.append(id)
	return result

func mass():
	var kg = 0.
	for id in bag:
		kg += info(id).mass*count(id)
	for id in loaded:
		kg += info(GUNS[id].ammo).mass*loaded[id]
	return kg

func count(id):
	return bag.get(id,0)

func artifacts():
	return count("ember")+count("ice")+count("spark")

func add(id,qty):
	if mass()+info(id).mass*qty > LIMIT+.0001:
		return false
	bag[id] = count(id)+qty
	if id in GUNS and not id in loaded:
		loaded[id] = 0
	return true

func remove(id,qty):
	if count(id)<qty or qty<=0:
		return false
	if id==equipped and count(id)==qty:
		return false
	bag[id] -= qty
	if count(id)==0:
		bag.erase(id)
		if id in GUNS:
			var ammo = GUNS[id].ammo
			bag[ammo] = count(ammo)+loaded[id]
			loaded.erase(id)
		if charm==id:
			charm = ""
	return true

func refill():
	var w = GUNS[equipped]
	var qty = mini(w.cap-loaded[equipped],count(w.ammo))
	if qty>0:
		remove(w.ammo,qty)
		loaded[equipped] += qty

func buy(id):
	if not id in SHOP:
		return "Brak w ofercie"
	var qty = info(id).get("unit",1)
	var cost = info(id).price*qty
	if cash<cost:
		return "Za mało żetonów"
	if not add(id,qty):
		return "Za ciężko. Zwolnij miejsce w plecaku"
	cash -= cost
	return "Kupiono  /  %s × %d" % [info(id).name,qty]

func sell(id,qty):
	if id in RELICS and not won and artifacts()-qty<3:
		return "Zachowaj trzy artefakty na zlecenie"
	if not remove(id,qty):
		return "Najpierw wybierz inną broń"
	cash += int(info(id).price*.5)*qty
	return "Sprzedano  /  %s × %d" % [info(id).name,qty]

func finish():
	if won or artifacts()<3:
		return false
	for i in 3:
		for id in RELICS:
			if remove(id,1):
				break
	cash += 1200
	won = true
	return true
