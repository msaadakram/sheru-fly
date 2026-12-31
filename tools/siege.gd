extends SceneTree
var g

func touch(index,point,down):
	var e=InputEventScreenTouch.new()
	e.index=index
	e.position=point
	e.pressed=down
	g.hud._input(e)

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g=current_scene
	assert(g.testing)
	g.path="user://siege-test.cfg"
	g.change("menu")
	g.cooldown=0
	g.act("siege")
	assert(g.state=="map" and g.difficulty==4)
	g.course=93
	g.change("sling")
	var v=g.valley
	assert(v.siege and v.targets.size()==3 and v.tallest==6)
	var start=Vector2(350,380)
	touch(0,start,true)
	var mouse=InputEventMouseButton.new()
	mouse.position=start
	mouse.button_index=MOUSE_BUTTON_LEFT
	mouse.pressed=true
	g.hud._input(mouse)
	assert(v.mode=="drag")
	touch(1,start+Vector2(100,0),true)
	var move=InputEventScreenDrag.new()
	move.index=1
	move.position=start+Vector2(160,0)
	g.hud._input(move)
	touch(1,move.position,false)
	touch(0,start,false)
	mouse.pressed=false
	g.hud._input(mouse)
	assert(v.mode=="ready" and v.shots==v.max_shots and is_equal_approx(v.zoom,1.6))
	for i in 60: await physics_frame
	assert(absf(v.camera.size-15.2/1.6)<0.01)
	for i in 10: g.act("zoom_in")
	assert(v.zoom==1.9)
	mouse.pressed=true
	mouse.button_index=MOUSE_BUTTON_WHEEL_DOWN
	for i in 10: g.hud._input(mouse)
	assert(v.zoom==0.8)
	g.act("zoom_reset")
	v.toggle_pause()
	g.act("zoom_in")
	assert(v.zoom==1.0)
	v.toggle_pause()
	for i in 240: await physics_frame
	for a in v.targets: assert(a[0].position.distance_to(a[1])<0.01)
	var pieces={}
	for p in v.supports: pieces[p.kind]=p
	v.pull=Vector2(1.7,0.87)
	v.fire()
	for kind in ["brick","steel","stone"]:
		pieces[kind].body.linear_velocity=Vector3.RIGHT*5
	v.stress(1.0/60)
	assert(pieces.brick.body.is_queued_for_deletion())
	assert(pieces.stone.damage>0 and pieces.stone.damage<1 and pieces.steel.damage==0)
	pieces.stone.body.linear_velocity=Vector3.LEFT*5
	v.stress(1.0/60)
	assert(pieces.stone.body.is_queued_for_deletion())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
	print("PASS Siege entry, pinch cancels drag, camera, wheel, limits, reset, pause, level 94 stability, brick, stone, steel")
	quit()
