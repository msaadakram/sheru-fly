extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.path="user://material-test.cfg"
	g.set_physics_process(false)
	for i in 13:
		g.cooldown=0
		g.act("sky"+str(i))
		g.reset_campaign()
		g.read_save()
		assert(g.scenery_id==i)
		g.change("sling")
		assert(g.valley.region==(0 if i==0 else i+4))
		await process_frame
	var v=g.valley
	var ice=v.supports[0]
	var wood=v.supports[1]
	assert(ice.ice and not wood.ice)
	var dt=1.0/60
	for i in 20:
		for support in v.supports:
			support.body.linear_velocity+=Vector3.DOWN*9.8*dt
		v.stress(dt)
	assert(ice.damage==0 and wood.damage==0)
	for piece in [ice,wood]:
		piece.body.linear_velocity+=Vector3.RIGHT*4
	v.stress(dt)
	assert(v.breaks==1 and ice.body.is_queued_for_deletion())
	assert(wood.damage>0 and wood.damage<1)
	var before=v.world.get_child_count()
	wood.body.linear_velocity+=Vector3.RIGHT*5
	v.stress(dt)
	assert(v.breaks==2 and v.world.get_child_count()==before+2)
	var half1=v.world.get_child(-1)
	var half2=v.world.get_child(-2)
	assert(is_equal_approx(half1.mass+half2.mass,wood.body.mass))
	assert(((half1.linear_velocity+half2.linear_velocity)*0.5).is_equal_approx(wood.body.linear_velocity))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
	print("PASS thirteen scenery selections, free fall, ice shatter, accumulated damage, timber split, mass and linear momentum")
	quit()
