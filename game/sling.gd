extends "res://art.gd"

var game
const ORIGIN=Vector3(3.74,3.74,0)
const TEAL="00b7ad"
const HONEY="d07429"
const Campaign=preload("res://campaign.gd")
var chapter=0
var max_shots=3
var rating=0
var reward=0
var wind=0.0
var level=0
var lion
var sap
var fork
var camera
var ropes=[]
var targets=[]
var shards=[]
var tumbling=[]
var pouch
var sun_glints=[]
var streak=[]
var saved_motion={}
var eyes=[]
var ball
var mode="ready"
var pull=Vector2.ZERO
var anchor=Vector2.ZERO
var shots=3
var score=0
var t=0.0
var age=0.0
var kick=0.0
var flourish=0.0
var delay=0.0
var won=false
var stopped=false
var home=false
var trail=[]
var world
var coast

func setup(g,idx,menu=false):
	game=g
	siege=g.difficulty==4 and not menu
	level=idx
	chapter=level/20
	region=chapter if game.scenery_id==0 else 4+game.scenery_id
	max_shots=Campaign.budget(chapter,g.difficulty)
	mission=Campaign.objective(level)
	if mission in [2,3,4]: max_shots+=1
	shots=max_shots
	if chapter>=2 and level%20>=5: wind=(-1 if level%2 else 1)*(chapter-1)*0.55
	if g.difficulty>=2: update_wind()
	home=menu
	camera=Camera3D.new()
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=9
	camera.position=Vector3(8,4.5,18)
	camera.current=true
	camera.environment=g.cam.environment
	coast=MeshInstance3D.new()
	coast.mesh=QuadMesh.new()
	coast.mesh.size=Vector2(17.6,9.90)
	var bg=StandardMaterial3D.new()
	bg.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	bg.albedo_texture=preload("res://valley.png")
	if region>0:
		bg.albedo_texture=preload("res://worlds.png") if region<=4 else preload("res://skies.png")
		if region>8: bg.albedo_texture=preload("res://seasons.png")
		if region>12: bg.albedo_texture=preload("res://festival.png")
		bg.uv1_scale=Vector3(0.49,0.49,1)
		bg.uv1_offset=Vector3(0.005+0.5*((region-1)%2),0.005+0.5*(((region-1)%4)/2),0)
	coast.material_override=bg
	coast.position=Vector3(8,4.55,-11)
	add_child(coast)
	var c=g.palette[g.data.skin]
	lion=fighter(true,c[0],c[1]) if g.hero==0 or g.hero>=5 else human(true,g.hero,c[0])
	outfit(lion,c)
	rig()
	model_details()
	if g.hero>=5: family_model(g.hero)
	lion.rotation_order=EULER_ORDER_ZYX
	sap=fighter(false,INK,GREEN)
	sap.rotation.y=0.51
	sap.scale=Vector3.ONE*0.76
	sap.position=Vector3(1.23,2.12,0)
	sap.get_node("Body/Head").scale=Vector3.ONE*1.17
	for eye in lion.get_node("Body/Head").get_children():
		if eye is MeshInstance3D and eye.position.y>0 and eye.position.y<0.09 and eye.position.z>0.43 and eye.scale.x<0.3:
			eyes.append([eye,eye.scale.y])
	studio=home
	if studio:
		sap.visible=false
		preview()
		return
	if game.precise: set_precision()
	fork=joint(self,ORIGIN.x,1.34)
	wood(fork,0,0.52,0,0.45,1.47,0)
	for s in [-1,1]:
		var tine=joint(fork,s*0.64,1.87,0)
		tine.rotation.z=-s*0.54
		wood(tine,0,0,0,0.37,2.22,0)
		for i in 5: shape(tine,TEAL if i>1 else GOLD,0,0.48+i*0.095,0,0.52,0.14,0.52)
		ropes.append(shape(self,RED,0,0,0,1,1,1,2))
	for i in 5: shape(fork,TEAL if i%3 else GOLD,0,i*0.105,0,0.67,0.17,0.67)
	pouch=joint(self)
	shape(pouch,"ad172d",0,0,0,1.04,0.38,0.79)
	shape(pouch,RED,0,0.045,0.26,0.97,0.28,0.44)
	for side in [-1,1]:
		shape(pouch,GOLD,side*0.36,0.08,0.44,0.12,0.12,0.05)
	var colors=Campaign.TRAILS[Campaign.trail_rank(game.crowns.count(1))]
	for i in 9:
		var spark_color=c[2] if i%2 else WHITE
		if colors.size()>0: spark_color=colors[i%colors.size()]
		streak.append(shape(self,spark_color,0,0,0,0.05,0.05,0.05))
	for i in [27,19,11,7,9][game.difficulty]:
		trail.append(shape(self,WHITE,0,0,0,0.1,0.1,0.1))
	world=joint(self)
	island(1.7,7.8,1.35)
	island(13.8,9.8,1.35)
	palm(-0.16,1.36,-2,1.08)
	if not siege: palm(16.17,1.34,-2,0.83)
	for x in [1.23,ORIGIN.x]:
		shape(self,"427b22",x,1.36,1.85,1.37,0.12,0.13)
	for j in 14:
		var glint=shape(self,"fff4bf",0,0,-0.5,0.09,0.09,0.09,1)
		sun_glints.append(glint)
	if siege:
		build_keep()
		for node in world.get_children():
			if node is RigidBody3D: node.freeze=true
		camera.size=15.2
		camera.position=Vector3(9.6,6.22,18)
	else: build()
	setup_mission()
	if game.difficulty>=3 or (game.difficulty==2 and level%5==4) or (game.difficulty==1 and level%20==19): rampart()
	pose_all(0.01)

func wood(n,x,y,z,w,h,a):
	var log=shape(n,HONEY,x,y,z,w,h,w,2,a)
	shape(log,"f8a744",-0.19,0,0.465,0.16,0.97,0.05)
	shape(log,"aa4b24",0.26,0.01,0.427,0.06,0.87,0.04)

func palm(x,y,z,s):
	var tree=joint(self,x,y,z)
	if region in [9,10,13,14,16]: return
	if region in [2,7,12]:
		for i in 5: shape(tree,"f7ffff" if i%2 else "236598",0,1+i*0.89,0,3.3-i*0.5,2.1,2,3)
		return
	if region in [4,6,11]:
		for i in 3: shape(tree,["411c79","61ffff","c05eff"][i],0,1.47+i*0.69,0,1.35-i*0.41,4.6+i*0.54,1.4,3)
		return
	tree.scale=Vector3.ONE*s
	for i in 10:
		shape(tree,"995531" if i%2 else "bc7637",sin(i*0.32)*0.35,0.26+i*0.49,0,0.4-i*0.015,0.57,0.34,2)
	for i in 9:
		var leaf=joint(tree,0.14,4.9)
		leaf.rotation.y=i*2.4
		leaf.rotation.z=0.32+0.4*sin(i*4)
		for j in 4:
			shape(leaf,["23a955","83cf30","11834d"][i%3],0.38+j*0.54,-j*j*0.13,0,1.25-j*0.14,0.32,0.93-j*0.15,0,-j*0.41)
	for i in 3: shape(tree,"854224",-0.23+i*0.32,4.8+sin(i*3)*0.4,0.37,0.47,0.58,0.5)

