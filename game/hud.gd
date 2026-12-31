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
	for i in C.LAND.size(): vistas.append(C.texture(i))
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
	var dark_text=c==Y
	if key==hover or key==held: c=Color(c).lightened(0.13).to_html()
	box(x,y+6,w,h,"0a1730",28)
	box(x-2,y-2,w+4,h+4,"ffbe38" if c==Y else "48638b",28)
	box(x,y,w,h,c,27)
	label(t,x,y+(h-29)/2-2,w,23,N if dark_text else W)
	buttons[key]=Rect2(x,y,w,h)
func panel(title):
	box(0,0,1280,720,"071530ad",0)
	box(316,43,648,628,N,32)
	label(title,320,69,640,38,Y)
var turning=false
var hover=""
var held=""
var wait_repeat=0.0
func _process(dt):
	if held!="" and is_instance_valid(game) and game.state=="sling":
		wait_repeat-=dt
		if wait_repeat<=0:
			game.act(held)
			wait_repeat=0.085

func go_back():
	if not is_instance_valid(game): return
	held=""
	turning=false
	game.cooldown=0
	var s=game.state
	if s=="sling":
		if game.valley.mode=="drag": game.act("cancelshot")
		elif game.valley.mode=="end": game.act("map")
		else: game.act("hold")
	elif s=="roster": game.act("choose")
	elif s=="menu": game.get_tree().quit()
	elif s in ["settings","upgrade","shop"]: game.act("back")
	elif s=="pause": game.act("resume")
	elif s in ["aim","fly"]: game.act("pause")
	elif s in ["reset","credits"]: game.act("return")
	else: game.act("menu")

var fingers={}
var pinching=false

func clear_gesture():
	fingers.clear()
	pinching=false
	held=""

func _input(e):
	if not game: return
	var s=game.state
	if s=="sling":
		var view=game.valley
		if e is InputEventScreenTouch:
			if e.pressed:
				fingers[e.index]=e.position
				if fingers.size()==2:
					pinching=true
					held=""
					game.act("cancelshot")
			else:
				fingers.erase(e.index)
				if fingers.is_empty(): pinching=false
			return
		if e is InputEventScreenDrag and fingers.has(e.index):
			if fingers.size()==2:
				var other=fingers.values()[1 if fingers.keys()[0]==e.index else 0]
				var distance=fingers[e.index].distance_to(other)
				if distance>12:
					view.change_zoom(e.position.distance_to(other)/distance)
					if view.zoom>1 and not view.stopped:
						view.pan_y=clampf(view.pan_y+(e.position.y-fingers[e.index].y)*view.camera.size/1440,-2,2)
			fingers[e.index]=e.position
			return
		if pinching and e is InputEventMouse: return
		if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if e.pressed: view.change_zoom(1.15 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1/1.15)
			return
	if e is InputEventKey and e.pressed:
		if e.keycode==KEY_ESCAPE and not e.echo:
			go_back()
			return
		if s=="sling":
			var v=game.valley
			if e.keycode==KEY_P and not e.echo: game.act("hold")
			if v.stopped or v.mode=="end": return
			if e.keycode in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]: v.change_zoom(1.15)
			if e.keycode in [KEY_MINUS,KEY_KP_SUBTRACT]: v.change_zoom(1/1.15)
			if e.keycode==KEY_0: v.change_zoom(0)
			var keys={KEY_UP:"up",KEY_DOWN:"down",KEY_LEFT:"less",KEY_RIGHT:"more"}
			if keys.has(e.keycode):
				if not game.precise: game.act("fine")
				game.act(keys[e.keycode])
			if e.echo: return
			if e.keycode==KEY_F: game.act("fine")
			if e.keycode==KEY_R: game.act("again")
			if e.keycode in [KEY_SPACE,KEY_ENTER]:
				if v.mode=="fly": game.act("skill")
				elif game.precise: game.act("shoot")
				else: game.act("fine")
			return
		if not e.echo and e.is_action_pressed("ui_accept"):
			var key={"menu":"continue","guide":"skip","aim":"launch","fly":"boost","result":"aim","pause":"resume"}.get(s,"")
			if key: game.act(key)
		return
	if e is InputEventMouseButton and not e.pressed:
		held=""
		turning=false
	if s=="sling" and game.valley.mode=="drag":
		if e is InputEventMouseButton and (e.canceled or e.button_index==MOUSE_BUTTON_RIGHT):
			game.act("cancelshot")
		else: game.valley.drag(e)
		return
	if e is InputEventMouseMotion:
		hover=""
		for key in buttons:
			if buttons[key].has_point(e.position): hover=key
		if held!=hover: held=""
		if turning and s in ["studio","roster"]: game.valley.yaw+=e.relative.x*0.014
		return
	if not (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT): return
	for key in buttons:
		if buttons[key].has_point(e.position):
			if key in ["up","down","less","more"]:
				held=key
				wait_repeat=0.35
			game.act(key)
			return
	if s=="aim": game.act("launch")
	elif s in ["studio","roster"] and e.position.x>630: turning=true
	elif s=="sling": game.valley.pointer(e)

