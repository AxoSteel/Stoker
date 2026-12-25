extends RefCounted

const BOX = 0
const CYL = 1
const TIP = 2
const BALL = 3
const BLACK = "191d1e"
const GUN = "323839"
const EDGE = "52595a"
const WOOD = "824622"
const CLOTH = "53533e"
const LEATHER = "332f26"
const GLOVE = "222422"

var z
func _init(zone):
	z = zone

func weapon(parent,id):
	var root = z.joint(parent,Vector3.ZERO)
	var pistol = id in ["p9","p12"]
	var length = {"p9":.22,"p12":.27,"k4":.61,"pm":.34,"r7":.81,"s12":.73}[id]
	var stock = {"p9":GUN,"p12":"a3a18f","k4":WOOD,"pm":"646656","r7":"6d694c","s12":"79462b"}[id]
	var muzzle = Vector3(0,.01,-length)
	# Firing hand and wrist.
	z.beam(root,Vector3(.24,-.26,.32),Vector3(.034,-.118,.07),.125,CLOTH,CYL)
	z.beam(root,Vector3(.055,-.126,.1),Vector3(.024,-.1,.04),.115,LEATHER,CYL)
	z.part(root,Vector3(.016,-.078,.033),Vector3(.106,.13,.1),GLOVE,BALL)
	for i in 3:
		z.part(root,Vector3(-.014,-.066-i*.023,-.003),Vector3(.082,.029,.056),LEATHER,BALL)
	if pistol:
		z.part(root,Vector3(0,-.076,.016),Vector3(.051,.14,.079),BLACK,BOX,Vector3(-.2,0,0))
		z.part(root,Vector3(0,-.018,-.064),Vector3(.054,.046,.22),BLACK)
		z.part(root,Vector3(0,.018,-length*.5+.021),Vector3(.052,.054,length+.04),stock)
		z.part(root,Vector3(0,.046,-.06),Vector3(.032,.009,.194),GUN)
		z.part(root,Vector3(0,.017,.043),Vector3(.035,.041,.009),EDGE)
		z.beam(root,Vector3(0,.016,-.09),muzzle,.03,BLACK,CYL)
		for s in [-1,1]:
			for i in 8:
				z.part(root,Vector3(s*.026,.014,.025-i*.008),Vector3(.003,.043,.004),BLACK,BOX,Vector3(.14,0,0))
		z.beam(root,Vector3(-.184,-.298,.26),Vector3(-.045,-.108,-.034),.125,CLOTH,CYL)
		z.part(root,Vector3(-.044,-.086,-.029),Vector3(.089,.12,.128),GLOVE,BALL)
		z.part(root,Vector3(-.045,-.04,-.048),Vector3(.047,.046,.106),LEATHER,BALL)
	else:
		var hand = -.235 if id=="pm" else -.328
		var forward = -length*.72
		z.part(root,Vector3(0,-.015,.009),Vector3(.081,.109,.409),GUN)
		z.part(root,Vector3(0,-.02,.16),Vector3(.095,.111,.145),BLACK)
		z.beam(root,Vector3(0,.028,.202),Vector3(0,.028,-.22),.071,GUN,CYL)
		z.beam(root,Vector3(0,.01,-.16),muzzle,.038,BLACK,CYL)
		z.beam(root,muzzle,muzzle+Vector3.BACK*.077,.054,GUN,CYL)
		z.part(root,Vector3(0,-.012,(forward-.183)*.5),Vector3(.085,.089,-forward-.18),stock)
		z.beam(root,Vector3(0,.038,-.18),Vector3(0,.038,forward),.037,"414340",CYL)
		for i in 3:
			z.part(root,Vector3(0,-.009,forward+i*.018),Vector3(.089,.1,.011),BLACK)
		for i in 12:
			z.part(root,Vector3(0,.066,.094-i*.023),Vector3(.045,.009,.012),EDGE)
		for side in [-1,1]:
			z.part(root,Vector3(.042*side,-.004,.016),Vector3(.006,.057,.25),"24292b")
			z.part(root,Vector3(.047*side,-.003,.064),Vector3(.006,.03,.096),EDGE)
			for i in 4:
				z.part(root,Vector3(.046*side,.019,-.14+i*.047),Vector3(.011,.013,.013),BLACK,CYL,Vector3(0,0,PI/2))
			z.part(root,Vector3(.048*side,-.019,-.07),Vector3(.006,.008,.072),"b59960")
		if id=="s12":
			z.beam(root,Vector3(0,-.032,-.18),muzzle+Vector3(0,-.052,.128),.046,GUN,CYL)
			for i in 8:
				z.part(root,Vector3(0,-.034,-.32-i*.017),Vector3(.089,.084,.013),LEATHER)
		else:
			z.part(root,Vector3(0,-.149,-.111),Vector3(.056,.2,.092),BLACK,BOX,Vector3(.18,0,0))
			for j in 3:
				z.part(root,Vector3(-.028,-.15,-.125+j*.021),Vector3(.005,.177,.009),EDGE,BOX,Vector3(.18,0,0))
		if id=="r7":
			for j in [0.,-.16]:
				z.part(root,Vector3(0,.089,j),Vector3(.045,.048,.057),BLACK)
			z.beam(root,Vector3(0,.135,.121),Vector3(0,.135,-.285),.09,BLACK,CYL)
			z.beam(root,Vector3(0,.135,.127),Vector3(0,.135,.092),.108,EDGE,CYL)
			z.beam(root,Vector3(0,.135,.13),Vector3(0,.135,.126),.086,"142a29",CYL)
			z.part(root,Vector3(0,.191,-.052),Vector3(.061,.039,.061),GUN,CYL)
		else:
			for s in [-1,1]:
				z.part(root,Vector3(.024*s,.073,-.041),Vector3(.012,.036,.048),BLACK)
			z.part(root,Vector3(0,.074,-.04),Vector3(.058,.008,.049),GUN)
			z.part(root,Vector3(0,.046,forward),Vector3(.027,.076,.027),GUN)
		# Support arm, webbing, curled glove fingers.
		z.beam(root,Vector3(-.345,-.31,.25),Vector3(-.093,-.095,hand+.063),.139,CLOTH,CYL)
		z.beam(root,Vector3(-.134,-.125,hand+.142),Vector3(-.091,-.093,hand+.058),.148,"414331",CYL)
		z.beam(root,Vector3(-.104,-.098,hand+.093),Vector3(-.083,-.087,hand+.049),.148,LEATHER,CYL)
		z.part(root,Vector3(-.056,-.052,hand),Vector3(.108,.116,.173),GLOVE,BALL)
		z.part(root,Vector3(-.071,-.011,hand+.018),Vector3(.047,.063,.133),LEATHER,BALL,Vector3(.3,0,0))
		for i in 4:
			z.part(root,Vector3(-.012,-.072,hand+.04-i*.033),Vector3(.124,.056,.031),GLOVE,BALL)
	var height = .061 if pistol else .094
	for s in [-1,1]:
		var d = .019 if pistol else -.041
		z.part(root,Vector3(.017*s,height-.006,d),Vector3(.013,.026,.031),BLACK)
		z.part(root,Vector3(.017*s,height,d+.016),Vector3(.006,.006,.003),"d6e998",BOX,Vector3.ZERO,true)
	z.part(root,Vector3(0,height-.014,-length*.8),Vector3(.01,.048,.021),BLACK)
	z.part(root,Vector3(0,height+.008,-length*.8),Vector3(.008,.009,.009),"ffa540",BOX,Vector3.ZERO,true)
	var flash = z.joint(root,muzzle)
	for i in 6:
		z.part(flash,Vector3(0,0,-.062),Vector3(.059,.194,.064),"ffdf75" if i%2 else "fff4c2",TIP,Vector3(-1.57+i*.1,0,i*1.1),true)
	for child in root.find_children("*","MeshInstance3D",true,false):
		child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash.visible = false
	return [root,flash]