func island(x,w,h):
	var tint=Campaign.LAND[region]
	var base=StaticBody3D.new()
	world.add_child(base)
	base.position=Vector3(x,h-1,0)
	collider(base,Vector3(w,2,3))
	shape(base,"91442c",0,-2.22,0,w,5.98,2.7,1)
	shape(base,tint[1],0,0.78,0,w,0.37,3,1)
	for i in 13:
		var u=(i-6)*w/13
		shape(base,tint[2],u,-0.1,1.42,w/10,1.57,0.5,1,sin(i*5)*0.13)
		shape(base,tint[1],u,0.68,1.56,1.13,0.54+0.18*sin(i*7),0.44)
		shape(base,tint[0],u,0.87,1.64,1.16,0.35,0.48)
		if i%4==1:
			for j in 5: shape(base,"3b9224",u,1.08,1.73,0.13,0.58,0.11,3,j*0.51-1)
			for j in 5: shape(base,tint[3],u+0.11*sin(j*1.257),1.25+0.11*cos(j*1.257),1.83,0.19,0.19,0.09)
			shape(base,GOLD,u,1.25,1.91,0.14,0.14,0.1)

func collider(n,dimensions):
	var hitbox=CollisionShape3D.new()
	hitbox.shape=BoxShape3D.new()
	hitbox.shape.size=dimensions
	n.add_child(hitbox)

func rigid(x,y,m):
	var b=RigidBody3D.new()
	world.add_child(b)
	b.position=Vector3(x,y,0)
	b.axis_lock_linear_z=true
	b.axis_lock_angular_x=true
	b.axis_lock_angular_y=true
	b.mass=m
	b.linear_damp_mode=RigidBody3D.DAMP_MODE_REPLACE
	b.linear_damp=0
	b.continuous_cd=true
	return b

func beam(x,y,w,h,ice,kind=""):
	if kind!="":
		masonry(x,y,w,h,kind)
		return
	var braced=game.difficulty>=2 and h>w and not ice
	var b=rigid(x,y,1.62 if braced else (0.72 if ice else 1.12))
	collider(b,Vector3(w,h,0.78))
	supports.append({"body":b,"ice":ice,"kind":"ice" if ice else "wood","size":Vector3(w,h,0.78),"velocity":Vector3.ZERO,"damage":0.0})
	shape(b,"1edfeb" if ice else HONEY,0,0,0,w,h,0.78,1)
	shape(b,"a8ffff" if ice else "ffa245",0,0,0.4,w*0.88,h*0.91,0.04,1)
	if ice:
		shape(b,"32bce2",0,0,0.44,w*0.76,h*0.82,0.04,1)
		shape(b,WHITE,-w*0.12,h*0.14,0.47,w*0.09,h*0.37,0.04,1,-0.4)
	else:
		for s in [-1,1]: shape(b,"884525",s*w*0.41,0,0.45,0.09,0.09,0.05)
		if braced:
			for side in [-1,1]:
				shape(b,"344561",0,h*0.32*side,0.48,w*1.04,0.15,0.055,1)
				shape(b,"c7ecff",0,h*0.32*side,0.52,0.074,0.074,0.05)

func human(hero,variant,glove=RED):
	var n=joint(self)
	var skin=["ffb480","b86a45","ea9360"][variant%3]
	var coat=([TEAL,"fd633c"][variant%2] if hero else ["943ee9","e62655","1e51ba","aa235b","e12783"][chapter])
	var body=joint(n)
	body.name="Body"
	var head=joint(body,0,0.66,0)
	head.name="Head"
	shape(body,coat,0,0,0,0.86,1,0.62)
	shape(body,INK,0,-0.32,0,0.81,0.22,0.62,2)
	shape(body,GOLD,0,-0.31,0.33,0.2,0.18,0.07,1)
	shape(body,GOLD,0,0.31,0,0.91,0.18,0.71,2)
	shape(head,skin,0,0,0,1.16,1.08,1.02)
	shape(head,INK,0,0.22,-0.11,1.27,1.08,1.07)
	shape(head,coat,0,0.41,0,1.36,0.88,1.28)
	shape(head,INK,0,0.32,0.02,1.34,0.16,1.32,2)
	shape(head,GOLD,0,0.45,0.63,0.24,0.23,0.07,1,0.79)
	if variant%2:
		shape(head,INK,-0.53,0.56,-0.32,0.62,0.79,0.62)
		shape(head,GOLD,-0.47,0.42,-0.28,0.6,0.15,0.56,2)
	else:
		shape(head,coat,0,0.28,0.52,1.34,0.13,0.65)
	if not hero:
		shape(head,INK,0,0.04,0.45,1.03,0.43,0.21)
	for s in [-1,1]:
		shape(head,skin,s*0.54,-0.04,0,0.21,0.3,0.18)
		shape(head,WHITE,s*0.22,0.04,0.55,0.23,0.25,0.06)
		shape(head,INK,s*0.21,0.044,0.59,0.13,0.18,0.05)
		shape(head,INK,s*0.22,0.19,0.54,0.28,0.065,0.068,0,s*0.22)
		var arm=joint(body,s*0.4,0.16,0)
		arm.name="Arm"+str(s)
		shape(arm,coat,0,-0.17,0,0.33,0.52,0.34)
		shape(arm,glove if hero else INK,0,-0.47,0.16,0.44,0.43,0.44)
		var leg=joint(n,s*0.21,-0.37,0)
		leg.name="Leg"+str(s)
		shape(leg,INK,0,-0.22,0,0.34,0.51,0.39)
		shape(leg,coat,0,-0.45,0.09,0.41,0.32,0.58)
		shape(leg,WHITE,0,-0.56,0.09,0.4,0.08,0.6,2)
	shape(head,"813736",0,-0.215,0.48,0.22,0.054,0.045,0,0.12)
	return n

func defender(x,y):
	var b=rigid(x,y+0.59,0.62)
	collider(b,Vector3(0.66,1.16,0.75))
	var actor=human(false,level+targets.size())
	actor.reparent(b,false)
	actor.scale=Vector3.ONE*0.46
	actor.position.y=-0.12
	actor.rotation.y=-0.3
	targets.append([b,b.position,actor])

func build():
	var plan=Campaign.layout(level)
	var count=plan.size()
	var unit=level%20
	var gap=2.08 if count==3 else 2.67+0.24*(unit%3)
	var center=12.68+0.11*((unit*3+chapter)%5)
	var span=0.72 if count==3 else (0.86 if count==2 else 1.27)
	for j in count:
		var x=center+(j-(count-1)*0.5)*gap
		var y=1.35
		var floors=plan[j]
		for i in floors:
			var height=0.99+0.067*((unit+j*3+chapter*2+i)%5)
			var wide=span-0.09*i
			var solo=(unit+j+i)%4==0 and i==floors-1
			var offset=0.13*sin(level*2+j*3+i)
			if solo:
				beam(x,y+height/2,0.57,height,chapter<3)
			else:
				for s in [-1,1]:
					beam(x+wide*s,y+height/2,0.32+0.023*chapter,height,(unit+j+i+s+chapter)%3!=0)
			y+=height
			beam(x+offset,y+0.135,wide*2+0.43,0.27,unit%5==3 and i==0)
			y+=0.27
		roofs.append(supports.back().body)
		defender(x+0.14*cos(level+j),y)
		if count==1 and unit>4:
			defender(x+0.86,y)
	if chapter>=2 and unit%4==3:
		var h=0.65+0.21*chapter
		beam(9.32,1.35+h/2,0.39,h,true)

