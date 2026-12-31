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
	assert(g.valley.shots==5 and g.valley.mode=="ready")
	g.valley.finish(true)
	press("next")
	assert(g.valley.level==1 and g.valley.shots==5)
	g.read_save()
	assert(g.unlocked==1 and g.stars[0]>0)
	press("map")
	press("level99")
	assert(g.state=="map")
	press("roster")
	press("hero10")
	assert(g.hero==10)
	press("rightHero")
	assert(g.hero==11)
	press("rightHero")
	assert(g.hero==0)
	press("leftHero")
	press("choose")
	assert(g.state=="map" and g.hero==11)
	g.read_save()
	assert(g.hero==11)
	press("hero2")
	press("mode")
	g.read_save()
	assert(g.hero==2 and g.difficulty==2)
	press("level1")
	assert(g.valley.shots==4)
	press("map")
	press("mode")
	assert(g.difficulty==3)
	press("level1")
	assert(g.valley.shots==3 and g.valley.wall_height>0)
	g.valley.shots-=1
	g.valley.finish(true)
	g.read_save()
	assert(g.medals[1]==4 and g.difficulty==3)
	press("map")
	press("mode")
	press("level0")
	assert(g.valley.siege and g.valley.shots==3)
	g.valley.shots-=1
	g.valley.finish(true)
	g.read_save()
	assert(g.difficulty==4 and g.medals[0]==5)
	press("map")
	press("mode")
	press("level0")
	assert(g.valley.shots==6)
	press("menu")
	press("play")
	assert(not g.valley and g.art.visible)
	print("PASS pause, resume, retry, next tower, distance mode")
	quit()
