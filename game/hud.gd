extends Control
const C=preload("res://campaign.gd")
var vistas=[]
const N="101d39"
const B="243c64"
const Y="ffca36"
const R="ee394c"
const W="ffffff"
const M="9de9ea"
var game
var buttons={}
var font=FontVariation.new()
func _ready():
	for i in 5: vistas.append(C.texture(i))
	font.base_font=ThemeDB.fallback_font
	font.variation_embolden=0.75
	mouse_filter=MOUSE_FILTER_IGNORE

func box(x,y,w,h,c,r=18):
	var style=StyleBoxFlat.new()
	style.bg_color=Color(c)
	style.set_corner_radius_all(r)
	draw_style_box(style,Rect2(x,y,w,h))
func label(t,x,y,w,s,c=W):
	var p=Vector2(x,y+s)
	draw_string(font,p+Vector2(0,2),str(t),HORIZONTAL_ALIGNMENT_CENTER,w,s,Color("08162865"))
	draw_string(font,p,str(t),HORIZONTAL_ALIGNMENT_CENTER,w,s,Color(c))
func btn(key,t,x,y,w,c=B,h=64):
	box(x,y+6,w,h,"0a1730",28)
	box(x-2,y-2,w+4,h+4,"ffbe38" if c==Y else "48638b",28)
	box(x,y,w,h,c,27)
	label(t,x,y+(h-29)/2-2,w,24,N if c==Y else W)
	buttons[key]=Rect2(x,y,w,h)
func panel(title):
	box(0,0,1280,720,"071530ad",0)
	box(316,43,648,628,N,32)
	label(title,320,69,640,38,Y)
func _input(e):
	if not game: return
	if game.state=="sling":
		var v=game.valley
		if v.mode=="drag":
			v.drag(e)
			return
		if e is InputEventMouseButton and e.pressed:
			for key in buttons:
				if buttons[key].has_point(e.position):
					game.act(key)
					return
			v.pointer(e)
		return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for key in buttons:
			if buttons[key].has_point(e.position):
				game.act(key)
				return
		if game.state=="aim": game.act("launch")
	if e.is_action_pressed("ui_accept"):
		if game.state in ["menu","guide","aim","fly","result","pause"]:
			game.act({"menu":"play","guide":"skip","aim":"launch","fly":"boost","result":"aim","pause":"resume"}[game.state])
