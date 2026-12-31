extends Node3D
const Flight=preload("res://flight.gd")
const Art=preload("res://art.gd")
const CAPS=[20,20,15,10,5]
const DEFAULT={"cash":0,"best":0,"up":[0,0,0,0,0],"owned":[true,false,false],"skin":0,"tutorial":true,"settings":[true,true,true,true,true,true]}
var data=DEFAULT.duplicate(true)
var path="user://flight.cfg"
var art=Art.new()
var cam=Camera3D.new()
var hud=preload("res://hud.gd").new()
var music=AudioStreamPlayer.new()
var lion
var cobra
var glove
var flight=Flight.new()
var state="splash"
var previous="menu"
var back="menu"
var time=0.0
var meter=0.0
var timer=0.0
var message=""
var fade=0.0
var record=false
var cooldown=0.0
var blocks={}
var props={}
var particles=[]
var testing=false
var valley
var board_page=0
var course=0
const Roster=preload("res://campaign.gd")
var roster_origin="menu"
var hero=0
var chapter=0
var stars=PackedInt32Array()
var crowns=PackedByteArray()
var medals=PackedByteArray()
var unlocked=0
var difficulty=1
var scenery_id=0
var precise=false
var notice=""
var notice_time=0.0
func notify_player(text):
	notice=text
	notice_time=1.6
func reset_campaign():
	scenery_id=0
	precise=false
	difficulty=1
	stars.resize(100)
	stars.fill(0)
	crowns.resize(100)
	crowns.fill(0)
	medals.resize(100)
	medals.fill(0)
	unlocked=0
	hero=0
	course=0
	chapter=0
func refresh_valley():
	if is_instance_valid(valley):
		valley.visible=false
		valley.queue_free()
		valley=null
	art.visible=state not in ["menu","splash","sling","studio","themes","roster"]
	cam.current=art.visible
	if not art.visible:
		valley=preload("res://sling.gd").new()
		add_child(valley)
		valley.setup(self,unlocked if state!="sling" else course,state!="sling")

var palette=[["ef3045","192b53","ffbe22"],["1aa9ff","4935ab","26faff"],["feaa16","96224d","ff6677"]]

