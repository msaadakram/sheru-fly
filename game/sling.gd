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
	level=idx
	chapter=level/20
	max_shots=Campaign.SHOTS[chapter]+1-g.difficulty
	shots=max_shots
	if chapter>=2 and level%20>=5: wind=(-1 if level%2 else 1)*(chapter-1)*0.55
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
	if chapter>0:
		bg.albedo_texture=preload("res://worlds.png")
		bg.uv1_scale=Vector3(0.49,0.49,1)
		bg.uv1_offset=Vector3(0.005+0.5*((chapter-1)%2),0.005+0.5*((chapter-1)/2),0)
	coast.material_override=bg
	coast.position=Vector3(8,4.55,-11)
	add_child(coast)
	var c=g.palette[g.data.skin]
	lion=fighter(true,c[0],c[1]) if g.hero==0 else human(true,g.hero,c[0])
	lion.rotation_order=EULER_ORDER_ZYX
	sap=fighter(false,INK,GREEN)
	sap.rotation.y=0.51
	sap.scale=Vector3.ONE*0.76
	sap.position=Vector3(1.23,2.12,0)
	sap.get_node("Body/Head").scale=Vector3.ONE*1.17
	lion.get_node("Body/Head").scale=Vector3.ONE*1.16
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
	for i in 9:
		streak.append(shape(self,c[2] if i%2 else WHITE,0,0,0,0.05,0.05,0.05))
	for eye in lion.get_node("Body/Head").get_children():
		if eye is MeshInstance3D and eye.position.y>0 and eye.position.y<0.09:
			eyes.append([eye,eye.scale.y])
	for i in [27,19,11][game.difficulty]:
		trail.append(shape(self,WHITE,0,0,0,0.1,0.1,0.1))
	world=joint(self)
	island(1.7,7.8,1.35)
	island(13.8,9.8,1.35)
	palm(-0.16,1.36,-2,1.08)
	palm(16.17,1.34,-2,0.83)
	for x in [1.23,ORIGIN.x]:
		shape(self,"427b22",x,1.36,1.85,1.37,0.12,0.13)
	for j in 14:
		var glint=shape(self,"fff4bf",0,0,-0.5,0.09,0.09,0.09,1)
		sun_glints.append(glint)
	if home:
		camera.size=5.1
		camera.position=Vector3(1.17,3.16,18)
		coast.position=Vector3(1.17,3.16,-11)
		coast.scale=Vector3.ONE*0.58
	else:
		build()
	pose_all(0.01)

func wood(n,x,y,z,w,h,a):
	var log=shape(n,HONEY,x,y,z,w,h,w,2,a)
	shape(log,"f8a744",-0.19,0,0.465,0.16,0.97,0.05)
	shape(log,"aa4b24",0.26,0.01,0.427,0.06,0.87,0.04)

func palm(x,y,z,s):
	var tree=joint(self,x,y,z)
	if chapter==2:
		for i in 5: shape(tree,"f7ffff" if i%2 else "236598",0,1+i*0.89,0,3.3-i*0.5,2.1,2,3)
		return
	if chapter==4:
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
	var tint=Campaign.LAND[chapter]
	var base=StaticBody3D.new()
	world.add_child(base)
	base.position=Vector3(x,h-1,0)
	collider(base,Vector3(w,2,3))
	shape(base,"91442c",0,-0.22,0,w,1.98,2.7,1)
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

func beam(x,y,w,h,ice):
	var b=rigid(x,y,0.72 if ice else 1.12)
	collider(b,Vector3(w,h,0.78))
	shape(b,"1edfeb" if ice else HONEY,0,0,0,w,h,0.78,1)
	shape(b,"a8ffff" if ice else "ffa245",0,0,0.4,w*0.88,h*0.91,0.04,1)
	if ice:
		shape(b,"32bce2",0,0,0.44,w*0.76,h*0.82,0.04,1)
		shape(b,WHITE,-w*0.12,h*0.14,0.47,w*0.09,h*0.37,0.04,1,-0.4)
	else:
		for s in [-1,1]: shape(b,"884525",s*w*0.41,0,0.45,0.09,0.09,0.05)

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
		defender(x+0.14*cos(level+j),y)
		if count==1 and unit>4:
			defender(x+0.86,y)
	if chapter>=2 and unit%4==3:
		var h=0.65+0.21*chapter
		beam(9.32,1.35+h/2,0.39,h,true)

func speed():
	return Vector3(pull.x*6.9,pull.y*6.9,0)

func pointer(e):
	if stopped or mode!="ready": return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			anchor=e.position
			mode="drag"
			game.sound("jump")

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
	shots-=1
	mode="fly"
	age=0
	kick=1
	game.sound("boost")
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
	game.sound("hit")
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
		game.data.cash+=reward
		game.stars[level]=maxi(rating,game.stars[level])
		game.unlocked=maxi(game.unlocked,mini(99,level+1))
		game.save()

