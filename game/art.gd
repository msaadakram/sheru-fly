extends Node3D
const INK="17213b"
const GOLD="ffbc26"
const RED="f33241"
const WHITE="fff5df"
const GREEN="18b77d"
const BLUE="12cbe4"
var mats={}
var meshes=[]
func _init():
	var ball=SphereMesh.new()
	ball.radial_segments=12
	ball.rings=7
	var tube=CylinderMesh.new()
	tube.radial_segments=16
	tube.height=1
	var cone=CylinderMesh.new()
	cone.top_radius=0
	cone.height=1
	cone.radial_segments=8
	var ring=TorusMesh.new()
	ring.outer_radius=0.5
	ring.inner_radius=0.34
	ring.rings=20
	ring.ring_segments=6
	meshes=[ball,BoxMesh.new(),tube,cone,ring]

func joint(parent,x=0,y=0,z=0):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=Vector3(x,y,z)
	return n

func shape(n,c,x,y,z,w,h,d,type=0,tilt=0):
	var m=MeshInstance3D.new()
	m.mesh=meshes[type]
	if not mats.has(c):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(c)
		mat.roughness=0.62
		mats[c]=mat
	m.material_override=mats[c]
	m.scale=Vector3(w,h,d)
	m.rotation.z=tilt
	m.position=Vector3(x,y,z)
	n.add_child(m)
	return m

func fighter(lion,glove,outfit):
	var skin=WHITE if lion else GREEN
	var trim="bccede" if lion else "036453"
	var n=joint(self)
	var body=joint(n)
	body.name="Body"
	shape(body,skin,0,0,0,0.73,0.93,0.52)
	shape(body,skin,0,0.17,0,1,0.52,0.58)
	shape(body,WHITE if lion else "fce489",0,0,0.19,0.53,0.71,0.22)
	shape(body,outfit,0,-0.34,0,0.75,0.42,0.56)
	shape(body,GOLD,0,-0.24,0,0.73,0.12,0.57,2)
	shape(body,INK,0,-0.24,0.29,0.18,0.15,0.05,1)
	shape(body,GOLD,0,-0.24,0.33,0.1,0.1,0.04,1,0.78)
	var head=joint(body,0,0.69,0)
	head.name="Head"
	if lion:
		for i in 15:
			var a=i*TAU/15
			var lock=shape(head,trim if i%2 else "eaf4ff",sin(a)*0.49,cos(a)*0.47,0,0.36,0.56,0.55,3,-a)
			lock.rotation.x=0.14
		shape(head,"ebf6ff",0,0,0,1.18,1.21,0.83)
	else:
		shape(head,trim,0,-0.09,-0.1,1.46,1.23,0.48)
		shape(head,"98de53",0,-0.11,0.03,1.3,1.06,0.41)
	shape(head,skin,0,0,0.23,1.02,0.94,0.79)
	for s in [-1,1]:
		if lion:
			shape(head,WHITE,s*0.45,0.39,0.15,0.31,0.32,0.22)
			shape(head,"e89781",s*0.45,0.39,0.26,0.18,0.19,0.08)
			shape(head,INK,s*0.19,0.04,0.59,0.135,0.18,0.062)
			shape(head,WHITE,s*0.19-0.017,0.07,0.62,0.04,0.048,0.02)
			shape(head,"543c49",s*0.21,0.165,0.585,0.27,0.075,0.06,0,s*0.34)
			shape(head,"ffe3bc",s*0.119,-0.14,0.61,0.3,0.24,0.14)
		else:
			shape(head,GOLD,s*0.224,0.067,0.6,0.49,0.29,0.09,0,s*0.17)
			shape(head,INK,s*0.224,0.067,0.63,0.44,0.24,0.09,0,s*0.17)
			shape(head,BLUE,s*0.25,0.1,0.677,0.125,0.022,0.012,1,0.65)
			shape(head,WHITE,s*0.17,-0.285,0.63,0.08,0.18,0.07,3,PI)
		var arm=joint(body,s*0.42,0.2,0)
		arm.name="Arm"+str(s)
		shape(arm,skin,0,-0.19,0,0.37,0.55,0.38)
		shape(arm,GOLD,0,-0.38,0.11,0.38,0.15,0.38,2)
		shape(arm,glove,0,-0.52,0.25,0.47,0.48,0.57)
		shape(arm,glove,-s*0.18,-0.48,0.37,0.22,0.27,0.28)
		var leg=joint(n,s*0.2,-0.4,0)
		leg.name="Leg"+str(s)
		shape(leg,skin,0,-0.19,0,0.32,0.46,0.36)
		shape(leg,outfit,0,-0.09,0,0.37,0.23,0.41,2)
		shape(leg,INK,0,-0.43,0.07,0.4,0.32,0.58)
		shape(leg,GOLD,0,-0.52,0.08,0.41,0.08,0.57,2)
	if lion:
		shape(head,INK,0,-0.068,0.688,0.19,0.13,0.09)
		shape(head,INK,0,-0.261,0.575,0.17,0.039,0.08)
	else:
		shape(head,"fce489",0,-0.15,0.5,0.74,0.29,0.4)
		for s in [-1,1]: shape(head,trim,s*0.09,-0.11,0.695,0.033,0.05,0.02)
	return n