func speed():
	return Vector3(pull.x*6.9,pull.y*6.9,0)

func pointer(e):
	if stopped or game.precise or mode!="ready": return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			anchor=e.position
			mode="drag"
			game.sound("draw")

func drag(e):
	if stopped or mode!="drag": return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		var v=(anchor-e.position)/74
		pull=Vector2(clampf(v.x,0,2),clampf(-v.y,-0.35,1.5)).limit_length(2)
	if e is InputEventMouseButton and not e.pressed:
		if e.button_index!=MOUSE_BUTTON_LEFT: return
		if pull.x<0.42:
			mode="ready"
			pull=Vector2.ZERO
		else: fire()

func fire():
	if siege and shots==max_shots:
		for node in world.get_children():
			if node is RigidBody3D:
				node.freeze=false
				node.sleeping=true
	last_pull=pull
	for n in previous_path: n.free()
	previous_path.clear()
	for dot in trail:
		if dot.visible: previous_path.append(shape(self,"ffbd35",dot.position.x,dot.position.y,-0.2,0.068,0.068,0.068))
	shots-=1
	mode="fly"
	age=0
	kick=1
	game.sound("release",0.8+pull.length()*0.2)
	ball=rigid(ORIGIN.x-pull.x,ORIGIN.y-pull.y,3.9)
	var hitbox=CollisionShape3D.new()
	hitbox.shape=SphereShape3D.new()
	hitbox.shape.radius=0.48
	ball.add_child(hitbox)
	ball.linear_velocity=speed()
	ball.constant_force=Vector3.RIGHT*wind*ball.mass
	ball.contact_monitor=true
	ball.max_contacts_reported=6
	ball.body_entered.connect(impact)

func impact(_body):
	if not ball or ball.linear_velocity.length()<2: return
	game.sound("steel" if _body.get_meta("material","")=="steel" else "hit",1.0,-1,0.12)
	flourish=0.26
	burst(ball.position,TEAL)
	if game.data.settings[2] and OS.get_name()=="Android": Input.vibrate_handheld(24)

func burst(at,c):
	for i in 14:
		var p=shape(self,GOLD if i%2 else c,at.x,at.y,1.4,0.12,0.18,0.12,1)
		shards.append([p,Vector3(cos(i*2.4),sin(i*2.4),0)*(2+i%5),0.63])

func finish(success):
	mode="end"
	won=success
	delay=0.8
	game.sound("win" if success else "voice")
	if success:
		rating=clampi(4-(max_shots-shots),1,3)
		reward=30+shots*10+chapter*5+game.difficulty*10
		if bonus_met() and game.crowns[level]==0:
			game.crowns[level]=1
			crown_reward=60+(150 if game.crowns.count(1)%5==0 else 0)
			reward+=crown_reward
		game.data.cash+=reward
		game.stars[level]=maxi(rating,game.stars[level])
		if game.difficulty+1>game.medals[level]:
			reward+=game.difficulty*25
			game.data.cash+=game.difficulty*25
			game.medals[level]=game.difficulty+1
		game.unlocked=maxi(game.unlocked,mini(99,level+1))
		game.save()

func tick(dt):
	if stopped: return
	t+=dt
	if studio:
		showcase(dt)
		return
	if shots<max_shots and mode!="end": stress(dt)
	pulse=maxf(0,pulse-dt)
	age+=dt
	kick=maxf(0,kick-dt*2.6)
	flourish=maxf(0,flourish-dt)
	if delay>0 and delay<=dt and crown_reward>0: game.sound("crown")
	delay=maxf(0,delay-dt)
	for i in range(shards.size()-1,-1,-1):
		var p=shards[i]
		p[0].position+=p[1]*dt
		p[1].y-=12*dt
		p[0].rotation.z+=dt*10
		p[2]-=dt
		if p[2]<0:
			p[0].queue_free()
			shards.remove_at(i)
	for i in range(tumbling.size()-1,-1,-1):
		var falling=tumbling[i]
		falling[1].y-=23*dt
		falling[0].position+=falling[1]*dt
		falling[0].rotation.z+=dt*falling[2]
		falling[0].scale*=exp(-dt*0.82)
		if falling[0].position.y < -1:
			falling[0].queue_free()
			tumbling.remove_at(i)
	for i in range(targets.size()-1,-1,-1):
		var a=targets[i]
		var alarm=clampf(a[0].linear_velocity.length()*0.21+absf(a[0].rotation.z),0,1)
		pose(a[2],t+a[1].x,false,alarm,alarm>0.6)
		a[2].get_node("Body").rotation.z=-clampf(a[0].rotation.z,-0.37,0.37)
		if mode!="end" and shots<max_shots and a[1].y-a[0].position.y>0.68:
			burst(a[0].position,WHITE)
			a[2].reparent(self)
			a[2].position.z=2.1
			tumbling.append([a[2],a[0].linear_velocity.limit_length(6)+Vector3.UP*1.4,clampf(a[0].angular_velocity.z,-9,9)])
			a[0].queue_free()
			targets.remove_at(i)
			game.sound("drop",1.0+score*0.1)
			score+=1
	if mode!="end":
		update_mission()
		if targets.is_empty() and objective_done(): finish(true)
	if mode=="fly" and age>2.45 and (age>4.6 or ball.position.y<0 or ball.linear_velocity.length()<0.75 or ball.position.x>17):
		if shots==0:
			if age<5.5 and targets.any(func(a): return a[0].linear_velocity.length()>0.35):
				pose_all(dt)
				return
			finish(false)
		else:
			ball.queue_free()
			ball=null
			if game.difficulty>=2: update_wind()
			pull=Vector2.ZERO
			if game.precise: set_precision()
			mode="ready"
	pose_all(dt)