func _draw():
	if not game: return
	buttons.clear()
	var g=game
	var d=g.data
	var f=g.flight
	var s=g.state
	if s in ["menu","splash"]:
		box(44,44,500,632,"101d39f7",36)
		box(165,86,258,39,Y,19)
		label("FLYING CHALLENGE",165,92,258,19,N)
		label("SHERU",44,123,500,94)
		label("BHAI",44,213,500,88,Y)
		if s=="splash":
			box(100,443,390,16,B)
			box(100,443,390*minf(g.timer,1),16,Y)
			return
		label("BEST   %d m      •      %d COINS"%[d.best,d.cash],44,341,500,22,M)
		btn("continue","PLAY    /    LEVEL %02d"%(g.unlocked+1),86,387,416,Y,66)
		btn("map","100 levels",86,470,202,B,60)
		btn("play","Distance",302,470,200,R,60)
		btn("upgrade","Upgrades",86,550,202)
		btn("shop","Shop",302,550,200)
		btn("settings","Settings",86,620,416,N,48)
	elif s=="map":
		campaign(g)
	elif s=="sling":
		var v=g.valley
		box(24,22,246,70,Y,34)
		box(27,25,240,64,N,32)
		label("DOWN    %d / %d"%[v.score,v.score+v.targets.size()],24,39,246,24,Y)
		box(407,26,466,60,N,30)
		label("%02d    /    %s"%[v.level+1,C.WORLDS[v.chapter]],407,38,466,24)
		btn("again","Retry",1004,26,138,N,60)
		btn("hold","II",1160,26,84,N,60)
		box(34,628,211,63,N,30)
		label("%d   SHOT%s"%[v.shots,"" if v.shots==1 else "S"],34,640,211,25,W)
		if v.wind:
			box(495,96,290,43,N,21)
			label("WIND   %s   %.2f m/s²"%["←" if v.wind<0 else "→",absf(v.wind)],495,103,290,18,M)
		if v.mode=="ready":
			box(284,627,716,66,N,32)
			label("Drag left and down  •  Drop the guards off their towers",284,643,716,22,Y)
			btn("map","Levels",1042,625,198,N,63)
		elif v.mode=="drag":
			box(287,619,702,78,N,28)
			var power=v.pull.length()/2
			box(317,650,210,14,B,7)
			if power>0.04: box(317,650,210*power,14,Y,7)
			label("Pull farther to launch" if v.pull.x<0.42 else "%d%%    /    %d°    •    Release to fire"%[roundi(power*100),roundi(rad_to_deg(v.pull.angle()))],535,641,435,21,W)
			draw_arc(v.anchor,27,0,TAU,30,Color("ffffffa8"),3,true)
			draw_line(v.anchor,v.anchor+Vector2(-v.pull.x,v.pull.y)*74,Color("ffffff90"),3,true)
		elif v.mode=="fly":
			box(1025,628,213,63,N,30)
			label(C.HEROES[g.hero],1025,640,213,25,M)
		if v.stopped or (v.mode=="end" and v.delay<=0):
			buttons.clear()
			var final=v.level==99
			panel("Paused" if v.stopped else (("Campaign clear!" if final else "Tower cleared!") if v.won else "Try another angle"))
			label("%s    /    %d guard%s down"%[C.WORLDS[v.chapter],v.score,"" if v.score==1 else "s"],320,153,640,24,M)
			if v.won:
				for j in 3: star(Vector2(484+j*50,232),21,j<v.rating)
				label("+%d coins"%v.reward,615,207,240,30,Y)
			elif not v.stopped: label("Try hitting the lowest supports.",320,207,640,22)
			if v.stopped: btn("hold","Resume",384,282,512,Y,74)
			elif v.won: btn("next","Campaign map" if final else "Next level   ▶",384,282,512,Y,74)
			btn("again","Try again",384,380,512,R,70)
			btn("map","Level select",384,474,512,B,66)
			btn("menu","Main menu",384,562,512,N,60)
	elif s=="guide":
		panel("How to fly")
		var lines=["Tap when the bar reaches gold.","Grab coins and aim for trampolines.","Tap BOOST to stay airborne.","Spend coins to improve your next run."]
		for i in 4: label(lines[i],320,170+78*i,640,24,M if i%2 else W)
		btn("skip","Got it   /   Play",383,529,514,R,80)
	elif s in ["aim","punch","fly"]:
		box(26,24,400,75,N)
		label("%d m"%int(f.pos.x),27,34,155,36,Y)
		label("BEST  %d   /   +%d"%[d.best,f.earned],185,47,230,19)
		if s!="punch": btn("pause","II",1171,24,79,N)
		if s=="fly":
			box(455,24,370,49,N)
			label("%s    •    %d m/s"%[f.ZONES[int(f.pos.x/36)%5],f.vel.length()],455,34,370,19)
			btn("boost","BOOST   × %d"%f.boosts,984,592,257,R if f.boosts else B,85)
			if f.magnet>0: label("MAGNET   %ds"%ceil(f.magnet),980,122,267,24)
			if g.fade>0:
				box(505,103,270,54,N)
				label(g.message,505,112,270,26,Y)
		else:
			box(248,538,784,153,N,28)
			label("TAP ANYWHERE   •   HIT THE GOLD",248,553,784,24,Y)
			var x=284.0
			for i in 5:
				var w=712*[0.22,0.23,0.25,0.22,0.08][i]
				box(x,610,w-3,47,[R,"ff8636","ffe877","34d287","ffaf00"][i],7)
				x+=w
			box(275+g.meter*712,596,18,75,W,8)
	elif s=="pause":
		panel("Paused")
		for i in 4: btn(["resume","aim","settings","menu"][i],["Resume","Restart","Settings","Main menu"][i],402,173+i*105,476,R if not i else B,78)
	elif s=="result":
		box(57,68,511,580,N,35)
		label("NEW RECORD" if g.record else "FLIGHT COMPLETE",57,110,511,29,M)
		label("%d m"%int(f.pos.x),57,158,511,76,Y)
		label("+%d coins    /    Best %d m"%[f.payout(),d.best],57,270,511,25)
		label("Balance    %d"%d.cash,57,318,511,21,M)
		btn("aim","Fly again",102,382,421,R,85)
		btn("upgrade","Upgrades",102,490,421)
		btn("menu","Main menu",102,564,421,N,52)
	elif s=="upgrade":
		panel("Upgrades    /    %d coins"%d.cash)
		for i in 5:
			var y=156+80*i
			label(["Power","Bounce","Aerodynamics","Coin bonus","Boosts"][i],333,y+11,225,22)
			label("%d / %d"%[d.up[i],g.CAPS[i]],554,y+11,120,21,M)
			var full=d.up[i]>=g.CAPS[i]
			btn("buy"+str(i),"MAX" if full else "%d coins"%g.cost(i),700,y,216,Y if not full and d.cash>=g.cost(i) else B,57)
		btn("back","Back",379,575,522,R)
	elif s=="settings":
		panel("Settings")
		for i in 6:
			var val=["On","Off"] if i<4 else (["High","Low"] if i==4 else ["60","30"])
			btn("set"+str(i),["Music","Audio FX","Vibration","Shake","Graphics","FPS"][i]+"   /   "+val[0 if d.settings[i] else 1],358+292*(i%2),158+100*floori(i/2.0),270,B,76)
		btn("reset","Reset progress",358,466,270)
		btn("credits","Credits",650,466,270)
		btn("back","Back",358,571,562,R)
	elif s=="shop":
		panel("Kits    /    %d coins"%d.cash)
		for i in 3:
			box(378,172+i*120,72,72,g.palette[i][0],36)
			btn("kit"+str(i),["Classic","Ice jet","Sun fire"][i]+"   /   "+("Equipped" if d.skin==i else ("Equip" if d.owned[i] else "150 coins")),478,172+i*120,408,Y if d.skin==i else B,72)
		btn("back","Back",380,565,520,R)
	elif s=="reset":
		panel("Erase all progress?")
		label("Coins, records and kits will be lost.",320,230,640,24)
		btn("wipe","Erase",380,360,520,R)
		btn("cancel","Cancel",380,480,520)
	elif s=="credits":
		panel("Credits")
		label("Sheru Bhai   /   Flying Challenge",320,174,640,27)
		label("Original procedural art and sound",320,230,640,21,M)
		label("Godot Engine   •   MIT License",320,332,640,24)
		label("godotengine.org/license",320,378,640,20)
		btn("return","Back",380,542,520,R)

