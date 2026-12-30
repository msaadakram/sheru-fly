extends SceneTree
var out=ProjectSettings.globalize_path("res://../build/")
func snap(title):
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+title+".png")
func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.change("menu")
	await snap("home")
	g.unlocked=52
	g.stars.fill(0)
	for i in 52: g.stars[i]=3-i%3
	g.hero=1
	g.course=52
	g.chapter=2
	g.change("map")
	await snap("levels")
	for i in [0,35,59,76,99]:
		g.course=i
		g.hero=(i/20)%2+1
		g.change("sling")
		await snap("level"+str(i+1))
	quit()
