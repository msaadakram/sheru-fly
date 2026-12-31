extends SceneTree

func _initialize():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.set_physics_process(false)
	g.testing=false
	g.data.settings[0]=false
	g.settings()
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")))
	var capture=AudioEffectCapture.new()
	capture.buffer_length=1.0
	var bus=AudioServer.get_bus_index("Effects")
	AudioServer.add_bus_effect(bus,capture)
	g.sound("release")
	var next=g.fx_index
	g.sound("release")
	assert(g.fx_index==next)
	await create_timer(0.24).timeout
	var peak=0.0
	for sample in capture.get_buffer(capture.get_frames_available()):
		peak=maxf(peak,absf(sample.x))
	print("Captured ",capture.get_pushed_frames()," frames, peak ",peak)
	assert(peak>0.001)
	AudioServer.remove_bus_effect(bus,0)
	g.data.settings[1]=false
	g.settings()
	g.sound("crown")
	assert(g.fx_index==next and AudioServer.is_bus_mute(bus))
	for player in g.fx_players: assert(not player.playing)
	g.data.settings[1]=true
	g.settings()
	for file in DirAccess.get_files_at("res://"):
		if not file.ends_with(".wav") or file in ["play.wav","menu.wav"]: continue
		g.fx_time+=1
		var id=file.get_basename()
		g.sound(id)
		var player=g.fx_players[g.fx_index-1]
		assert(player.stream.resource_path=="res://"+file and player.playing)
		assert(player.stream.get_length()>0)
	assert(g.fx_streams.size()==32)
	for id in g.ITEM_FX: assert(g.fx_streams.has(id))
	g.testing=true
	g.difficulty=4
	g.change("sling")
	for id in g.valley.POWER_FX: assert(g.fx_streams.has(id))
	g.testing=false
	g.fx_time+=1
	var v=g.valley
	v.pull=Vector2(1.7,0.8)
	v.fire()
	assert(g.fx_players[g.fx_index-1].stream==g.fx_streams.release)
	for piece in v.supports:
		if piece.kind=="steel":
			v.impact(piece.body)
			assert(g.fx_players[g.fx_index-1].stream==g.fx_streams.steel)
			break
	g.data.settings[1]=false
	g.settings()
	await create_timer(0.2).timeout
	print("PASS 32 effects, bus capture peak ",peak,", music separation, muting, cooldown, Distance and hero mappings, release and steel contact")
	quit()
