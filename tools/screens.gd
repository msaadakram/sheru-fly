extends SceneTree
var g
var out=ProjectSettings.globalize_path("res://../build/")
func snap(title):
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(out+title+".png")==OK)

func tap(key):
	assert(g.hud.buttons.has(key))
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=g.hud.buttons[key].get_center()
	g.cooldown=0
	g.hud._input(e)

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g=current_scene
	g.set_physics_process(false)
	g.change("menu")
	await snap("distance-menu")
	for title in ["upgrade","settings","studio"]:
		tap(title)
		await snap(title)
		tap("menu" if title=="studio" else "back")
		await process_frame
	tap("play")
	await snap("guide")
	tap("skip")
	g._physics_process(0.72)
	await snap("aim")
	seed(123)
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=Vector2(444,415)
	g.hud._input(e)
	var movie="--frames" in OS.get_cmdline_user_args()
	g.set_process(false)
	for i in 2800:
		if i==112: g.act("boost")
		g._physics_process(1.0/60)
		if i%4==0:
			g._process(4.0/60)
			if movie and i<480: await snap("frames/%04d"%(i/4))
			elif i%40==0: await process_frame
		if i==76: await snap("fly")
		if i==200: await snap("city")
		if g.state=="result": break
	assert(g.state=="result")
	g._process(0.1)
	await snap("result")
	tap("aim")
	assert(g.state=="aim")
	print("PASS rendered menu, guide, aim, flight, results, retry")
	quit()