func pose(n,t,fly,action,win=false):
	var body=n.get_node("Body")
	body.position.y=sin(t*3)*0.03
	body.get_node("Head").rotation.y=0.13*sin(t*2)-action*0.4
	for s in [-1,1]:
		var arm=body.get_node("Arm"+str(s))
		arm.rotation.z=s*(0.34+0.08*sin(t*4)+action*1.3)
		arm.rotation.x=-0.39
		if fly: arm.rotation.z=s*(2.84+0.13*sin(t*8))
		elif win: arm.rotation.z=s*(2.3+0.34*sin(t*9))
		n.get_node("Leg"+str(s)).rotation.x=s*(0.35*sin(t*9) if fly else 0.06)

func glove_machine(color):
	var base=joint(self,-1.56,0,0.4)
	shape(base,INK,0,0.15,0,1.16,0.3,0.84,1)
	shape(base,"46648d",0,0.62,0,0.49,1,0.6,1)
	for i in 3: shape(base,GOLD,0,0.38+i*0.18,0.31,0.31,0.09,0.05,1)
	var fist=joint(base,0,1.12,0)
	for i in 6: shape(fist,"a4cfea",-0.55+i*0.12,0,0,0.65,0.65,0.65,4,PI/2)
	shape(fist,GOLD,0.06,0,0,0.93,0.28,0.94,2,PI/2)
	shape(fist,color,0.55,0,0,1.1,1.04,0.99)
	shape(fist,color,0.31,-0.27,0.34,0.63,0.51,0.42)
	return fist

func prop(k):
	var n=joint(self)
	if k in [1,2,3]:
		var h=[0,1.65,1.5,1.18][k]
		shape(n,[RED,BLUE,"fd9139",GREEN][k],0,-h/2,0,2.42,h,1,1)
		for i in [-1,0,1]:
			shape(n,INK,i*0.74,-0.39,0.51,0.6,0.49,0.1,1)
			shape(n,GOLD,i*0.74,-0.81,0.51,0.52,0.13,0.1,1)
			if i:
				shape(n,INK,i*0.77,-h+0.14,0.52,0.57,0.57,0.27)
				shape(n,WHITE,i*0.77,-h+0.14,0.65,0.29,0.29,0.1)
	elif k==7:
		shape(n,"e38912",0,0,0,0.55,0.55,0.18)
		shape(n,GOLD,0,0,0.05,0.48,0.48,0.18)
		shape(n,WHITE,0,0,0.15,0.15,0.25,0.03,1,0.1)
	elif k==14: shape(n,GOLD,0,0,0,2.4,2.4,2.4,4,PI/2).rotation=Vector3(PI/2,0,0)
	elif k in [6,8,9,13]:
		shape(n,{6:RED,8:BLUE,9:"ac50ff",13:"ff6196"}[k],0,0,0,1,1.21,0.8,1 if k==9 else 0)
		var l=Label3D.new()
		n.add_child(l)
		l.position.z=0.45
		l.text={6:"↑",8:"U",9:"?",13:"+"}[k]
		l.font_size=94
	else:
		var h=preload("res://flight.gd").HEIGHT[k]
		shape(n,INK,0,-h/2,0,2.32,h,0.8,1)
		shape(n,{0:RED,4:GREEN,5:GOLD,10:BLUE,11:"ffcd81",12:"5b7291"}[k],0,-0.05,0,2.56,0.15,0.95,1)
		for i in [-1,0,1]:
			shape(n,WHITE,i*0.67,-0.07,0.49,0.21,0.14,0.04,1,-0.45)
	return n