func pose_all(dt):
	var flying=mode=="fly" or (mode=="end" and is_instance_valid(ball))
	var aiming=mode=="drag" or (game.precise and mode=="ready")
	for marker in previous_path: marker.visible=aiming
	var tension=pull.length()/2 if aiming else 0.0
	var snap=kick*sin(age*41)
	var at=ORIGIN-Vector3(pull.x,pull.y,0) if aiming else ORIGIN+Vector3(0.42*snap,0.12*snap,0)
	pouch.position=at+Vector3(0,-0.83+tension*0.14,0.71)
	pouch.rotation.z=0.13*tension
	if flying: at=ball.position
	facial_motion()
	for j in sun_glints.size():
		var glint=sun_glints[j]
		glint.position=Vector3(fposmod(j*3.57+t*0.41,16),1.8+fposmod(j*1.44,4)+0.32*sin(t+j),-0.5)
		glint.rotation.z=t+j
		glint.scale=Vector3.ONE*(0.04+0.038*sin(j*3+t*2))
	for j in range(streak.size()-1,-1,-1):
		var spark=streak[j]
		spark.visible=flying and age>(j+1)/60.0 and ball.linear_velocity.length()>4
		spark.position=streak[j-1].position if j else at+Vector3(0,0,0.36)
		spark.scale=Vector3.ONE*(0.17-0.017*j+pulse*0.56)
	lion.position=at+Vector3(0,0.04*sin(t*3) if not flying else 0,0.58)
	var scale_goal=0.55 if flying else 0.87
	lion.scale=Vector3.ONE*lerpf(lion.scale.x,scale_goal,1-exp(-18*dt))
	lion.scale.y*=1-0.14*tension+0.08*snap
	lion.rotation.y=1.02 if flying else 0.51
	var pitch=clampf(atan2(ball.linear_velocity.y,absf(ball.linear_velocity.x)),-0.88,0.88)-1.45 if flying else 0.19*tension
	lion.rotation.z=lerp_angle(lion.rotation.z,pitch,1-exp(-22*dt))
	if flying and age>1.4: lion.rotation.z=lerp_angle(lion.rotation.z,ball.rotation.z,smoothstep(1.4,1.85,age))
	pose(lion,t,flying,0,won)
	pose(sap,t,false,kick,won)
	sap.position.y=2.12+0.25*absf(sin(t*8))*(1 if won else kick)
	for s in [-1,1]:
		var arm=lion.get_node("Body/Arm"+str(s))
		if not flying and not won:
			arm.rotation.x=-0.99-0.35*tension+0.08*sin(t*5+s)
			arm.rotation.z=s*(0.52+0.18*tension)
		var rope=ropes[(s+1)/2]
		var start=Vector3(ORIGIN.x+s,3.79,0.22)
		var end=(ORIGIN+Vector3(snap*0.46,0,0) if flying else at)+Vector3(0,-0.76+tension*0.14,0.66)
		var offset=end-start
		rope.position=(start+end)/2
		rope.rotation.z=atan2(-offset.x,offset.y)
		rope.scale=Vector3(0.14,offset.length(),0.14)
	articulate(dt,flying,tension)
	for i in trail.size():
		var dot=trail[i]
		dot.visible=aiming
		if dot.visible:
			var u=(i+1)*0.06
			dot.position=at+speed()*u+Vector3(wind,-9.8,0)*0.5*u*(u+1.0/60)
			dot.scale=Vector3.ONE*(0.135-0.003*i+0.02*sin(i-t*9))
			dot.visible=dot.position.y>1.35
	if not home:
		var base=15.2 if siege else 9.0
		var center=Vector3(9.6,6.22,18) if siege else Vector3(8,4.5,18)
		var factor=minf(zoom,1) if mode=="drag" else zoom
		var close=smoothstep(1.0,1.85,factor)
		var focus=Vector3(13.65,5.91 if siege else 3.85,18)
		if flying:
			center.x+=clampf((at.x-4)*0.055,0,0.6)
			focus.x=clampf(at.x+2.3,6.4,14.3)
			focus.y=clampf(at.y,focus.y,focus.y+2.6)
		if not flying: focus.y+=pan_y
		var blend=1-exp(-9*dt)
		camera.size=lerpf(camera.size,base/factor,blend)
		camera.position=camera.position.lerp(center.lerp(focus,close),blend)
		camera.h_offset=flourish*0.23*sin(t*81) if game.data.settings[3] else 0
		coast.scale=Vector3.ONE*camera.size/9
		coast.position=Vector3(camera.position.x-close*0.26,camera.position.y,-11)

var zoom=1.0
var pan_y=0.0
func change_zoom(factor):
	if stopped or mode in ["end","drag"]: return
	zoom=clampf(zoom*factor,0.8,1.9) if factor else 1.0
	if zoom<=1: pan_y=0.0

func toggle_pause():
	stopped=not stopped
	for node in world.get_children():
		if not node is RigidBody3D: continue
		if stopped:
			saved_motion[node]=[node.linear_velocity,node.angular_velocity,node.sleeping]
			node.freeze=true
		else:
			node.freeze=siege and shots==max_shots
			if saved_motion.has(node):
				node.linear_velocity=saved_motion[node][0]
				node.angular_velocity=saved_motion[node][1]
				node.sleeping=saved_motion[node][2]
	if not stopped: saved_motion.clear()
	if mode=="drag":
		mode="ready"
		pull=Vector2.ZERO

var skill_ready=true
var precision_angle=25.0
var precision_power=90.0
var yaw=-0.38
var pulse=0.0
var region=0
var previous_path=[]
var last_pull=Vector2.ZERO
var studio=false

func preview():
	camera.size=4.8
	camera.position=Vector3(0,0.43,18)
	coast.position=Vector3(0,0.43,-11)
	coast.scale=Vector3.ONE*0.55
	var pos=1.87
	lion.position=Vector3(pos,-0.04,0)
	lion.rotation.y=yaw
	var platform=joint(self,pos,-1.03,0)
	platform.rotation.x=0.14
	for i in 4:
		shape(platform,[INK,TEAL,INK,GOLD][i],0,-0.12*i,0,2.6-0.08*i,0.14,2.6-0.08*i,2)
	shape(platform,"090f24",0,0.084,0,1.51,0.03,1.21)
	for i in 22:
		var a=TAU*i/22.0
		sun_glints.append(shape(self,GOLD if i%2 else WHITE,pos+1.53*cos(a),0.32+1.51*sin(a),-1,0.08,0.08,0.08,1,a))

func showcase(dt):
	facial_motion()
	var reveal=1.0-pow(1-minf(t*3.2,1),3)
	lion.scale=Vector3.ONE*(0.82+0.18*reveal)
	lion.rotation.y=yaw+0.14*sin(1.7*t)+0.6*(1-reveal)
	pose(lion,t,false,0)
	var body=lion.get_node("Body")
	body.rotation.z=0.025*sin(t*2.3)
	for s in [-1,1]:
		var arm=body.get_node("Arm"+str(s))
		var jab=pow(maxf(0,cos(t*2.4+s*0.58)),12)
		arm.rotation.x=-1.03-0.54*jab+0.08*sin(t*3+s)
		arm.rotation.z=s*(0.56-jab*0.42)
		arm.position.z=0.24*jab
	articulate(dt,false,0)
	for i in sun_glints.size():
		var n=sun_glints[i]
		n.rotation.z+=dt
		n.scale=Vector3.ONE*(0.044+0.041*sin(i*2.2+t*3))

func facial_motion():
	for eye in eyes:
		eye[0].scale.y=eye[1]*(1-0.92*pow(maxf(0,cos(2.2*t+1.2)),120))
	var tail=lion.get_node_or_null("Body/Swish")
	if tail: tail.rotation.z=sin(t*4)*0.33

