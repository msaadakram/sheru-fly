extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.path="user://controls-test.cfg"
	var cfg=ConfigFile.new()
	cfg.set_value("save","game",g.data)
	g.stars[0]=2
	cfg.set_value("towers","stars",g.stars)
	assert(cfg.save(g.path)==OK)
	g.read_save()
	assert(g.unlocked==1 and not g.precise and g.scenery_id==0)
	g.change("menu")
	g.cooldown=0
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_ENTER
	g.hud._input(key)
	assert(g.state=="sling" and g.course==1)
	g.change("studio")
	var press=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.pressed=true
	press.position=Vector2(890,370)
	g.hud._input(press)
	var yaw=g.valley.yaw
	var move=InputEventMouseMotion.new()
	move.relative=Vector2(60,0)
	g.hud._input(move)
	assert(g.valley.yaw>yaw)
	press.pressed=false
	g.hud._input(press)
	g.change("sling")
	press.pressed=true
	g.hud._input(press)
	assert(g.valley.mode=="drag")
	press.pressed=false
	press.canceled=true
	g.hud._input(press)
	assert(g.valley.mode=="ready")
	key.keycode=KEY_UP
	g.hud._input(key)
	assert(g.valley.precision_angle==26)
	assert(g.precise)
	for i in 100:
		g.act("down")
		g.act("more")
	assert(g.valley.precision_angle==0 and g.valley.precision_power==100)
	for i in 100:
		g.act("up")
		g.act("less")
	assert(g.valley.precision_angle==65 and g.valley.precision_power==30)
	for i in 12:
		g.hero=i
		g.scenery_id=i%9
		g.change("sling")
		var v=g.valley
		var count=v.shots
		g.act("shoot")
		g.act("shoot")
		assert(v.mode=="fly" and v.shots==count-1)
		v.toggle_pause()
		g.act("skill")
		assert(v.skill_ready)
		v.toggle_pause()
		if i in [0,4,10,11]:
			g.act("skill")
			assert(v.skill_ready)
			for body in v.world.get_children():
				if body is RigidBody3D and body!=v.ball:
					v.ball.position=body.position+Vector3.LEFT
					break
		g.act("skill")
		assert(not v.skill_ready)
		var velocity=v.ball.linear_velocity
		g.act("skill")
		assert(v.ball.linear_velocity==velocity)
	assert(g.save()==OK)
	g.reset_campaign()
	g.read_save()
	assert(g.precise and g.hero==11 and g.scenery_id==2 and g.unlocked==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
	print("PASS Enter, arrow keys, legacy save, studio rotation, canceled drag, precision bounds, single shot, pause, range, twelve abilities, persistence")
	quit()