func human(parent,merchant=false,elite=false):
	var body = z.joint(parent,Vector3.ZERO)
	var coat = "766042" if merchant else ("393f3c" if elite else "5e5346")
	var trim = "e8af44" if merchant else "b74a26"
	z.part(body,Vector3(0,1.14,0),Vector3(.59,.82,.39),coat,BALL)
	z.part(body,Vector3(0,1.19,0),Vector3(.52,.46,.39),"34382e")
	z.part(body,Vector3(0,1.23,.237),Vector3(.48,.6,.23),"484635")
	z.part(body,Vector3(0,1.28,-.204),Vector3(.414,.159,.044),GLOVE)
	for i in 4:
		z.part(body,Vector3(-.18+i*.12,1.085,-.214),Vector3(.108,.186,.08),LEATHER)
		z.part(body,Vector3(-.18+i*.12,1.14,-.262),Vector3(.104,.051,.035),CLOTH)
	z.part(body,Vector3(0,.93,0),Vector3(.58,.095,.395),LEATHER)
	z.part(body,Vector3(0,1.61,.012),Vector3(.427,.499,.45),coat,BALL)
	z.part(body,Vector3(0,1.6,-.12),Vector3(.349,.366,.261),GLOVE,BALL)
	z.part(body,Vector3(0,1.514,-.24),Vector3(.147,.14,.131),BLACK,CYL,Vector3(PI/2,0,0))
	z.part(body,Vector3(0,1.52,-.307),Vector3(.109,.015,.11),EDGE,CYL,Vector3(PI/2,0,0))
	z.part(body,Vector3(0,1.782,-.045),Vector3(.433,.16,.449),CLOTH if elite else coat,BALL)
	var legs = []
	for s in [-1,1]:
		z.part(body,Vector3(s*.073,1.658,-.237),Vector3(.125,.081,.038),"ce8d39" if merchant else "ac6942",BALL)
		var leg = z.joint(body,Vector3(s*.137,.9,0))
		z.beam(leg,Vector3.ZERO,Vector3(s*.036,-.49,-.02),.243,coat,CYL)
		z.beam(leg,Vector3(s*.036,-.41,-.02),Vector3(s*.037,-.801,.026),.188,coat,CYL)
		z.part(leg,Vector3(s*.03,-.476,-.111),Vector3(.173,.21,.103),CLOTH,BALL)
		z.part(leg,Vector3(s*.037,-.796,-.032),Vector3(.203,.204,.31),GLOVE)
		legs.append(leg)
		var elbow = Vector3(s*.353,1.046,-.101)
		var hand = Vector3(s*.082,1.06,-.32) if merchant else Vector3(.095,1.34,-.53+s*.175)
		z.beam(body,Vector3(s*.254,1.372,0),elbow,.195,coat,CYL)
		z.beam(body,Vector3(s*.28,1.286,-.029),Vector3(s*.3,1.218,-.044),.21,trim,CYL)
		z.beam(body,elbow,hand,.165,coat,CYL)
		z.part(body,hand,Vector3(.141,.15,.157),GLOVE,BALL)
	if not merchant:
		z.part(body,Vector3(.094,1.395,-.407),Vector3(.108,.124,.74),GUN)
		z.part(body,Vector3(.094,1.25,-.491),Vector3(.072,.24,.092),BLACK)
		z.beam(body,Vector3(.094,1.417,-.76),Vector3(.094,1.417,-1.),.058,BLACK,CYL)
	return [body,legs]

