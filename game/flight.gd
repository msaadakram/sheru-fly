extends RefCounted
const ITEMS = ["Spring pad","Truck","Bus","Rickshaw","Fan","Spring","Rocket","Coin","Magnet","Mystery","Splash","Sand","Tyres","Balloon","Gold ring"]
const HEIGHT = [0.32,1.65,1.5,1.18,0.35,0.5,0,0,0,0,1,0.07,0.48,0,0]
const ZONES = ["Old Lahore","Anarkali bazaar","Grand Trunk Rd","Port yards","Karachi coast"]
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var objects := []
var boosts := 1
var magnet := 0.0
var age := 0.0
var stable := 0.0
var earned := 0
var bounces := 0
var levels := []
var rng = RandomNumberGenerator.new()
var next := 4.0
var done := false
var power := 0.0
signal hit(id)
func launch(p,up,seed_value):
	rng.seed = seed_value
	power = clampf(p,0,1)
	levels = up.duplicate()
	boosts = 1+levels[4]
	vel = Vector2(10+power*13,7+power*9)*(1+0.035*levels[0])
	if power >= 0.92: vel *= 1.13
	generate()

func generate():
	while next < pos.x+45:
		var kind = rng.randi_range(0,14)
		if next == 4: kind = 7
		var y = HEIGHT[kind]
		if y == 0: y = rng.randf_range(1.2,9.0)
		if next == 4: y = 2.9
		objects.append([kind,Vector2(next,y)])
		for j in 3:
			objects.append([7,Vector2(next+2+j*1.2,y+0.8+sin(j*1.5)*0.45)])
		next += rng.randf_range(8,12)

func boost():
	if boosts <= 0 or done or age > 38: return
	boosts -= 1
	vel.x += 6
	vel.y = maxf(vel.y,6)+5
	hit.emit(6)

func apply_item(k):
	match k:
		0,1,2,3,4,5,12:
			vel.y = [15,9,6,11,16,13,0,0,0,0,0,0,8][k]
			vel.x += [2,1,8,3,0,5,0,0,0,0,0,0,1][k]
			bounces += 1
		6: vel += Vector2(10,6)
		7: earned += 3
		8: magnet = 5
		9: earned += rng.randi_range(12,35)
		10: vel *= 0.55
		11: vel.x *= 0.42
		13: vel.y = maxf(vel.y,0)+6
		14: earned += 45
	hit.emit(k)

func step(dt):
	if done: return
	age += dt
	magnet -= dt
	var old = pos
	vel.x = clampf(vel.x,0,44)*exp(-dt*(0.15-0.005*levels[2]))
	vel.y = clampf(vel.y-18*dt,-32,23)
	pos += vel*dt
	generate()
	for i in range(objects.size()-1,-1,-1):
		var k = objects[i][0]
		var at = objects[i][1]
		var dx = absf(pos.x-at.x)
		if at.x < pos.x-14:
			objects.remove_at(i)
			continue
		if HEIGHT[k] > 0:
			if dx > 1.32 or pos.y > at.y or (vel.y > 0 and old.x >= at.x-1.32): continue
			pos.y = at.y
		elif (pos+Vector2(0,0.65)).distance_to(at) > (5.5 if k==7 and magnet>0 else 1.12): continue
		if age < 38: apply_item(k)
		objects.remove_at(i)
	if pos.y <= 0:
		pos.y = 0
		if vel.y < -3.2 and age < 38:
			vel.y *= -(0.52+0.014*levels[1])
			vel.x *= 0.84
			bounces += 1
			hit.emit(-1)
		else:
			vel.y = 0
			vel.x = move_toward(vel.x,0,dt*14)
			if vel.x < 0.15: stable += dt
	else: stable = 0
	if not pos.is_finite():
		pos = Vector2.ZERO
		done = true
	done = done or stable > 0.42 or age > 46

func payout():
	return int((12+pos.x*0.52+earned+bounces*2+(15 if power>=0.92 else 0))*(1+levels[3]*0.18))
