extends SceneTree
var g
var out=ProjectSettings.globalize_path("res://../build/")
func snap(title):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+title+".png")
func point(pos,pressed):
	var e=InputEventMouseButton.new()
	e.position=pos
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=pressed
	g.hud._input(e)
func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g=current_scene
	g.change("menu")
	for i in 18: await process_frame
	await snap("menu")
	point(g.hud.buttons.sling.get_center(),true)
	for i in 12: await process_frame
	await snap("bay")
	for n in 3:
		var start=Vector2(303,409)
		var target=start+[Vector2(-125,64),Vector2(-132,40),Vector2(-132,47)][n]
		point(start,true)
		for j in 14:
			var move=InputEventMouseMotion.new()
			move.position=start.lerp(target,smoothstep(0,13,j))
			g.hud._input(move)
			await process_frame
		if n==0: await snap("drag")
		point(target,false)
		for j in 103:
			await process_frame
			if n==0 and j in [9,23,36]: await snap("shot"+str(j))
			if g.valley.mode!="fly": break
		if g.valley.mode=="end": break
	for i in 32: await process_frame
	await snap("end")
	print("Rendered score ",g.valley.score," win ",g.valley.won)
	g.music.stop()
	for i in 5: await process_frame
	quit()