func cache(parent):
	z.part(parent,Vector3(0,.28,0),Vector3(1.05,.54,.66),"545f48")
	z.part(parent,Vector3(0,.535,0),Vector3(1.1,.1,.71),"73775a")
	for s in [-1,1]:
		z.part(parent,Vector3(s*.39,.3,0),Vector3(.098,.58,.735),GLOVE)
		z.part(parent,Vector3(0,.38,s*.34),Vector3(.23,.118,.043),"ecae4a",BOX,Vector3.ZERO,true)
		z.part(parent,Vector3(0,.595,s*.21),Vector3(.47,.02,.036),"e4b46a")

func artifact(parent,c):
	var stone = z.joint(parent,Vector3.UP)
	for i in 7:
		var p = Vector3(.185,0,0).rotated(Vector3.UP,i*TAU/7)
		z.part(stone,p,Vector3(.093,.248,.085),c,BOX,Vector3(.44,i,.23),true)
	z.part(stone,Vector3.ZERO,Vector3(.21,.36,.21),"e2fff0",BALL,Vector3.ZERO,true)
	for j in 15:
		var p = Vector3(.85+j*.066,-.94,0).rotated(Vector3.UP,j*2.39)
		z.part(stone,p,Vector3(.037,.045,.055),c,BALL,Vector3.ZERO,true)
	z.lamp(stone,Vector3.ZERO,c,4.,3.)
	return stone
