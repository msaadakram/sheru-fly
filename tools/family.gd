extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.path="user://family-demo.cfg"
	g.scenery_id=6
	g.change("roster")
	for i in [0,5,6,7,8,9,10,11]:
		g.cooldown=0
		g.act("hero"+str(i))
		assert(g.hero==i)
		for j in 22:
			g.valley.yaw=-0.6+0.91*smoothstep(0,21,j)
			await process_frame
	print("PASS family previews")
	quit()