func outfit(actor,c):
	var head=actor.get_node("Body/Head")
	var torso=actor.get_node("Body")
	var trim=c[2]
	if game.hero in [3,4]:
		for part in head.get_children(): part.free()
		if game.hero==3:
			var fur="ff7526"
			shape(head,fur,0,0,0,1.27,1.12,1)
			for side in [-1,1]:
				shape(head,fur,side*0.44,0.47,0,0.56,0.89,0.48,3,-side*0.34)
				shape(head,"6d2832",side*0.456,0.50,0.124,0.31,0.53,0.31,3,-side*0.34)
				shape(head,WHITE,side*0.276,-0.16,0.31,0.69,0.42,0.41,0,side*0.32)
				shape(head,INK,side*0.242,0.06,0.462,0.166,0.212,0.09,0,-side*0.16)
				shape(head,WHITE,side*0.24-0.02,0.08,0.51,0.05,0.06,0.04)
				shape(head,"682a1d",side*0.26,0.213,0.434,0.26,0.068,0.063,0,side*0.25)
			shape(head,WHITE,0,-0.14,0.49,0.45,0.33,0.43)
			shape(head,INK,0,-0.072,0.69,0.18,0.135,0.1)
			var tail=joint(torso,0,-0.29,-0.12)
			tail.name="Swish"
			shape(tail,fur,0.65,0.16,-0.36,1.46,0.52,0.5,0,0.51)
			shape(tail,WHITE,1.24,0.55,-0.36,0.49,0.79,0.53,3,-0.61)
		else:
			shape(head,"dbe6ff",0,0.1,0,1.42,1.23,1.15)
			shape(head,"132049",0,0.065,0.29,1.4,0.96,0.85)
			for side in [-1,1]:
				shape(head,"56ffff",side*0.23,0.072,0.685,0.137,0.316,0.07)
				shape(head,trim,side*0.69,0.05,0,0.22,0.5,0.49,2,PI/2)
			shape(head,INK,0,0.77,0,0.07,0.31,0.07,2)
			shape(head,trim,0,0.97,0,0.27,0.27,0.27)
			shape(head,TEAL,0,-0.147,0.67,0.19,0.032,0.04,1)
	if game.hero in [1,2]:
		for s in [-1,1]:
			shape(head,trim,s*0.59,0.035,-0.02,0.19,0.36,0.37)
			shape(head,WHITE,s*0.213-0.018,0.073,0.617,0.042,0.05,0.02)
		shape(head,trim,0,0.52,0.25,0.14,0.72,0.88)
	if game.hero==0:
		for s in [-1,1]:
			shape(head,GOLD,s*0.447,0.17,0.405,0.079,0.19,0.06,0,-s*0.8)
			shape(head,"f5dfba",s*0.33,-0.24,0.43,0.22,0.33,0.25,3,PI+s*0.5)
	shape(torso,c[0],0,0.277,0,0.93,0.19,0.71,2)
	shape(torso,trim,0,0.155,0.347,0.22,0.22,0.07,1,0.79)
	shape(torso,INK,0,0.155,0.392,0.1,0.1,0.04,1,0.79)

func set_precision():
	pull=Vector2.RIGHT.rotated(deg_to_rad(precision_angle))*precision_power/50.0

const POWER_FX=["pulse","lift","wind","dive","magnet","boost","wind","thunder","lift","spring","wind","thunder"]
const POWER_PITCH=[1.0,1.0,1.6,1.0,0.72,0.86,0.8,1.35,1.42,1.16,0.57,0.88]
func control(key):
	if stopped or home: return
	if key=="skill":
		if mode!="fly" or not skill_ready or ball.position.y<0: return
		if game.hero in [0,4,10,11]:
			var in_range=false
			for node in world.get_children():
				if node is RigidBody3D and node!=ball and node.position.distance_to(ball.position)<3.8:
					in_range=true
					break
			if not in_range:
				game.sound("denied")
				game.notify_player("Tap again closer to the tower")
				return
			game.notice_time=0
		skill_ready=false
		pulse=0.36
		game.sound(POWER_FX[game.hero],POWER_PITCH[game.hero])
		burst(ball.position,Campaign.COLORS[game.hero])
		match game.hero:
			0,4:
				for node in world.get_children():
					if node is RigidBody3D and node!=ball:
						var diff=node.position-ball.position
						if diff.length()<3.8:
							var force=diff.normalized()*(1 if game.hero==0 else -1)
							node.apply_central_impulse((force+Vector3.UP*0.32)*(3.8-diff.length())*1.62)
			1: ball.linear_velocity.y=maxf(0,ball.linear_velocity.y)+6.5
			2: ball.linear_velocity.x+=6.4
			3: ball.linear_velocity.y=-12
			5: ball.linear_velocity+=Vector3(4.5,3.5,0)
			6:
				ball.gravity_scale=0.3
				ball.linear_velocity.y=clampf(ball.linear_velocity.y,-0.7,1.8)
			7:
				ball.mass*=2
				ball.constant_force=Vector3.RIGHT*wind*ball.mass
				ball.linear_velocity.y-=4.0
			8: ball.linear_velocity=Vector3(ball.linear_velocity.x*0.46,4.8,0)
			9:
				var rubber=PhysicsMaterial.new()
				rubber.bounce=0.91
				rubber.friction=0.18
				ball.physics_material_override=rubber
			10,11:
				for node in world.get_children():
					if not node is RigidBody3D or node==ball: continue
					var strength=3.8-node.position.distance_to(ball.position)
					if strength<=0: continue
					if game.hero==10:
						node.apply_torque_impulse(Vector3.BACK*strength*0.83)
					else:
						node.apply_central_impulse(Vector3.UP*strength*2.6)
		return
	if mode=="drag" and key=="cancelshot":
		mode="ready"
		pull=Vector2.ZERO
		return
	if mode!="ready": return
	if key=="fine":
		game.precise=not game.precise
		game.save()
		if game.precise: set_precision()
		else: pull=Vector2.ZERO
		return
	if not game.precise: return
	match key:
		"up": precision_angle=minf(65,precision_angle+1)
		"down": precision_angle=maxf(0,precision_angle-1)
		"more": precision_power=minf(100,precision_power+2)
		"less": precision_power=maxf(30,precision_power-2)
		"shoot":
			set_precision()
			fire()
			return
	set_precision()

var supports=[]
var breaks=0

# Sample velocity changes after each physics step. Subtract free fall so
# airborne beams only take damage when hit, including by other falling beams.
func stress(dt):
	for i in range(supports.size()-1,-1,-1):
		var piece=supports[i]
		var b=piece.body
		var dv=b.linear_velocity-piece.velocity+Vector3.UP*9.8*dt
		piece.velocity=b.linear_velocity
		if dv.length()<1.65 or piece.kind=="steel": continue
		var before=piece.damage
		var resistance=12.25 if piece.ice else (64.0 if b.mass>1.5 else 36.0)
		if piece.kind=="brick": resistance=24.0
		if piece.kind=="stone": resistance=81.0
		piece.damage+=dv.length_squared()/resistance
		if piece.damage>=1:
			supports.remove_at(i)
			fracture(piece)
		elif before<0.22 and piece.damage>=0.22:
			for k in 3:
				shape(b,WHITE if piece.ice else "783018",0.035*(k%2),0.087*(k-1),0.51,0.024,0.128,0.02,1,0.7 if k%2 else -0.7)

func fracture(piece):
	var b=piece.body
	breaks+=1
	var size=piece.size
	var horizontal=size.x>size.y
	var axis=b.basis.x if horizontal else b.basis.y
	var center=b.position
	var velocity=b.linear_velocity
	var spin=b.angular_velocity
	b.queue_free()
	if piece.kind=="wood":
		# Split along the long dimension, preserving motion at each half's center.
		var dims=size*(Vector3(0.47,1,1) if horizontal else Vector3(1,0.47,1))
		for side in [-1,1]:
			var offset=axis*side*maxf(size.x,size.y)*0.25
			var p=rigid(center.x+offset.x,center.y+offset.y,b.mass*0.5)
			p.basis=b.basis
			collider(p,dims)
			p.linear_velocity=velocity+spin.cross(offset)+axis*side*0.36
			p.angular_velocity=spin+Vector3.BACK*side*1.2
			shape(p,"9c4825",0,0,0,dims.x,dims.y,dims.z,1)
			shape(p,"df8234",0,0,0.4,dims.x*0.9,dims.y*0.84,0.03,1)
	for j in 10:
		if shards.size()>=110: break
		var pos=center+axis*(j-4.5)*maxf(size.x,size.y)*0.09
		var hue=["c6ffff","36d8ff"] if piece.ice else ["ffc478","c26a2c"]
		if piece.kind=="brick": hue=["ff9868","992e22"]
		if piece.kind=="stone": hue=["9bacc3","414a6a"]
		var chip=shape(self,hue[j%2],pos.x,pos.y,0.93,0.065+j*0.009,0.23,0.09,3 if piece.ice else 1,j)
		shards.append([chip,velocity*0.42+Vector3(cos(j*2.4),sin(j*2.4)+0.4,0)*(1+j%4),0.52])
	game.sound("timber" if piece.kind=="wood" else piece.kind,0.94+0.04*(breaks%4),-1,0.115)
	flourish=maxf(flourish,0.17)

