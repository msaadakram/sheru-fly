extends SceneTree
var g
func press(key):
	g.cooldown=0
	g.act(key)
func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g=current_scene
	assert(g.testing)
	g.change("menu")
	press("sling")
	var v=g.valley
	v.pull=Vector2(1.72,0.9)
	v.fire()
	for i in 18: await physics_frame
	press("hold")
	var at=v.ball.position
	for i in 20: await physics_frame
	assert(v.ball.position.distance_to(at)<0.01)
	press("hold")
	for i in 6: await physics_frame
	assert(v.ball.position.x>at.x+0.2)
	press("again")
	assert(g.valley.shots==3 and g.valley.mode=="ready")
	g.valley.finish(true)
	press("next")
	assert(g.valley.level==1 and g.valley.shots==3)
	press("menu")
	press("play")
	assert(not g.valley and g.art.visible)
	print("PASS pause, resume, retry, next tower, distance mode")
	quit()
