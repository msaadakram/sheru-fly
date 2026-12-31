extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.path="user://abilities.cfg"
	for hero in range(5,12):
		g.hero=hero
		g.change("sling")
		var v=g.valley
		for j in 30: await physics_frame
		v.pull=Vector2(1.81,0.59)
		v.fire()
		for j in (39 if hero>=10 else 8): await physics_frame
		var before=v.ball.linear_velocity
		var mass=v.ball.mass
		g.act("skill")
		assert(not v.skill_ready)
		match hero:
			5: assert(v.ball.linear_velocity.x>before.x+4)
			6: assert(v.ball.gravity_scale<0.4)
			7: assert(is_equal_approx(v.ball.mass,2*mass))
			8: assert(v.ball.linear_velocity.x<before.x*0.5)
			9: assert(v.ball.physics_material_override.bounce>0.9)
			10,11:
				for j in 3: await physics_frame
				if hero==10: assert(v.supports.any(func(piece): return absf(piece.body.angular_velocity.z)>0.1))
				else: assert(v.targets.is_empty() or v.targets[0][0].linear_velocity.y>0.1)
		print("PASS ",v.Campaign.HEROES[hero]," in flight")
	quit()
