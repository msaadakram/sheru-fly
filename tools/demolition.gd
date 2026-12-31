extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	g.path="user://demolition-demo.cfg"
	g.scenery_id=9
	g.hero=2
	g.course=96
	g.difficulty=4
	g.change("sling")
	var v=g.valley
	for action in ["zoom_in","zoom_in","zoom_in","zoom_reset"]:
		for frame in 13: await process_frame
		g.act(action)
	for frame in 20: await process_frame
	var e=InputEventMouseButton.new()
	e.position=Vector2(350,350)
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	g.hud._input(e)
	for i in 16:
		var motion=InputEventMouseMotion.new()
		motion.position=e.position+Vector2(-1.81,0.87)*74*smoothstep(0,15,i)
		g.hud._input(motion)
		await process_frame
	e.position+=Vector2(-1.81,0.87)*74
	e.pressed=false
	g.hud._input(e)
	for i in 65:
		await process_frame
		if i in [23,30,37]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/collapse%d.png"%i))
	print("Broken beams ",v.breaks," guards down ",v.score)
	g.music.stop()
	for i in 5: await process_frame
	quit()