func tick(dt):
	if stopped: return
	t+=dt
	age+=dt
	kick=maxf(0,kick-dt*2.6)
	flourish=maxf(0,flourish-dt)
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
		falling[0].rotation.z+=dt*8
		falling[0].scale*=exp(-dt*0.82)
		if falling[0].position.y < -1:
			falling[0].queue_free()
			tumbling.remove_at(i)
	for i in range(targets.size()-1,-1,-1):
		var a=targets[i]
		pose(a[2],t+a[1].x,false,0,absf(a[0].linear_velocity.y)>0.5)
		if mode!="end" and shots<max_shots and a[1].y-a[0].position.y>0.68:
			burst(a[0].position,WHITE)
			a[2].reparent(self)
			a[2].position.z=2.1
			tumbling.append([a[2],Vector3(-1.8,0.62,0)])
			a[0].queue_free()
			targets.remove_at(i)
			game.sound("coin")
			score+=1
	if not home and mode!="end" and targets.is_empty(): finish(true)
	if mode=="fly" and age>2.45 and (age>4.6 or ball.position.y<0 or ball.linear_velocity.length()<0.75 or ball.position.x>17):
		if shots==0: finish(false)
		else:
			ball.queue_free()
			ball=null
			pull=Vector2.ZERO
			mode="ready"
	pose_all(dt)

func pose_all(dt):
	var flying=mode=="fly"
	var tension=pull.length()/2 if mode=="drag" else 0.0
	var snap=kick*sin(age*41)
	var at=ORIGIN-Vector3(pull.x,pull.y,0) if mode=="drag" else ORIGIN+Vector3(0.42*snap,0.12*snap,0)
	pouch.position=at+Vector3(0,-0.83+tension*0.14,0.71)
	pouch.rotation.z=0.13*tension
	if flying: at=ball.position
	for eye in eyes:
		eye[0].scale.y=eye[1]*(1-0.92*pow(maxf(0,cos(2.2*t)),120))
	for j in sun_glints.size():
		var glint=sun_glints[j]
		glint.position=Vector3(fposmod(j*3.57+t*0.41,16),1.8+fposmod(j*1.44,4)+0.32*sin(t+j),-0.5)
		glint.rotation.z=t+j
		glint.scale=Vector3.ONE*(0.04+0.038*sin(j*3+t*2))
	for j in range(streak.size()-1,-1,-1):
		var spark=streak[j]
		spark.visible=flying and age>(j+1)/60.0 and ball.linear_velocity.length()>4
		spark.position=streak[j-1].position if j else at+Vector3(0,0,0.36)
		spark.scale=Vector3.ONE*(0.17-0.017*j)
	lion.position=at+Vector3(0,0.04*sin(t*3) if not flying else 0,0.58)
	var scale_goal=0.55 if flying else 0.87
	lion.scale=Vector3.ONE*lerpf(lion.scale.x,scale_goal,1-exp(-18*dt))
	lion.scale.y*=1-0.14*tension+0.08*snap
	lion.rotation.y=1.02 if flying else 0.51
	lion.rotation.z=clampf(ball.linear_velocity.angle_to(Vector3.RIGHT)*signf(ball.linear_velocity.y),-0.8,0.8)-1.45 if flying else 0.19*tension
	if flying and age>1.4: lion.rotation.z-=TAU*smoothstep(1.4,2.05,age)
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
	for i in trail.size():
		var dot=trail[i]
		dot.visible=mode=="drag"
		if dot.visible:
			var u=(i+1)*0.06
			dot.position=at+speed()*u+Vector3(wind,-9.8,0)*0.5*u*(u+1.0/60)
			dot.scale=Vector3.ONE*(0.135-0.003*i+0.02*sin(i-t*9))
			dot.visible=dot.position.y>1.35
	if not home:
		var target=clampf((at.x-4)*0.055,0,0.6) if flying else 0.0
		camera.position.x=lerpf(camera.position.x,8+target,1-exp(-5*dt))
		camera.h_offset=flourish*0.23*sin(t*81) if game.data.settings[3] else 0
		coast.position.x=8+(camera.position.x-8)*0.68


func toggle_pause():
	stopped=not stopped
	for node in world.get_children():
		if not node is RigidBody3D: continue
		if stopped:
			saved_motion[node]=[node.linear_velocity,node.angular_velocity]
			node.freeze=true
		else:
			node.freeze=false
			if saved_motion.has(node):
				node.linear_velocity=saved_motion[node][0]
				node.angular_velocity=saved_motion[node][1]
	if not stopped: saved_motion.clear()
	if mode=="drag":
		mode="ready"
		pull=Vector2.ZERO
