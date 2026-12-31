extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	g.path="user://mission-demo.cfg"
	g.hero=7
	g.scenery_id=11
	g.unlocked=3
	for i in 3:
		g.stars[i]=3
		g.crowns[i]=1
	g.change("menu")
	var input=InputEventMouseButton.new()
	input.button_index=MOUSE_BUTTON_LEFT
	for action in ["missions","level3"]:
		for frame in 26: await process_frame
		input.position=g.hud.buttons[action].get_center()
		input.pressed=true
		g.hud._input(input)
		input.pressed=false
		g.hud._input(input)
	for frame in 18: await process_frame
	input.position=Vector2(306,390)
	input.pressed=true
	g.hud._input(input)
	for i in 17:
		var movement=InputEventMouseMotion.new()
		movement.position=input.position+Vector2(-1.81,0.552443)*74*smoothstep(0,16,i)
		g.hud._input(movement)
		await process_frame
	input.position+=Vector2(-1.81,0.552443)*74
	input.pressed=false
	g.hud._input(input)
	for frame in 85: await process_frame
	print("Demolition win ",g.valley.won," beams ",g.valley.collapsed," crowns ",g.crowns.count(1))
	g.music.stop()
	for i in 5: await process_frame
	quit()
