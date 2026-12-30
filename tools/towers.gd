extends SceneTree
var g
var out=ProjectSettings.globalize_path("res://../build/")
var capture=false
func snap(file):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+file+".png")
func pointer(pos,down):
	var e=InputEventMouseButton.new()
	e.pressed=down
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=pos
	g.hud._input(e)
func _initialize():
	capture=DisplayServer.get_name()!="headless"
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g=current_scene
	g.change("menu")
	for i in 10: await process_frame
	if capture: await snap("menu")
	for level in 6:
		g.course=level
		g.change("sling")
		var v=g.valley
		for i in 75 if not capture else 14: await process_frame
		for a in v.targets: assert(a[0].position.distance_to(a[1])<0.1)
		if capture: await snap("bay")
		var start=Vector2(303,409)
		pointer(start,true)
		var motion=InputEventMouseMotion.new()
		motion.position=start+Vector2(-125,64)
		g.hud._input(motion)
		for i in 12: await process_frame
		if capture: await snap("drag")
		pointer(motion.position,false)
		assert(v.mode=="fly")
		for i in 270:
			await process_frame
			if capture and i in [28,70,112]:
				await snap("shot"+str(i))
		for dy in ([35,51] if level in [3,4] else [40,47]):
			if v.mode!="ready": break
			pointer(start,true)
			pointer(start+Vector2(-132,dy),false)
			for i in 290: await process_frame
		print("Level ",level+1," score ",v.score," won ",v.won," mode ",v.mode)
		assert(v.won)
		if capture:
			await snap("end")
			break
	quit()
