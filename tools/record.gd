extends SceneTree
var g
var finale=false
var out=ProjectSettings.globalize_path("res://../build/")
func snap(title):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+("final-" if finale else "")+title+".png")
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
	finale="--finale" in OS.get_cmdline_user_args()
	g.scenery_id=12 if finale else 10
	g.difficulty=3 if finale else 1
	if finale:
		g.path="user://demo.cfg"
		g.stars.fill(2)
		g.stars[99]=0
		g.unlocked=99
		g.course=99
	g.change("menu")
	for i in 18: await process_frame
	await snap("menu")
	point(g.hud.buttons.map.get_center(),true)
	for i in 16: await process_frame
	point(g.hud.buttons.roster.get_center(),true)
	for i in 12: await process_frame
	point(g.hud.buttons["hero11" if finale else "hero5"].get_center(),true)
	for i in 18: await process_frame
	point(g.hud.buttons.choose.get_center(),true)
	for i in 16: await process_frame
	point(g.hud.buttons["level99" if finale else "level0"].get_center(),true)
	for i in 12: await process_frame
	await snap("bay")
	for n in 3:
		var start=Vector2(303,409)
		var target=start+[Vector2(-134,44),Vector2(-132,40),Vector2(-132,47)][n]
		if finale:
			target=start+[Vector2(-116.927,89.89),Vector2(-119.53,86.643),Vector2(-129.727,70.466)][n]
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
	print("Rendered score ",g.valley.score," win ",g.valley.won," breaks ",g.valley.breaks)
	g.music.stop()
	for i in 5: await process_frame
	quit()