# Keep the limb geometry local to its joint, including cuffs and boot soles.
func hinge(parent,title,y,cut):
	var parts=parent.get_children()
	var pivot=joint(parent,0,y,0)
	pivot.name=title
	for part in parts:
		if part.position.y<cut:
			part.reparent(pivot,false)
			part.position.y-=y
	return pivot

var joints=[]
var lean=0.0
var scarf=[]
func rig():
	var body=lion.get_node("Body")
	var head=body.get_node("Head")
	var trim=game.palette[game.data.skin][2]
	head.scale=Vector3.ONE*1.015
	for side in [-1,1]:
		var arm=body.get_node("Arm"+str(side))
		var leg=lion.get_node("Leg"+str(side))
		var elbow=hinge(arm,"Elbow",-0.28,-0.32)
		var knee=hinge(leg,"Knee",-0.26,-0.32)
		joints.append([arm,elbow,leg,knee,side])
		shape(elbow,INK,0,-0.072,0.068,0.361,0.145,0.36,2)
		shape(elbow,trim,0,-0.106,0.09,0.37,0.045,0.379,2)
		shape(elbow,game.palette[game.data.skin][0],-side*0.166,-0.19,0.272,0.18,0.23,0.22)
		shape(knee,INK,0,-0.057,0,0.327,0.29,0.356)
		shape(knee,trim,0,-0.05,0.182,0.244,0.061,0.047,1)
		for j in 2:
			shape(knee,WHITE,0,-0.093-j*0.047,0.277+j*0.047,0.195,0.028,0.045)
		if game.hero in [0,3] or game.hero>=5:
			for j in 3:
				shape(head,"714039",side*(0.115+0.038*j),-0.15-0.023*(j%2),0.677 if game.hero!=3 else 0.662-j*0.024,0.024,0.024,0.021)
				shape(head,"fff0d6",side*0.344,-0.155-j*0.046,0.56,0.32,0.013,0.016,0,side*(0.18-0.17*j))
		elif game.hero!=4:
			shape(head,"e88160",side*0.29,-0.097,0.426,0.162,0.072,0.046)
			shape(head,"603123",side*0.21,0.045,0.603,0.134,0.163,0.042)
			shape(head,INK,side*0.21,0.05,0.621,0.093,0.125,0.03)
			shape(head,WHITE,side*0.21-0.02,0.079,0.637,0.042,0.048,0.023)
		else:
			for j in 3: shape(head,"6adfff",side*(0.373+j*0.049),-0.082,0.637-0.023*j,0.024,0.086,0.034,1,-0.3)
	if game.hero in [1,2]:
		shape(head,"ac5838" if game.hero==1 else "e08a53",0,-0.064,0.491,0.118,0.101,0.12)
	var link=joint(body,0,0.264,-0.27)
	for i in 5:
		scarf.append(link)
		shape(link,trim if i==4 else game.palette[game.data.skin][0],0,0,-0.098,0.25-i*0.013,0.058,0.226,1)
		link=joint(link,0,0,-0.191)
	var rim=DirectionalLight3D.new()
	rim.rotation_degrees=Vector3(-22,144,0)
	rim.light_color=Color("a1caff" if region in [2,4,7,9,11,12] else "ffd3a0")
	rim.light_energy=0.52
	add_child(rim)

func articulate(dt,flying,tension):
	var body=lion.get_node("Body")
	var head=body.get_node("Head")
	var motion=ball.linear_velocity if flying else Vector3.ZERO
	var stride=sin(t*9)
	var lift=clampf(motion.y*0.08,-1,1)
	lean=lerpf(lean,lift,1-exp(-dt*9))
	var recoil=flourish*2.6
	var breath=sin(3*t)
	body.scale.y=1+0.022*breath-0.11*tension
	body.rotation.y=0.09*sin(t*2.4)+0.22*tension-0.15*lean
	head.rotation.x=-0.077*sin(3*t-0.7)+0.18*tension+recoil*0.32
	head.rotation.z=0.055*cos(2*t)-0.22*lean
	for row in joints:
		var side=row[4]
		var jab=pow(maxf(0,cos(t*2.4+side*0.58)),12) if studio else 0.0
		var bend=0.27+0.14*side+0.18*tension+0.07*breath
		if flying:
			bend=0.16+0.19*(1+side)+0.38*recoil
			row[0].rotation.z=side*(2.63+0.21*side-0.34*recoil)
			row[0].rotation.x=-0.24+side*0.31
			row[2].rotation.x=0.24+stride*side*0.39+0.23*lean
		else:
			row[2].rotation.x=-0.19*tension+0.06*side
		row[1].rotation.x=-bend+0.42*jab
		row[3].rotation.x=0.25*tension+(0.43-0.26*stride*side if flying else 0.03)
		row[2].rotation.z=side*(0.12+0.22*tension)
	for i in scarf.size():
		var link=scarf[i]
		link.rotation.x=(-1.06+minf(motion.length()*0.071,1.08) if i==0 else 0.0)+0.16*sin(t*6-i*0.68)
		link.rotation.y=0.12*cos(t*4-i*0.5)

var wall_height=0.0

func update_wind():
	var factor=1.0 if game.difficulty>=3 else 0.63
	wind=(1 if (level+max_shots-shots)%2==0 else -1)*factor*(0.85+chapter*0.35+(level%4)*0.14)

func rampart():
	wall_height=2.66+0.12*chapter+0.13*(level%4)+(0.51 if game.difficulty>=3 else 0.0)
	var wall=StaticBody3D.new()
	world.add_child(wall)
	wall.position=Vector3(7.68,wall_height/2,0)
	collider(wall,Vector3(0.52,wall_height,1))
	shape(wall,"182945",0,0,0,0.52,wall_height,1,1)
	for side in [-1,1]:
		shape(wall,"507498",side*0.212,0,0.51,0.072,wall_height,0.03,1)
	for j in 3:
		for side in [-1,1]:
			shape(wall,GOLD,side*0.086,wall_height/2-0.42-j*0.25,0.54,0.23,0.078,0.03,1,-side*0.55)
	shape(wall,"f46634",0,wall_height/2-0.09,0,0.62,0.18,1.09,1)

# Smooth tapered sections with independently offset rings for curved silhouettes.
func sculpt(parent,color,at,angle,sections):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps=14
	for i in sections.size()-1:
		for j in steps:
			for pair in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(0,1),Vector2i(1,0),Vector2i(1,1)]:
				var section=sections[i+pair.x]
				var a=-TAU*((j+pair.y)%steps)/steps
				surface.add_vertex(Vector3(section[3]+section[1]*cos(a),section[0],section[2]*sin(a)))
	surface.index()
	surface.generate_normals()
	var part=shape(parent,color,at.x,at.y,at.z,1,1,1,0,angle)
	part.mesh=surface.commit()
	return part