func _draw():
	buttons.clear()
	if not game: return
	if game.state in ["studio","menu","sling","roster"]: weather(game.valley)
	content()
	if game.notice_time>0:
		box(363,18,554,60,"081329",25)
		label(game.notice,363,31,554,23,Y)

func content():
	var g=game
	var d=g.data
	var f=g.flight
	var s=g.state
	if s in ["menu","splash","studio"]:
		var detail=s=="studio"
		var x=42
		box(x,39,528,649,"08142cea",39)
		box(x+3,42,522,642,"102446f7",36)
		box(72,68,214,49,"081934",21)
		box(306,68,230,49,"081934",21)
		star(Vector2(104,92),16,true)
		var stars=0
		for n in g.stars: stars+=n
		label("%d / 300"%stars,125,78,141,21,W)
		draw_circle(Vector2(343,92),14,Color("ed8620"))
		draw_circle(Vector2(343,91),11,Color(Y))
		box(341,85,4,12,"dd8223",2)
		label("%d coins"%d.cash,365,76,155,22,Y)
		if detail:
			label(C.HEROES[g.hero].to_upper(),57,127,498,36,W)
			label(C.ROLES[g.hero],57,172,498,21,C.COLORS[g.hero])
			label(C.MOVES[g.hero].to_upper(),59,218,494,29,M)
			label(C.HINTS[g.hero],57,267,498,21,W)
			label("One use per level attempt",57,302,498,17,"add3ee")
			for i in 3:
				var equipped=d.skin==i
				var owned=d.owned[i]
				var y=360+i*77
				btn("kit"+str(i),["Classic","Ice Jet","Sun Fire"][i]+"    /    "+("Equipped" if equipped else ("Wear" if owned else "150 coins")),87,y,438,Y if equipped else B,59)
				draw_circle(Vector2(125,y+29),14,Color(g.palette[i][0]))
				draw_circle(Vector2(125,y+29),7,Color(g.palette[i][2]))
			btn("roster","All heroes",87,597,214,B,60)
			btn("menu","Done",313,597,212,R,60)
			box(717,51,402,46,N,22)
			label("Drag your hero to rotate",717,61,402,18)
		else:
			label("S H E R U",62,126,487,78,Y)
			label("BHAI",63,199,486,90,W)
			if s=="splash":
				box(93,469,427,14,B)
				box(93,469,427*minf(1,g.timer),14,Y)
				return
			btn("siege","SIEGE    /    Tall towers",114,304,384,"087773",49)
			btn("continue","PLAY    /    LEVEL %02d"%(g.unlocked+1),80,375,452,Y,80)
			btn("map","Levels",80,479,217,B,66)
			btn("play","Distance",315,479,217,B,66)
			btn("upgrade","Upgrades",80,569,217,B,66)
			btn("themes","Scenery",315,569,217,B,66)
			btn("missions","Missions",849,42,189,R,57)
			btn("settings","Settings",1052,42,184,N,57)
			btn("roster","All heroes",625,42,212,N,57)
		btn("leftHero","‹",656,566,74,N,70)
		btn("rightHero","›",1106,566,74,N,70)
		btn("menu" if detail else "studio",C.HEROES[g.hero]+("    /    OK" if detail else "    /    Edit"),749,566,338,N,70)
		for i in C.HEROES.size():
			draw_circle(Vector2(802+21*i,660),8,Color(N))
			draw_circle(Vector2(802+21*i,660),5,Color(Y if g.hero==i else B))
	elif s=="roster":
		box(29,25,596,670,"091833f7",31)
		label("SHERU & FRIENDS",44,48,566,34,Y)
		label("Choose a hero for the tower campaign",44,98,566,19,M)
		for i in C.HEROES.size():
			var x=52+185*(i%3)
			var y=149+119*(i/3)
			var active=g.hero==i
			var color=C.COLORS[i]
			box(x,y,173,105,color if active else B,18)
			box(x+3,y+3,167,99,"193554" if active else N,16)
			box(x+63,y+9,47,5,color,2)
			label(C.HEROES[i],x,y+21,173,26,color if active else W)
			label(C.ROLES[i],x,y+60,173,17,color)
			buttons["hero"+str(i)]=Rect2(x,y,173,105)
		label("Drag the model to rotate",45,636,565,19,M)
		box(688,33,464,88,N,22)
		label(C.MOVES[g.hero].to_upper(),688,41,464,25,C.COLORS[g.hero])
		label(C.HINTS[g.hero],688,79,464,18,W)
		btn("choose","Play as "+C.HEROES[g.hero],734,587,370,Y,72)
	elif s=="missions":
		mission_board(g)
	elif s=="themes":
		box(0,0,1280,720,"071429f9",0)
		label("Choose your scenery",50,17,700,34)
		btn("sky0","✓   World default" if g.scenery_id==0 else "World default",783,18,264,Y if g.scenery_id==0 else B,55)
		btn("menu","Back",1061,18,165,R,55)
		for i in range(1,C.SCENES.size()):
			var x=49+300*((i-1)%4)
			var y=104+201*((i-1)/4)
			var active=g.scenery_id==i
			box(x-5,y-5,288,183,Y if active else B,12)
			draw_texture_rect(vistas[4+i],Rect2(x,y,278,140),false)
			box(x,y+135,278,38,N,5)
			label(("✓   " if active else "")+C.SCENES[i],x,y+139,278,20,Y if active else W)
			buttons["sky"+str(i)]=Rect2(x,y,278,173)
	elif s=="map":
		campaign(g)
	elif s=="sling":
		var v=g.valley
		box(24,22,246,70,Y,34)
		box(27,25,240,64,N,32)
		label("GUARDS    %d / %d"%[v.score,v.score+v.targets.size()],24,39,246,24,Y)
		var goal_complete=v.objective_done() if v.mission!=0 else v.targets.is_empty()
		if v.zoom>1.12 and v.mode!="drag":
			box(407,15,466,48,N,24)
			label("✓   Objective complete" if goal_complete else v.objective_text(),407,23,466,22,M)
		else:
			box(407,26,466,60,N,30)
			label("%02d    /    %s"%[v.level+1,C.MISSIONS[v.mission]],407,38,466,24)
			var badge=C.HEROES[g.hero]+"   /   "+C.MODES[g.difficulty].to_upper()
			if v.wall_height>0: badge+="   /   WALL"
			if v.siege:
				box(24,418,222,42,N,19)
				label("SIEGE   /   %d FLOORS"%v.tallest,24,426,222,18,Y)
			else:
				box(462,93,356,39,"0b1836ec",19)
				label(badge,462,99,356,18,Y if g.difficulty>=2 else M)
			var goal_y=94 if v.siege else 140
			box(440,goal_y,400,50,"081935eb",25)
			label("✓   Objective complete" if goal_complete else v.objective_text(),440,goal_y+8,400,22,"74f2bc" if goal_complete else W)
			if v.mode=="ready":
				box(926,99,327,47,"081935e8",22)
				crown(955,122,0.78,true)
				label("Crown earned" if g.crowns[v.level] else C.BONUSES[v.level%5],975,108,263,19,Y)
		if v.wind!=0:
			box(26,102,243,45,N,20)
			label("WIND   %s   %.2f"%["→" if v.wind>0 else "←",absf(v.wind)],26,108,243,22,M)
		btn("again","Retry",1004,26,138,N,60)
		btn("hold","II",1160,26,84,N,60)
		if v.mode in ["ready","fly"]:
			btn("zoom_in","+",27,183,90,N,58)
			btn("zoom_reset","%d%%"%roundi(v.zoom*100),27,256,90,B,58)
			btn("zoom_out","−",27,329,90,N,58)
		if v.mode=="ready" and g.precise:
			btn("fine","Drag mode",25,626,192,N,65)
			btn("down","−",236,626,71,B,65)
			box(317,626,132,65,N)
			label("ANGLE",317,632,132,14,M)
			label("%d°"%v.precision_angle,317,649,132,24)
			btn("up","+",460,626,71,B,65)
			btn("less","−",560,626,71,B,65)
			box(642,626,132,65,N)
			label("POWER",642,632,132,14,M)
			label("%d%%"%v.precision_power,642,649,132,24)
			btn("more","+",785,626,71,B,65)
			btn("shoot","FIRE    /    %d left"%v.shots,889,620,360,Y,72)
		else:
			box(27,625,200,65,N,30)
			label("%d   SHOT%s"%[v.shots,"" if v.shots==1 else "S"],27,640,200,24,W)
		if v.mode=="ready" and not g.precise:
			box(247,624,721,66,N,32)
			label(("All guards down   •   Finish the objective" if v.targets.is_empty() else "Pull left and down   •   Knock the guards off"),247,639,721,23,W)
			btn("fine","Fine aim",987,623,266,Y,66)
		elif v.mode=="drag":
			box(253,619,955,78,N,28)
			var power=v.pull.length()/2
			box(282,650,187,14,B,7)
			if power>0.04: box(282,650,187*power,14,Y,7)
			label("Pull farther to launch" if v.pull.x<0.42 else "%d%%    /    %d°    •    Release to fire"%[roundi(power*100),roundi(rad_to_deg(v.pull.angle()))],476,641,400,21,W)
			label("Return to start to cancel",871,643,325,18,M)
			draw_arc(v.anchor,27,0,TAU,30,Color("ffffffa8"),3,true)
			draw_line(v.anchor,v.anchor+Vector2(-v.pull.x,v.pull.y)*74,Color("ffffff90"),3,true)
		elif v.mode=="fly":
			box(263,629,555,55,N,26)
			label(C.HINTS[g.hero] if v.skill_ready else "Special move used",270,642,541,20,M)
			if v.skill_ready: btn("skill",C.MOVES[g.hero].to_upper(),853,608,394,Y,78)
			else: label(C.HEROES[g.hero],866,630,360,27)
		if v.pulse>0 and is_instance_valid(v.ball):
			var center=v.camera.unproject_position(v.ball.position)
			draw_arc(center,24+220*(1-v.pulse/0.36),0,TAU,64,Color(1,0.94,0.5,v.pulse*2.5),6,true)
		if v.stopped or (v.mode=="end" and v.delay<=0):
			buttons.clear()
			var final=v.level==99
			panel("Paused" if v.stopped else (("Campaign clear!" if final else "Tower cleared!") if v.won else "Try another angle"))
			var status=C.WORLDS[v.chapter]+"   /   "+C.MISSIONS[v.mission]
			if v.won and v.crown_reward>0: status="Crown earned   •   +%d bonus included"%v.crown_reward
			elif not v.won and not v.objective_done(): status=v.objective_text()
			elif v.won and g.crowns[v.level]==0: status="Replay for a crown   •   "+C.BONUSES[v.level%5]
			label(status,320,153,640,22,Y if v.crown_reward>0 else M)
			if v.won:
				for j in 3: star(Vector2(484+j*50,232),21,j<v.rating)
				label("+%d coins"%v.reward,615,207,240,30,Y)
			elif not v.stopped: label("Use a steeper angle to clear the wall." if v.wall_height>0 else "Try hitting the lowest supports.",320,207,640,22)
			if v.stopped:
				label("Break ice and brick. Tip stone and steel." if v.siege else "Pinch to zoom. Tap the percentage to reset.",320,209,640,22)
				btn("hold","Resume",384,282,512,Y,74)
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
		label("Procedural models and audio   •   ImageGen landscapes",320,230,640,21,M)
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
			if g.crowns[id]: crown(x+23,y+22,0.68,true)
			if g.medals[id]>0:
				var rank=g.medals[id]-1
				draw_circle(Vector2(x+149,y+23),15,Color([M,"9dbaff","ffa951","ff6995","58ffac"][rank]))
				label(["I","II","III","IV","V"][rank],x+131,y+12,36,16,N)
			if current: label("PLAY",x,y+46,174,17,N)
			else:
				for j in 3: star(Vector2(x+61+j*26,y+57),11,j<g.stars[id])
	box(148,559,984,116,N,28)
	btn("mode",C.MODES[g.difficulty]+"   ↻",166,573,197,R if g.difficulty>=3 else B,53)
	label("%d base shots   /   Tap to change"%(C.budget(w,g.difficulty)),154,638,220,15,M)
	btn("roster","Change hero",865,581,241,Y,66)
	label(C.HEROES[g.hero]+"   /   "+C.MOVES[g.hero],372,571,480,23,W)
	label(C.HINTS[g.hero],372,611,480,18,M)

