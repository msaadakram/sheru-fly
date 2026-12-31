extends SceneTree
const C=preload("res://campaign.gd")
func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.path="user://mission-check.cfg"
	g.set_physics_process(false)
	g.change("missions")
	g.act("level1")
	assert(g.state=="missions")
	for id in [1,2,3,19]:
		g.course=id
		g.change("sling")
		var v=g.valley
		v.shots-=1
		for a in v.targets: a[0].position.y-=1
		v.tick(1.0/60)
		assert(v.targets.is_empty() and not v.won and not v.objective_done())
		if v.marked: v.marked.position.x+=0.66
		if v.mission==3:
			for j in v.quota: v.pieces[j][0].position.x+=0.61
		if v.gate:
			v.tick(1.0/60)
			assert(not v.won)
			v.pull=Vector2(1.6,0.65)
			v.fire()
			v.ball.position=v.gate.position
		v.tick(1.0/60)
		assert(v.won and v.objective_done())
	g.reset_campaign()
	g.course=0
	g.change("sling")
	g.valley.shots=0
	g.valley.finish(true)
	assert(g.crowns[0]==0 and g.stars[0]==1)
	for id in 5:
		g.course=id
		g.change("sling")
		var v=g.valley
		v.shots-=1
		v.breaks=1
		v.skill_ready=id!=4
		v.finish(true)
		assert(v.crown_reward==(210 if id==4 else 60))
		g.change("sling")
		g.valley.shots-=1
		g.valley.breaks=1
		g.valley.skill_ready=id!=4
		g.valley.finish(true)
		assert(g.valley.crown_reward==0)
	g.read_save()
	assert(g.crowns.count(1)==5 and C.trail_rank(5)==1 and C.trail_rank(100)==6)
	g.cooldown=0
	g.act("missing")
	assert(g.board_page==1)
	g.cooldown=0
	g.act("wipe")
	g.read_save()
	assert(g.crowns.count(1)==0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
	print("PASS locked mission, guard-only rejection, ring, roof, demolition, combined finale, one-time rewards, milestone, trails, reload and reset")
	quit()