func model_details():
	var body=lion.get_node("Body")
	var head=body.get_node("Head")
	var kit=game.palette[game.data.skin]
	var accent=kit[2]
	var navy="142340"
	var lock=[[0,0.10,0.09,0],[0.16,0.16,0.15,0.015],[0.32,0.112,0.103,0.057],[0.48,0.007,0.008,0.16]]
	if game.hero==0:
		# Build the mane in two layers with swept locks and a contrasting brow.
		for part in head.get_children():
			if part is MeshInstance3D and part.mesh==meshes[3] and part.position.z==0: part.free()
		for i in 22:
			var a=i*TAU/22
			var tuft=sculpt(head,["abbcd9","dae4f6","fff7e4"][i%3],Vector3(0.416*sin(a),0.38*cos(a),-0.04),-a,lock)
			tuft.scale.y=0.84+0.12*sin(i*7)
		for i in 3:
			var tuft=sculpt(head,"e0ca9b",Vector3(0.131*(i-1),0.35,0.305),0.28*(1-i),lock)
			tuft.scale=Vector3.ONE*(0.65 if i!=1 else 0.85)
		shape(head,"6d3d40",0,-0.224,0.616,0.18,0.056,0.046)
		shape(head,WHITE,0,-0.306,0.521,0.36,0.175,0.158)
	if game.hero==1:
		for i in 5:
			shape(head,"332037",-0.53-i*0.068,0.48-0.179*i,-0.273,0.37-i*0.037,0.358,0.344,0,-0.4)
		shape(head,accent,-0.824,-0.208,-0.27,0.236,0.09,0.248,2)
	if game.hero==2:
		for i in 5:
			var spike=sculpt(head,"263353",Vector3((i-2)*0.147,0.60,0.105),0.18*(2-i),lock)
			spike.scale=Vector3.ONE*(0.88-absf(i-2)*0.115)
	if game.hero==4:
		shape(head,navy,0,0.607,0.224,0.325,0.143,0.279)
		for i in 3:
			shape(head,"62ffff",(i-1)*0.068,0.61,0.36,0.043,0.069,0.032,1)
	for side in [-1,1]:
		if game.hero in [0,3] or game.hero>=5:
			for i in 3:
				var tuft=sculpt(head,"fff4df" if i<2 else ("ed671c" if game.hero==3 else "ced5ed"),Vector3(0.388*side,-0.098-i*0.094,0.234),-side*(1.36+i*0.39),lock)
				tuft.scale=Vector3(side*0.69,0.64-i*0.082,0.64)
		if game.hero in [1,2,4]:
			var x=side*(0.697 if game.hero==4 else 0.622)
			for layer in 3:
				shape(head,[navy,accent,kit[1]][layer],x+side*layer*0.042,0.045,0,0.428-layer*0.103,0.091,0.428-layer*0.103,2,PI/2)
			if game.hero==4:
				var fin=sculpt(head,accent,Vector3(side*0.577,0.132,-0.04),-side*0.73,lock)
				fin.scale.y=1.38
		var arm=body.get_node("Arm"+str(side))
		sculpt(arm,kit[1],Vector3(0,-0.128,0),0,[[-0.05,0.196,0.204,0],[0.04,0.234,0.238,0],[0.177,0.174,0.186,0],[0.231,0.005,0.006,0]])
		shape(arm,accent,0,-0.164,0,0.411,0.049,0.43,2)
		var leg=lion.get_node("Leg"+str(side))
		shape(leg,kit[1],0,-0.103,0,0.38,0.253,0.436,2)
		shape(leg,accent,0,-0.223,0,0.393,0.048,0.447,2)
		for i in 3:
			shape(arm.get_node("Elbow"),"ffe1ad",(i-1)*0.055,-0.075,0.261,0.024,0.069,0.018,1,0.34)
	for c in [GOLD,accent,kit[0],navy]:
		if mats.has(c):
			mats[c].roughness=0.32
			mats[c].metallic=0.33 if c in [GOLD,accent] else 0.07

func family_model(id):
	var body=lion.get_node("Body")
	var head=body.get_node("Head")
	var fur=["efad58","ffdc97","df894c","f9e1b7","ffc062","eea073","c6d3df"][id-5]
	var mane=["893c23","a55344","503344","a04b70","794529","92312c","72859e"][id-5]
	var trim=Campaign.COLORS[id]
	var dark="23223d"
	var coat=StandardMaterial3D.new()
	coat.albedo_color=Color(fur)
	coat.roughness=0.82
	for part in lion.find_children("*","MeshInstance3D",true,false):
		if part.material_override==mats[WHITE] and part.scale.x>0.26 and part.position.z<0.4:
			part.material_override=coat
	for part in head.get_children():
		if part is MeshInstance3D and part.mesh==meshes[3] and part.position.z==0: part.free()
		elif part is MeshInstance3D and part.material_override==mats.get("ebf6ff"): part.material_override=coat
	var curl=[[0,0.13,0.11,0],[0.18,0.185,0.16,0.02],[0.35,0.112,0.125,0.075],[0.54,0.004,0.006,0.14]]
	for i in 18:
		var angle=i*TAU/18
		var tuft=sculpt(head,mane,Vector3(0.45*sin(angle),0.402*cos(angle),-0.026),-angle, curl)
		tuft.scale.y=(0.96 if id in [5,7,11] else 0.58)+0.12*sin(i*4)
	for side in [-1,1]:
		shape(head,mane,side*0.43,0.38,0.12,0.343,0.365,0.212)
		shape(head,trim,side*0.43,0.38,0.247,0.196,0.196,0.076)
		shape(body,trim,side*0.237,-0.094,0.241,0.083,0.42,0.091,0,-side*0.48)
	shape(body,trim,0,-0.245,0.351,0.17,0.17,0.062,1,PI/4)
	match id:
		5:
			shape(head,GOLD,0,0.505,0.106,0.865,0.16,0.708,2)
			for j in 5:
				shape(head,GOLD,(j-2)*0.154,0.656,0.33-abs(j-2)*0.044,0.252,0.41-abs(j-2)*0.064,0.18,3,(2-j)*0.17)
			shape(head,"d32644",0,0.558,0.476,0.14,0.166,0.07,1,PI/4)
			for side in [-1,1]: shape(head,mane,side*0.14,-0.169,0.68,0.32,0.076,0.063,0,side*0.26)
		6:
			shape(head,"d83977",0,0.397,0.11,1.11,0.174,0.938,2)
			for j in 6:
				shape(head,trim,0.366+0.126*cos(j*TAU/6),0.394+0.126*sin(j*TAU/6),0.496,0.219,0.206,0.098)
			shape(head,GOLD,0.366,0.394,0.561,0.159,0.159,0.078)
			for side in [-1,1]: shape(head,GOLD,side*0.486,-0.239,0.377,0.151,0.25,0.094,1,PI/4)
		7:
			shape(head,"0d83bb",0,0.332,0.11,1.144,0.18,1.009,2)
			shape(head,trim,0,0.343,0.621,0.176,0.176,0.043,1,PI/4)
			for j in 3:
				var spike=sculpt(head,trim,Vector3((j-1)*0.17,0.41,0.14),0.28*(1-j),curl)
				spike.scale.y=0.76
			for side in [-1,1]:
				shape(head,"0c668e",side*0.33,-0.055,0.55,0.18,0.043,0.039,1,side*0.45)
		8:
			for side in [-1,1]:
				shape(head,mane,side*0.5,0.513,-0.064,0.499,0.48,0.445)
				shape(head,trim,side*0.473,0.435,0.13,0.385,0.096,0.24,2,side*0.45)
			for i in 5:
				var a=TAU*i/5
				shape(head,trim,0.065*sin(a),0.34+0.065*cos(a),0.565,0.106,0.207,0.063,3,-a)
		9:
			shape(head,"118568",0,0.381,0.022,1.161,0.612,1.055)
			shape(head,"075654",0,0.307,0.106,1.188,0.134,1.073,2)
			for side in [-1,1]:
				shape(head,GOLD,side*0.237,0.33,0.583,0.412,0.329,0.114)
				shape(head,dark,side*0.237,0.33,0.632,0.324,0.237,0.085)
				shape(head,trim,side*0.237,0.365,0.671,0.143,0.04,0.019,1,0.44)
		10:
			for j in 3:
				shape(head,["a52948","e94d59",trim][j],0,0.35+j*0.117,0.043,1.152-j*0.136,0.336,0.983-j*0.081,0,0.19-j*0.171)
			shape(head,GOLD,-0.188,0.404,0.526,0.211,0.215,0.047,1,PI/4)
			for side in [-1,1]:
				shape(head,trim,side*0.325,-0.087,0.533,0.138,0.066,0.037)
		11:
			for side in [-1,1]:
				var rim=shape(head,"784328",side*0.206,0.048,0.672,0.361,0.056,0.361,4)
				rim.rotation.x=PI/2
				shape(head,"f0f4ff",side*0.151,-0.159,0.694,0.342,0.115,0.066,0,-side*0.25)
			shape(head,"784328",0,0.067,0.678,0.092,0.044,0.035,1)
			for j in 5:
				shape(head,"eaf4ff",(j-2)*0.103,-0.345,0.465,0.225,0.568-0.116*abs(j-2),0.225,0,0.136*(j-2))