func weather(v):
	if not v or v.region<9: return
	var clock=v.t
	for i in (72 if game.data.settings[4] else 26):
		var speed=0.6+0.16*(i%5)
		var x=i*191.7
		var y=i*73.4
		match v.region:
			9:
				var p=Vector2(fposmod(x-clock*161*speed,1280),fposmod(y+clock*704*speed,740)-20)
				draw_line(p,p+Vector2(-4,18)*speed,Color("bdeaff55"),1.4,true)
			10:
				var p=Vector2(fposmod(x+clock*65+32*sin(i+clock*speed),1280),fposmod(y+clock*62*speed,720))
				var d=Vector2.from_angle(i+clock*speed*2)*5
				draw_line(p-d,p+d,Color("ffad43ca" if i%2 else "f24521da"),3.5,true)
			11:
				var p=Vector2(fposmod(x-clock*13,1280),fposmod(y,510))
				var length=3+3*sin(clock*3+i)
				draw_line(p-Vector2.UP*length,p+Vector2.UP*length,Color("c8ffff91"),1.4)
				draw_line(p-Vector2.RIGHT*length,p+Vector2.RIGHT*length,Color("ffffffaa"),1.4)
			12:
				draw_circle(Vector2(fposmod(x+23*sin(i+clock),1280),fposmod(y+clock*78*speed,720)),2.8*speed,Color("ffffffbe"))
			13,14,15,16:
				var drift=clock*speed
				var p=Vector2(fposmod(x+sin(i+drift)*29+drift*9,1280),fposmod(y-drift*22,720))
				var size=1.7+sin(clock*2+i)
				var hue=Color(["ffdc81","97ffbc","d6ffff","ffae42"][v.region-13])
				if v.region==15: p.y=430+fposmod(p.y,178)
				draw_circle(p,size*2.7,Color(hue,0.13))
				draw_circle(p,size,Color(hue,0.8))

