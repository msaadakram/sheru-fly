extends SceneTree
func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.path="user://progress-test.cfg"
	g.set_process(false)
	g.set_physics_process(false)
	g.change("sling")
	var v=g.valley
	v.shots-=1
	var guard=v.targets[0][0]
	guard.position.x+=0.7
	v.tick(0.016)
	assert(not v.won and v.score==0)
	guard.position.y-=0.9
	v.tick(0.016)
	assert(v.won and v.score==1)
	for id in range(1,100):
		g.cooldown=0
		g.act("next")
		assert(g.course==id and g.valley.level==id)
		g.valley.shots-=2
		g.valley.finish(true)
		await process_frame
	g.read_save()
	assert(g.unlocked==99 and g.stars[0]==3 and g.stars[99]==2)
	g.cooldown=0
	g.act("next")
	assert(g.state=="map" and g.chapter==4)
	g.cooldown=0
	g.act("level0")
	g.valley.shots=0
	g.valley.finish(true)
	g.read_save()
	assert(g.stars[0]==3)
	g.cooldown=0
	g.act("wipe")
	g.read_save()
	assert(g.unlocked==0 and g.stars[0]==0 and g.hero==0)
	print("PASS vertical scoring, all unlock transitions, finish, best stars, reset")
	quit()