func block(index):
	var n=joint(self,index*6)
	var zone=posmod(floori(maxi(0,index)/6.0),5)
	var h=3.1+posmod(index*17,5)*0.68
	shape(n,"45526c",0,-0.2,0,6.01,0.4,6,1)
	shape(n,"ffd973",0,0.01,1.8,3.6,0.016,0.14,1)
	shape(n,"dfbc9d",0,-0.24,3,6,0.38,0.2,1)
	shape(n,"438ba8",0,3,-15,10,6+posmod(index*3,7),4)
	shape(n,WHITE,0,8+posmod(index,3),-13,5,1,1)
	shape(n,WHITE,-1,8.45+posmod(index,3),-13,2.4,1.25,1)
	if zone==4:
		shape(n,BLUE,0,-0.14,-9,6.1,0.25,13,1)
		shape(n,RED,0,0,-6,3,0.7,1)
		shape(n,WHITE,0,1,-6,1.55,2,0.25,3)
	elif zone==2:
		shape(n,"6c8196",0,2,-8,6.03,0.5,2,1)
		shape(n,"bfd7e6",0,1,-8,0.6,2,1,1)
		shape(n,GREEN,0,3.22,-7,4,1.2,0.1,1)
	else:
		var paint=["ef916b","ffca66","41c7b8","b28acc","fa8692"][posmod(index,5)]
		shape(n,paint,0,h/2,-6,5.8,h,3,1)
		shape(n,WHITE,0,h,-6,6,0.21,3.2,1)
		shape(n,INK,0,0.84,-4.48,4.8,1.68,0.12,1)
		for i in range(-3,4):
			shape(n,RED if i%2 else WHITE,i*0.72,1.83,-4,0.72,0.19,1.13,1).rotation.x=0.32
			if h>3.2 and i%2:
				shape(n,"356184",i*0.74,h-0.73,-4.44,0.89,1.04,0.14,1)
		if zone==3:
			shape(n,GOLD,0,h+2,-6,0.3,4,0.3,1)
			shape(n,GOLD,1,h+4,-6,5,0.35,0.3,1)
		elif zone==1:
			shape(n,RED,1,1.71,-3,2.36,0.86,2.36,3)
			shape(n,"964730",1,0.8,-3,0.14,1.6,0.14,2)
		elif index%2:
			shape(n,BLUE,0,h+0.62,-6,1.7,1.5,1.7)
			shape(n,GOLD,0,h+1.6,-6,0.31,0.92,0.31,3)
		else: shape(n,INK,0,h+0.61,-6,1.33,1.2,1.33,2)
	var sign=Label3D.new()
	n.add_child(sign)
	sign.position=Vector3(0,3.2 if zone==2 else 2.74,-6.8 if zone==2 else -4.28)
	sign.text=["LAHORE   •   CHAI","BAZAAR","M-2    ↑","KARACHI PORT","SEA VIEW"][zone]
	sign.font_size=48
	sign.outline_size=10
	if zone==4 or index==-1: sign.visible=false
	if index in [-1,0]: return n
	shape(n,"8d5034",2.75,1,-3,0.27,2,0.28,2)
	for s in [-1,1]: shape(n,"48bd68",2.75+s*0.52,2.1,-3,1.85,0.84,1,0,s*0.58)
	return n