func _ready():
	reset_campaign()
	testing="--test" in OS.get_cmdline_user_args()
	if testing: path="user://test.cfg"
	else: read_save()
	add_child(art)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("72c8f4")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("fffaff")
	env.ambient_light_energy=0.63
	cam.environment=env
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation_degrees.x=-6
	var vista=MeshInstance3D.new()
	var material=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture=preload("res://valley.png")
	vista.mesh=QuadMesh.new()
	vista.mesh.size=Vector2(1.78,1)
	vista.material_override=material
	vista.name="Vista"
	cam.add_child(vista)
	vista.position.z=-40
	cam.size=6
	cam.position=Vector3(-2,3,14)
	vista.scale=Vector3.ONE*6
	add_child(cam)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-37,-28,0)
	sun.light_energy=0.88
	add_child(sun)
	for bus in ["Music","Effects","Voices"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	for i in 10:
		var player=AudioStreamPlayer.new()
		add_child(player)
		fx_players.append(player)
	AudioServer.add_bus_effect(0,AudioEffectHardLimiter.new())
	add_child(music)
	music.bus="Music"
	music.volume_db=-10
	music.finished.connect(func(): music.play())
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.game=self
	actors()
	settings()
	change("splash")

func actors():
	for n in [lion,cobra,glove.get_parent() if glove else null]:
		if n: n.queue_free()
	var c=palette[data.skin]
	lion=art.fighter(true,c[0],c[1])
	lion.rotation_order=EULER_ORDER_ZYX
	cobra=art.fighter(false,Art.INK,Art.GREEN)
	glove=art.glove_machine(c[0])
	cobra.position=Vector3(-2.94,1,0)
	cobra.rotation.y=0.48

func save():
	var cfg=ConfigFile.new()
	cfg.set_value("save","game",data)
	cfg.set_value("towers","stars",stars)
	cfg.set_value("towers","medals",medals)
	cfg.set_value("towers","crowns",crowns)
	cfg.set_value("towers","hero",hero)
	cfg.set_value("towers","scenery",scenery_id)
	cfg.set_value("towers","precise",precise)
	cfg.set_value("towers","difficulty",difficulty)
	return cfg.save(path)

func read_save():
	var cfg=ConfigFile.new()
	data=DEFAULT.duplicate(true)
	if cfg.load(path)!=OK: return
	var d=cfg.get_value("save","game",{})
	if not d is Dictionary: return
	for key in DEFAULT:
		if typeof(d.get(key))!=typeof(DEFAULT[key]): return
		if DEFAULT[key] is Array:
			if d[key].size()!=DEFAULT[key].size(): return
			for i in d[key].size():
				if typeof(d[key][i])!=typeof(DEFAULT[key][i]): return
	if d.skin<0 or d.skin>2 or not d.owned[d.skin] or d.cash<0 or d.best<0: return
	for i in 5:
		if d.up[i]<0 or d.up[i]>CAPS[i]: return
	data=d
	reset_campaign()
	var saved=cfg.get_value("towers","stars",PackedInt32Array())
	if saved is PackedInt32Array and saved.size()==100:
		for i in 100:
			if saved[i]<1 or saved[i]>3: break
			stars[i]=saved[i]
			unlocked=mini(99,i+1)
	var badges=cfg.get_value("towers","medals",PackedByteArray())
	if badges is PackedByteArray and badges.size()==100:
		for i in 100:
			if stars[i]>0: medals[i]=clampi(badges[i],0,5)
	var collected=cfg.get_value("towers","crowns",PackedByteArray())
	if collected is PackedByteArray and collected.size()==100:
		for i in 100:
			if stars[i]>0 and collected[i]==1: crowns[i]=1
	var challenge=cfg.get_value("towers","difficulty",1)
	if challenge is int: difficulty=clampi(challenge,0,4)
	var selected=cfg.get_value("towers","hero",0)
	if selected is int: hero=clampi(selected,0,Roster.HEROES.size()-1)
	var theme_id=cfg.get_value("towers","scenery",0)
	if theme_id is int: scenery_id=clampi(theme_id,0,preload("res://campaign.gd").SCENES.size()-1)
	var control=cfg.get_value("towers","precise",false)
	if control is bool: precise=control
	course=unlocked
	chapter=course/20

func settings():
	Engine.max_fps=60 if data.settings[5] else 30
	get_viewport().scaling_3d_scale=1.0 if data.settings[4] else 0.75
	for i in 3: AudioServer.set_bus_mute(AudioServer.get_bus_index(["Music","Effects","Voices"][i]),not data.settings[mini(1,i)])

	if not data.settings[1]:
		for player in fx_players: player.stop()

var fx_players=[]
var fx_streams={}
var fx_next={}
var fx_time=0.0
var fx_index=0

# Separate clocks and pitches keep playback independent of gameplay RNG.
func sound(id, pitch=1.0, gain=0.0, interval=0.06):
	if testing or not data.settings[1] or fx_time<fx_next.get(id,0.0): return
	fx_next[id]=fx_time+interval
	if not fx_streams.has(id): fx_streams[id]=load("res://"+id+".wav")
	var player=fx_players[fx_index]
	fx_index=(fx_index+1)%fx_players.size()
	player.stream=fx_streams[id]
	player.bus="Voices" if id=="voice" else "Effects"
	player.volume_db=-7+gain
	player.pitch_scale=pitch
	player.play()

func change(s):
	notice_time=0
	hud.buttons.clear()
	hud.clear_gesture()
	state=s
	refresh_valley()
	timer=0
	fade=0
	if s in ["menu","aim","splash","guide"]:
		flight=Flight.new()
		flight.hit.connect(impact)
		reset_props()
		meter=0
	if not testing:
		var track=load("res://play.wav" if s in ["aim","fly","punch","pause","sling"] else "res://menu.wav")
		if music.stream!=track:
			music.stream=track
			music.play()
	hud.queue_redraw()

func cost(i): return roundi(100*pow(1.35,data.up[i]))

func act(key):
	if key in ["zoom_in","zoom_out","zoom_reset"]:
		if state=="sling":
			sound("tick",0.85 if key=="zoom_out" else 1.2)
			valley.change_zoom({"zoom_in":1.2,"zoom_out":1/1.2,"zoom_reset":0}[key])
		return
	if key in ["up","down","more","less","fine","shoot","skill","cancelshot"]:
		if state=="sling" and valley:
			if key in ["up","down","more","less","fine"] and valley.mode=="ready" and not valley.stopped:
				sound("tick",0.9 if key in ["down","less"] else 1.12)
			valley.control(key)
		return
	if cooldown>0: return
	cooldown=0.16
	if key in ["leftHero","rightHero","choose","mode","siege"] or key.begins_with("hero") or key.begins_with("sky"):
		sound("select")
	elif key not in ["boost","launch","set1"]: sound("tap")
	match key:
		"roster":
			roster_origin=state
			change("roster")
		"choose": change(roster_origin)
		"missions":
			board_page=unlocked/5
			change("missions")
		"older": board_page=maxi(0,board_page-1)
		"newer": board_page=mini(19,board_page+1)
		"missing":
			for i in range(unlocked+1):
				if crowns[i]==0:
					board_page=i/5
					return
			notify_player("All available crowns collected")
		"studio","themes": change(key)
		"leftHero","rightHero":
			hero=posmod(hero+(1 if key=="rightHero" else -1),Roster.HEROES.size())
			refresh_valley()
			save()
		"sling","again": change("sling")
		"next":
			if course==99:
				change("map")
			else:
				course=mini(unlocked,course+1)
				chapter=course/20
				change("sling")
		"map":
			chapter=course/20
			change("map")
		"siege":
			difficulty=4
			chapter=unlocked/20
			save()
			change("map")
			notify_player("Siege   •   Target red brick and ice")
		"mode":
			difficulty=(difficulty+1)%5
			notify_player(["I   Casual   •   Long guide","II   Classic   •   World finale walls","III   Expert   •   Wind shifts every shot","IV   Legend   •   High walls and shifting wind","V   Siege   •   Aim at the lower floors"][difficulty])
			save()
		"west": chapter=maxi(0,chapter-1)
		"east": chapter=mini(4,chapter+1)
		"continue":
			course=unlocked
			chapter=course/20
			change("sling")
		"hold":
			valley.toggle_pause()
		"play": change("guide" if data.tutorial else "aim")
		"skip":
			data.tutorial=false
			save()
			change("aim")
		"launch":
			if state!="aim": return
			change("punch")
			sound("jump")
		"boost":
			if state=="fly": flight.boost()
		"pause":
			previous=state
			change("pause")
		"resume": change(previous)
		"settings","shop","upgrade":
			back=state
			change(key)
		"back": change(back)
		"wipe":
			reset_campaign()
			data=DEFAULT.duplicate(true)
			actors()
			save()
			settings()
			change("menu")
		"cancel": change("settings")
		"credits","reset","menu","aim": change(key)
		"return": change("settings")
		_:
			if key.begins_with("level"):
				var id=int(key.substr(5))
				if id>=0 and id<=unlocked:
					course=id
					change("sling")
				else: sound("denied")
				return
			var i=int(key.right(1))
			if key.begins_with("sky"):
				var sky=key.substr(3)
				if not sky.is_valid_int() or int(sky)<0 or int(sky)>=Roster.SCENES.size(): return
				scenery_id=int(sky)
				save()
				change("menu")
				return
			if key.begins_with("hero"):
				var index=key.substr(4)
				if not index.is_valid_int() or int(index)<0 or int(index)>=Roster.HEROES.size(): return
				hero=int(index)
				if state in ["roster","studio","menu"]: refresh_valley()
				save()
				return
			if key.begins_with("buy"):
				if data.up[i]>=CAPS[i]:
					sound("denied")
					notify_player("Maximum level reached")
					return
				if data.cash<cost(i):
					sound("denied")
					notify_player("Need %d more coins"%(cost(i)-data.cash))
					return
				data.cash-=cost(i)
				data.up[i]+=1
				sound("win")
			elif key.begins_with("kit"):
				if not data.owned[i]:
					if data.cash<150:
						sound("denied")
						notify_player("Need %d more coins"%(150-data.cash))
						return
					data.cash-=150
					data.owned[i]=true
				sound("select",1.22)
				data.skin=i
				actors()
				if state=="studio": refresh_valley()
			elif key.begins_with("set"):
				data.settings[i]=not data.settings[i]
				settings()
				if i==1: sound("select")
			save()

const ITEM_FX=["spring","horn","horn","horn","wind","spring","boost","coin","magnet","select","splash","sand","spring","pop","ring"]
const ITEM_PITCH=[1.0,0.8,0.65,1.28,1.0,1.25,1.0,1.0,1.0,0.8,1.0,1.0,0.67,1.0,1.0]
func impact(k):
	message=Flight.ITEMS[k] if k>=0 else "Bounce!"
	fade=0.58
	if k<0: sound("hit",1.0,-2,0.13)
	else:
		sound(ITEM_FX[k],ITEM_PITCH[k],-2 if k==7 else 0)
	if data.settings[2] and k!=7 and OS.get_name()=="Android": Input.vibrate_handheld(22)
	for i in 7:
		var a=TAU*i/7
		var p=art.shape(art,Art.GOLD if i%2 else Art.WHITE,lion.position.x,lion.position.y,1,0.14,0.14,0.14,1)
		particles.append([p,Vector3(cos(a),sin(a),0)*4,0.33])

func reset_props():
	for n in props.values(): n.queue_free()
	props.clear()
	for p in particles: p[0].queue_free()
	particles.clear()

func _physics_process(dt):
	fx_time+=dt
	notice_time=maxf(0,notice_time-dt)
	cooldown=maxf(0,cooldown-dt)
	timer+=dt
	if valley: valley.tick(dt)
	if state=="splash" and timer>1: change("menu")
	if state=="aim": meter=1-absf(fmod(timer*1.34,2)-1)
	if state=="punch" and timer>=0.23:
		flight.launch(meter,data.up,randi())
		change("fly")
		impact(-1)
		sound("release",0.9+meter*0.25)
		message="PERFECT!" if meter>=0.92 else "Lift off!"
	if state=="fly":
		flight.step(dt)
		if flight.done:
			record=int(flight.pos.x)>data.best
			data.best=maxi(data.best,int(flight.pos.x))
			data.cash+=flight.payout()
			save()
			sound("sand")
			change("result")
			sound("win" if record else "voice")

func scenery():
	var i0=roundi(cam.position.x/6)
	for i in blocks.keys():
		if abs(i-i0)>3:
			blocks[i].queue_free()
			blocks.erase(i)
	for i in range(i0-3,i0+4):
		if not blocks.has(i): blocks[i]=art.block(i)
	var seen={}
	for item in flight.objects:
		var at=item[1]
		if absf(at.x-cam.position.x)>cam.size+2: continue
		seen[at]=true
		if not props.has(at):
			props[at]=art.prop(item[0])
			props[at].position=Vector3(at.x,at.y,0)
		if item[0]==7: props[at].rotation.y=sin(time*4+at.x)
	for at in props.keys():
		if not seen.has(at):
			props[at].queue_free()
			props.erase(at)

func _process(dt):
	hud.queue_redraw()
	if valley: return
	if state in ["pause","settings","credits","reset"] and lion.is_inside_tree(): return
	time+=dt
	fade=maxf(0,fade-dt)
	var flying=state=="fly"
	var run=flying or state=="result"
	var home=state in ["splash","menu","upgrade","shop","guide"]
	var p=flight.pos if run else Vector2.ZERO
	var strike=clampf(timer*4.5,0,1) if state=="punch" else maxf(0,1-timer*6) if flying else 0.0
	glove.position.x=strike*0.85
	lion.position=Vector3(p.x,p.y+1,0)
	lion.rotation.y=0.41 if not flying else 1.23
	lion.rotation.z=0
	if flying:
		lion.rotation.z=-1.40+flight.vel.angle()*0.72 if p.y>0.28 else -p.x*1.4
		if p.y>0.55 and flight.vel.y<0 and flight.bounces>0: lion.rotation.z-=TAU*smoothstep(0,0.48,-flight.vel.y/20)
		if Engine.get_process_frames()%3==0:
			var trail=art.shape(art,palette[data.skin][2],p.x-0.83,p.y+1,0,0.76,0.16,0.17)
			particles.append([trail,Vector3(-2,0,0),0.25])
	art.pose(lion,time,flying,strike,state=="result" and record)
	art.pose(cobra,time,false,strike)
	for i in range(particles.size()-1,-1,-1):
		var bit=particles[i]
		bit[0].position+=bit[1]*dt
		bit[0].scale*=exp(-dt*5)
		bit[2]-=dt
		if bit[2]<=0:
			bit[0].queue_free()
			particles.remove_at(i)
	var size_target=5.45 if home else 6.5
	if flying: size_target=clampf(7+p.y*0.64,7,15)
	var center=Vector3(-3.55,3.1,14) if home else Vector3(-0.35,2.96,14)
	if run: center=Vector3(p.x+(size_target*0.36 if flying else -1.65),maxf(3.38,p.y+2.4),14)
	var a=1-exp(-dt*9) if flying else 1.0
	cam.size=lerpf(cam.size,size_target,a)
	cam.get_node("Vista").scale=Vector3.ONE*cam.size
	cam.position=cam.position.lerp(center,a)
	cam.h_offset=sin(time*98)*0.05 if data.settings[3] and fade>0.43 and message!="Coin" else 0
	scenery()

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and hud:
		hud.go_back()

	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and state=="sling" and valley and not valley.stopped:
		hud.clear_gesture()
		cooldown=0
		act("hold")
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and state in ["aim","fly"]:
		previous=state
		change("pause")

func _exit_tree():
	music.stop()
	music.stream=null
	for player in fx_players:
		player.stop()
		player.stream=null
	fx_streams.clear()