var mission=0
var roofs=[]
var marked
var beacon
var gate
var crossed=false
var roof_down=false
var pieces=[]
var collapsed=0
var quota=0
var crown_reward=0

func setup_mission():
	if mission in [1,4]:
		gate=joint(self,6.3,4.36+0.14*(level%4),0)
		var hoop=shape(gate,GOLD,0,0,0,2.32,0.21,2.32,4)
		hoop.rotation.x=PI/2
		for j in 12:
			var a=TAU*j/12
			shape(gate,WHITE,cos(a)*0.99,sin(a)*0.99,0.125,0.105,0.105,0.105)
	if mission in [2,4]:
		marked=roofs[(level/10)%roofs.size()]
		beacon=joint(marked,0,0,0.68)
		shape(beacon,INK,0,0,0,0.59,0.59,0.08,1,PI/4)
		shape(beacon,GOLD,0,0,0.06,0.48,0.48,0.08,1,PI/4)
		shape(beacon,"e32456",0,0,0.13,0.28,0.28,0.08,1,PI/4)
	if mission==3: quota=mini(supports.size(),2+chapter/2)
	for piece in supports:
		pieces.append([piece.body,piece.body.position])

func update_mission():
	if gate and not crossed:
		gate.rotation.z=t*0.56
		if mode=="fly" and ball.position.distance_to(gate.position)<1.27:
			crossed=true
			gate.hide()
			burst(gate.position,"42eecc")
			game.sound("ring")
	if shots==max_shots: return
	for i in range(pieces.size()-1,-1,-1):
		var b=pieces[i][0]
		var origin=pieces[i][1]
		if not is_instance_valid(b) or b.is_queued_for_deletion() or b.position.distance_to(origin)>0.5 or absf(b.rotation.z)>0.65:
			if mission in [2,4] and not roof_down and b==marked:
				roof_down=true
				if is_instance_valid(beacon): beacon.hide()
				burst(origin,"ff3277")
				game.sound("ring",0.78)
			collapsed+=1
			if collapsed%3==0: game.sound("rubble",0.95,-4,0.48)
			if mission==3 and collapsed==quota: game.sound("ring",1.14)
			pieces.remove_at(i)

func objective_done():
	match mission:
		1: return crossed
		2: return roof_down
		3: return collapsed>=quota
		4: return crossed and roof_down
	return true

func objective_text():
	match mission:
		1: return "Fly through the gold ring"
		2: return "Dislodge the diamond roof"
		3: return "Dislodge beams   %d / %d"%[mini(collapsed,quota),quota]
		4:
			if not crossed and not roof_down: return "Gold ring + diamond roof"
			return "Dislodge the diamond roof" if crossed else "Fly through the gold ring"
	return "Drop every guard"

func bonus_met():
	match level%5:
		0: return shots>0
		1: return breaks>0
		2: return skill_ready
		3: return max_shots-shots<=2
		_: return not skill_ready

var siege=false
var tallest=0
const MASONRY={
	"brick":[1.2,"892c24","e4663d"],
	"stone":[2.35,"364364","94a4ba"],
	"steel":[2.8,"092841","278b99"]
}

func masonry(x,y,w,h,kind):
	var spec=MASONRY[kind]
	var b=rigid(x,y,spec[0])
	b.set_meta("material",kind)
	var dims=Vector3(w,h,0.78)
	collider(b,dims)
	b.physics_material_override=PhysicsMaterial.new()
	b.physics_material_override.friction=0.55 if kind=="steel" else 0.92
	supports.append({"body":b,"ice":false,"kind":kind,"size":dims,"velocity":Vector3.ZERO,"damage":0.0})
	shape(b,spec[1],0,0,0,w,h,0.78,1)
	shape(b,spec[2],0,0,0.401,w-0.055,h-0.055,0.04,1)
	match kind:
		"brick":
			for side in [-1,1]:
				shape(b,"ffce9c",0,side*h/6,0.44,w,0.035,0.025,1)
			shape(b,"ffce9c",0.05,0,0.44,0.029,h/3,0.025,1)
		"stone":
			for side in [-1,1]: shape(b,"c6d0da",0,side*h*0.37,0.44,w,0.052,0.02,1)
			shape(b,"54678a",0,0,0.435,w*0.47,h*0.53,0.023,1)
		"steel":
			for side in [-1,1]:
				shape(b,"c1f3f2",side*w*0.415,0,0.455,0.118,0.118,0.046)
				shape(b,"142a42",0,side*h*0.32,0.437,w,0.041,0.023,1)
			for j in 3: shape(b,GOLD,(j-1)*0.153,0,0.461,0.074,0.16,0.023,1,-0.4)

func build_keep():
	var count=2 if chapter<2 and level%4!=3 else 3
	for j in count:
		var x=10.72+j*2.94+(0.9 if count==2 else 0.0)
		var floors=3+(level+j*2)%3
		if j==(level/3)%count: floors=4+chapter/2
		tallest=maxi(tallest,floors)
		var y=1.35
		for i in floors:
			var height=0.92+0.047*((level+i+j)%4)
			var span=0.959-i*0.061
			for side in [-1,1]:
				var choice=(level+3*j+i*2+(2 if side>0 else 0))%5
				var kind=["","brick","stone","","brick"][choice]
				if i==1 and side<0: kind=""
				beam(x+side*span,y+height/2,0.415,height,choice==0 or (i==1 and side<0),kind)
			y+=height
			var girder=i==0 or (i==3 and j%2==0)
			beam(x,y+0.14,span*2+0.55,0.28,false,"steel" if girder else "")
			y+=0.28
		roofs.append(supports.back().body)
		defender(x,y)
