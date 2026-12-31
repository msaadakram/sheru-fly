extends SceneTree
var out=ProjectSettings.globalize_path("res://../build/")
func snap(title):
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+title+".png")
func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.change("menu")
	for j in 16: await process_frame
	await snap("home")
	for i in 12:
		g.hero=i
		g.scenery_id=4+i%5
		g.change("studio")
		g.valley.t=0.6
		await snap("hero"+str(i))
	g.change("roster")
	await snap("roster")
	g.change("themes")
	await snap("themes")
	g.unlocked=52
	for i in 52: g.stars[i]=3-i%3
	for i in 52: g.medals[i]=i%4+1
	g.difficulty=3
	g.course=52
	g.chapter=2
	g.change("map")
	await snap("levels")
	g.set_physics_process(false)
	for i in 4:
		g.hero=i+1
		g.course=[8,35,59,99][i]
		g.scenery_id=i+5
		g.precise=i%2==1
		g.change("sling")
		g.valley.tick(0.02)
		await snap("view"+str(i))
	quit()
