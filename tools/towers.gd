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
		g.hero=level%5
		var success=false
		var attempt=0
		for drop in [0.25,0.85,1.55,-0.1,1.1,0.5,1.85,0.05,1.35]:
			attempt+=1
			g.change("sling")
			var v=g.valley
			for j in 60: await physics_frame
			for a in v.targets:
				if a[0].position.distance_to(a[1])>0.13: print("UNSTABLE ",level+1," ",a[0].position)
			var angles=[]
			while v.mode=="ready" and v.shots>0:
				var aim=v.targets[0][0].position
				var x=1.81
				var y=0.56
				for k in 6:
					var dt=(aim.x-3.74+x)/(x*6.9+v.wind*0.46)
					y=(aim.y-3.74+4.9*dt*(dt+1.0/60.0)-drop)/(6.9*dt-1)
					x=minf(1.81,sqrt(maxf(0.1,3.98-y*y)))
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