func star(p,r,lit):
	var points=PackedVector2Array()
	for i in 10:
		points.append(p+Vector2.UP.rotated(i*PI/5)*r*(1 if i%2==0 else 0.5))
	draw_colored_polygon(points,Color(Y if lit else "526d90"))

func campaign(g):
	var w=g.chapter
	draw_texture_rect(vistas[w],Rect2(0,0,1280,720),false)
	box(0,0,1280,720,"06152a75",0)
	btn("menu","‹   Home",46,34,164,N,58)
	box(950,33,276,63,N,31)
	star(Vector2(993,64),19,true)
	var total=0
	for r in g.stars: total+=r
	label("%d   /   300"%total,1018,45,177,24)
	box(269,23,632,94,"0a1937f5",29)
	label("WORLD  %02d     /     %s"%[w+1,C.RANKS[w].to_upper()],269,33,632,17,M)
	label(C.WORLDS[w],269,52,632,39)
	box(148,139,984,401,"0b1a36ee",32)
	if w>0: btn("west","‹",39,292,83,N,92)
	if w<4: btn("east","›",1158,292,83,N,92)
	for i in 20:
		var id=w*20+i
		var x=174+(i%5)*189
		var y=159+(i/5)*93
		var locked=id>g.unlocked
		var current=id==g.unlocked and g.stars[id]==0
		var color="1a2d4b" if locked else ("ffcb40" if current else "255588")
		box(x,y+4,174,79,"051832")
		box(x,y,174,79,color)
		if locked:
			label("%02d"%(id+1),x+17,y+18,99,28,"8da5be")
			draw_arc(Vector2(x+121,y+34),8,PI,TAU,16,Color("7795b6"),4,true)
			box(x+110,y+34,22,17,"7795b6",4)
		else:
			buttons["level"+str(id)]=Rect2(x,y,174,79)
			label("%02d"%(id+1),x,y+5,174,31,N if current else W)
			if current: label("PLAY",x,y+46,174,17,N)
			else:
				for j in 3: star(Vector2(x+61+j*26,y+57),11,j<g.stars[id])
	box(148,559,984,116,N,28)
	btn("mode",C.MODES[g.difficulty]+"   ↻",166,573,197,B,53)
	label("%d shots   /   Tap to change"%(C.SHOTS[w]+1-g.difficulty),154,638,220,15,M)
	for i in 3:
		btn("hero"+str(i),("✓  " if g.hero==i else "")+C.HEROES[i],386+i*240,582,226,Y if g.hero==i else B,66)
