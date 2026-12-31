extends SceneTree
var g
func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g=current_scene
	assert(g.testing)
	g.set_process(false)
	var args=OS.get_cmdline_user_args()
	g.difficulty=int(args[3]) if args.size()>3 else 1
	var start=int(args[1]) if args.size()>1 else 0
	var stop=int(args[2]) if args.size()>2 else 100
	g.path="user://tower-%d-%d.cfg"%[start,g.difficulty]
	for level in range(start,stop):
		g.course=level
		g.hero=level%12
		var success=false
		var attempt=0
		var offsets=[0.25,0.85,1.55,-0.1,1.1,0.5,1.85,0.05,1.35,0.21,-0.38,0.67,1.02,0.44,0.08,1.27,0.31,0.59,0.10,0.96,1.42,0.42,0.72,0.02]
		# Try extra high arcs when the wall blocks the initial trajectories.
		for i in 20: offsets.append(-0.47+0.15*(i%8))
		for drop in offsets:
			attempt+=1
			g.change("sling")
			var v=g.valley
			for j in 60: await physics_frame
			for a in v.targets:
				if a[0].position.distance_to(a[1])>0.13: print("UNSTABLE ",level+1," ",a[0].position)
			var angles=[]
			while v.mode=="ready" and v.shots>0:
				var aim=Vector3.ZERO
				if not v.targets.is_empty(): aim=v.targets[1 if attempt>=10 and attempt%2==0 and v.targets.size()>1 else 0][0].position
				elif is_instance_valid(v.marked) and not v.roof_down: aim=v.marked.position
				elif v.mission==3 and not v.pieces.is_empty(): aim=v.pieces.back()[0].position
				else: aim=Vector3(12,4.5,0)
				if v.siege and not v.targets.is_empty(): aim=Vector3(clampf(aim.x,10.5,17),4.3+0.52*(attempt%5),0)
				var x=1.81
				if attempt>24:
					x=1.34+0.037*((attempt*7+v.shots*3)%10)
				elif attempt>=4 and v.wall_height>0:
					x=[1.54,1.62,1.46,1.69,1.38,1.57,1.63,1.44,1.67,1.52,1.48,1.59,1.65,1.76,1.36,1.51,1.71,1.58,1.41,1.56,1.73][attempt-4]
				var y=0.56
				for k in 6:
					var dt=(aim.x-3.74+x)/(x*6.9+v.wind*0.46)
					y=(aim.y-3.74+4.9*dt*(dt+1.0/60.0)-drop)/(6.9*dt-1)
					x=minf(1.81 if v.wall_height==0 else x,sqrt(maxf(0.1,3.98-y*y)))
					if v.siege and (x<0.6 or not is_finite(x) or not is_finite(y)):
						x=1.5
						y=1.1
				var e=InputEventMouseButton.new()
				e.position=Vector2(320,400)
				e.button_index=MOUSE_BUTTON_LEFT
				e.pressed=true
				g.hud._input(e)
				e.position+=Vector2(-x,clampf(y,0,1.5))*74
				e.pressed=false
				g.hud._input(e)
				assert(v.mode=="fly")
				angles.append(v.pull)
				for j in 350:
					await physics_frame
					if v.mode!="fly": break
			if v.won:
				print("Level ",level+1," won true score ",v.score," left ",v.shots," attempt ",attempt," breaks ",v.breaks," ",angles)
				success=true
				break
		if not success: print("FAILED ",level+1)
	quit()
