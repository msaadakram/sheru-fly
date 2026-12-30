extends Control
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
		btn("sling","SUN TOWERS    ▶",86,392,416,Y,72)
		btn("play","Distance flight",86,479,416,R,58)
		btn("upgrade","Upgrades",86,550,202)
		btn("shop","Shop",302,550,200)
		btn("settings","Settings",86,620,416,N,48)
	elif s=="sling":
		var v=g.valley
		box(28,25,216,68,Y,34)
		box(32,29,208,60,N,30)
		label("SUNS    %d / %d"%[v.score,v.score+v.targets.size()],28,40,216,25,Y)
		box(457,26,366,60,N,30)
		label("%02d    /    %s"%[v.level+1,v.LEVELS[v.level]],457,38,366,24)
		btn("again","Retry",1004,26,138,N,60)
		btn("hold","II",1160,26,84,N,60)
		box(34,628,211,63,N,30)
		label("%d   SHOTS"%v.shots,34,640,211,25,W)
		if v.mode=="ready":
			box(307,627,667,66,N,32)
			label("Drag left and down   •   Release to topple the suns",307,643,667,22,Y)
		if v.stopped or (v.mode=="end" and v.delay<=0):
			buttons.clear()
			panel("Paused" if v.stopped else ("Suns collected!" if v.won else "Try another angle"))
			label(v.LEVELS[v.level]+"    /    %d suns"%v.score,320,161,640,26,M)
			if v.won: label("+%d coins"%(40+v.shots*10),320,216,640,30,Y)
			if v.stopped: btn("hold","Resume",384,285,512,Y,75)
			elif v.won: btn("next","Next tower" if v.level<5 else "Play from start",384,285,512,Y,75)
			btn("again","Try again",384,391,512,R,75)
			btn("menu","Main menu",384,499,512,B,75)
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
