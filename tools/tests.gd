extends SceneTree
const F=preload("res://flight.gd")
func _initialize():
	var lo=INF
	var hi=0
	var total=0
	var zones={}
	var counts={}
	for i in 120:
		var f=F.new()
		var level=i%4
		f.launch((i%30)/29.0,[level*6,level*5,level*4,level*3,level],i+7)
		f.hit.connect(func(k): counts[k]=counts.get(k,0)+1)
		for tick in 2820:
			if tick==90 and i%3: f.boost()
			f.step(1.0/60)
			zones[int(f.pos.x/36)%5]=true
			assert(f.pos.is_finite() and f.pos.y>=0 and f.vel.is_finite())
			assert(f.objects.size()<40)
			if f.done: break
		assert(f.done and f.age<46 and f.pos.y==0 and f.stable>=0.42)
		assert(f.payout()>0)
		lo=minf(lo,f.pos.x)
		hi=maxf(hi,f.pos.x)
		total+=f.payout()
	print("120 flights ",lo," to ",hi," m. Mean payout ",total/120.0," zones ",zones.size()," contacts ",counts)
	assert(zones.size()==5 and counts.size()==16)
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	assert(g.testing)
	g.set_physics_process(false)
	g.set_process(false)
	g.change("menu")
	g.act("play")
	assert(g.state=="guide")
	for key in ["skip","pause","resume","launch"]:
		g.cooldown=0
		g.act(key)
	assert(g.state=="punch")
	g.act("launch")
	for i in 18: g._physics_process(1.0/60)
	assert(g.state=="fly")
	g.act("pause")
	var p=g.flight.pos
	g._physics_process(1)
	assert(g.flight.pos==p)
	g.act("resume")
	for i in 2900: g._physics_process(1.0/60)
	assert(g.state=="result" and g.record and g.data.cash==g.flight.payout())
	g.read_save()
	assert(g.data.cash==g.flight.payout() and g.data.best>0)
	g.data.cash=0
	g.act("buy0")
	assert(g.data.up[0]==0)
	g.data.cash=10000000
	for i in 5:
		for j in 22:
			g.cooldown=0
			g.act("buy"+str(i))
	assert(g.data.up==g.CAPS)
	g.cooldown=0
	g.act("kit2")
	g.read_save()
	assert(g.data.skin==2)
	var cfg=ConfigFile.new()
	cfg.set_value("save","game",{"up":[]})
	cfg.save(g.path)
	g.read_save()
	assert(g.data==g.DEFAULT)
	for i in 12:
		g.change("aim")
		g._physics_process(0.5)
		g.act("launch")
		g._physics_process(0.25)
		assert(g.state=="fly")
	print("PASS menu, tutorial, pause, launch, result, rewards, save, shop, caps, invalid data, restart")
	quit()
