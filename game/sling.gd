extends "res://art.gd"

const ORIGIN=Vector3(3.74,3.74,0)
const TEAL="00b7ad"
const HONEY="d07429"
const LEVELS=["Palm bay","Twin gates","The lookout","Glass gardens","High court","Sun palace"]
var game
var level=0
var lion
var sap
var fork
var camera
var ropes=[]
var targets=[]
var shards=[]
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
	coast.material_override=bg
	coast.position=Vector3(8,4.55,-11)
	add_child(coast)
	var c=g.palette[g.data.skin]
	lion=fighter(true,c[0],c[1])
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
	for i in 19:
		trail.append(shape(self,WHITE,0,0,0,0.1,0.1,0.1))
	world=joint(self)
	island(1.7,7.8,1.35)
	island(14.35,6.9,1.35)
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
	var base=StaticBody3D.new()
	world.add_child(base)
	base.position=Vector3(x,h-1,0)
	collider(base,Vector3(w,2,3))
	shape(base,"91442c",0,-0.22,0,w,1.98,2.7,1)
	shape(base,"65b82c",0,0.78,0,w,0.37,3,1)
	for i in 13:
		var u=(i-6)*w/13
		shape(base,["bd5e36","dc8240","af5730"][i%3],u,-0.1,1.42,w/10,1.57,0.5,1,sin(i*5)*0.13)
		shape(base,"578e24",u,0.68,1.56,1.13,0.54+0.18*sin(i*7),0.44)
		shape(base,"a5dc32",u,0.87,1.64,1.16,0.35,0.48)
		if i%4==1:
			for j in 5: shape(base,"3b9224",u,1.08,1.73,0.13,0.58,0.11,3,j*0.51-1)
			for j in 5: shape(base,"ff5370",u+0.11*sin(j*1.257),1.25+0.11*cos(j*1.257),1.83,0.19,0.19,0.09)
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

func sun_token(x,y):
	var b=rigid(x,y,0.43)
	collider(b,Vector3(0.75,0.75,0.76))
	var face=joint(b)
	for i in 10:
		var a=TAU*i/10
		shape(face,GOLD,0.415*sin(a),0.415*cos(a),0,0.23,0.28,0.17,3,-a)
	shape(face,"ee730c",0,0,0,0.86,0.86,0.31)
	shape(face,GOLD,0,0,0.09,0.73,0.73,0.32)
	shape(face,WHITE,-0.13,0.14,0.24,0.16,0.11,0.055,0,0.5)
	targets.append([b,b.position,face])

func build():
	var x=13.24+0.42*(level%3)
	var h=1.35
	for i in 2+level/2:
		var height=1.25 if level<4 else 1.12
		var span=1.35-i*0.19
		for s in [-1,1]:
			beam(x+s*span,h+height/2,0.53,height,(level+i+s+1)%3!=1)
		if i==0 or (level>=2 and i==2): sun_token(x,h+0.39)
		beam(x,h+height+0.15,span*2+0.87,0.3,false)
		h+=height+0.3
	sun_token(x,h+0.39)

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
		game.data.cash+=40+shots*10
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
	for i in range(targets.size()-1,-1,-1):
		var a=targets[i]
		a[2].rotation.z=t
		if mode!="end" and shots<3 and a[0].position.distance_to(a[1])>0.44:
			burst(a[0].position,WHITE)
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
			dot.position=at+speed()*u-Vector3.UP*4.9*u*(u+1.0/60)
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