func crown(x,y,k,lit):
	var pts=PackedVector2Array()
	for p in [Vector2(-16,-10),Vector2(-8,-3),Vector2(0,-15),Vector2(8,-3),Vector2(16,-10),Vector2(12,8),Vector2(-12,8)]:
		pts.append(Vector2(x,y)+p*k)
	draw_colored_polygon(pts,Color(Y if lit else "526887"))
	draw_line(Vector2(x-11*k,y+12*k),Vector2(x+11*k,y+12*k),Color("ff9028" if lit else B),3*k)

func mission_board(g):
	var first=g.board_page*5
	var count=g.crowns.count(1)
	draw_texture_rect(vistas[first/20],Rect2(0,0,1280,720),false)
	box(0,0,1280,720,"061429cf",0)
	btn("menu","‹   Home",45,36,155,N,59)
	label("MISSIONS    /    "+C.WORLDS[first/20].to_upper(),216,25,680,32)
	label("Drop every guard and complete the listed objective",200,72,713,19,M)
	box(946,29,281,74,N,27)
	crown(987,66,1.22,true)
	label("%d / 100 crowns"%count,1011,49,198,22,Y)
	for j in 5:
		var id=first+j
		var y=122+j*91
		var goal=C.objective(id)
		var locked=id>g.unlocked
		var text_color="91a6c3" if locked else W
		box(119,y,1042,81,"102448f7",20)
		box(132,y+11,71,59,B,16)
		label("%02d"%(id+1),132,y+23,71,24,text_color)
		label(C.MISSIONS[goal],210,y+7,380,22,text_color)
		var task=["Drop every guard","Fly through the gold ring","Move the diamond roof","Dislodge %d beams"%(2+id/40),"Gold ring + diamond roof"][goal]
		label(task,209,y+42,382,17,M)
		crown(631,y+41,0.9,g.crowns[id]==1)
		label("Crown earned" if g.crowns[id] else C.BONUSES[id%5],654,y+25,253,19,Y if g.crowns[id] else text_color)
		if locked: label("Locked",923,y+24,206,21,text_color)
		else: btn("level"+str(id),"Replay" if g.stars[id] else "Play",923,y+10,206,B if g.stars[id] else Y,55)
	if first>0: btn("older","‹",15,294,83,B,91)
	if first<95: btn("newer","›",1181,294,83,B,91)
	box(120,587,1041,107,N,24)
	label("60 coins per crown   •   150 extra every five",136,598,634,21,Y)
	var rank=C.trail_rank(count)
	var track=C.TRAIL_NAMES[rank]+" trail"
	if rank+1<C.TRAIL_AT.size(): track+="    •    "+C.TRAIL_NAMES[rank+1]+" at "+str(C.TRAIL_AT[rank+1])
	label(track,142,641,412,19,M)
	for i in 5: crown(581+33*i,656,0.69,i<count%5 or count==100)
	btn("missing","Find next crown",797,607,330,B,61)
