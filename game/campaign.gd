extends RefCounted
const WORLDS=["Palm Bay","Ember Dunes","Frost Ridge","Jade Falls","Neon Heights"]
const RANKS=["Rookie","Scout","Ranger","Expert","Master"]
const HEROES=["Sheru","Zara","Ayaan","Ember","Bolt","Raja","Noor","Veer","Tara","Kabir","Meera","Baba"]
const ROLES=["Team captain","Pilot","Sprinter","Scout","Engineer","Father","Mother","Brother","Sister","Cousin","Aunt","Grandfather"]
const COLORS=["ffbf3b","ff8667","45e5d8","ff995c","83deff","ffba37","ff92cd","58d7ff","ba9cff","83efaa","ff7e74","ffdc87"]
const MOVES=["Shockwave","Sky lift","Dash","Dive","Gravity pulse","Royal rush","Moon glide","Heavy hit","Sky turn","Ricochet","Cyclone","Thunder clap"]
const HINTS=["Push nearby blocks outward","Leap higher during flight","Burst forward mid-flight","Strike down from above","Pull nearby blocks inward","Charge forward and upward","Float gently past the wall","Double mass and drive downward","Brake and rise for a short landing","Bounce higher on the next impact","Spin nearby beams off balance","Lift nearby beams and guards"]
const SCENES=["World default","Blossom Lake","Lava Peaks","Aurora Bay","Sky Citadel","Lantern Rain","Maple Keep","Orbit Isles","Snowbound","Sunrise Plains","Glow Grove","Sailor Bay","Festival Palace"]
const MODES=["Casual","Classic","Expert","Legend","Siege"]
const SHOTS=[5,4,4,3,3]
const LAND=[
	["a5dc32","578e24","bd5e36","ff5370"],
	["ffdb79","e58933","a73f2a","e32452"],
	["f1ffff","89dcff","416db6","2dc6fc"],
	["7ff175","138e68","20585b","ff7cdc"],
	["43fffa","7159ef","302566","ff56ea"],
	["ffbfd9","c65088","704371","ff4561"],
	["ff9a27","c23524","44314d","ffbd33"],
	["6cffd9","1987a3","244580","adeeff"],
	["fffcdc","ffaf54","996cc0","ffaefa"],
	["4acdc7","126479","38415f","ff8253"],
	["ffb045","b83923","80382c","fff69c"],
	["93edff","7539ba","281452","ff70da"],
	["f5ffff","6cc5e9","426497","f36442"],
	["ffd564","c37525","81391b","ff6050"],
	["46fac7","14757e","282957","fa74fa"],
	["ffe297","cc8a47","634038","e45c47"],
	["ff858f","823561","381958","ffcd32"]]
const PLANS=[
	[1],[2],[1,1],[1,2],[2,1],
	[2,2],[1,3],[3,1],[1,2,1],[2,1,2],
	[3],[2,3],[3,2],[1,1,2],[2,2,1],
	[1,3,1],[2,1,3],[3,2,1],[2,3,2],[3,2,3]]
static func layout(level):
	var chapter=level/20
	var plan=PLANS[level%20].duplicate()
	if chapter%2: plan.reverse()
	if chapter>=2 and plan.size()==1: plan.append(1+chapter%2)
	if chapter>=3 and plan.size()==2 and level%20>4: plan.insert(1,1)
	return plan

static func texture(region):
	if region==0: return preload("res://valley.png")
	var image=AtlasTexture.new()
	image.atlas=preload("res://worlds.png") if region<5 else preload("res://skies.png")
	if region>8: image.atlas=preload("res://seasons.png")
	if region>12: image.atlas=preload("res://festival.png")
	region=1+(region-1)%4
	var size=image.atlas.get_size()*0.5
	image.region=Rect2(Vector2((region-1)%2,(region-1)/2)*size+Vector2(4,4),size-Vector2(8,8))
	image.filter_clip=true
	return image

static func budget(world:int,mode:int)->int:
	if mode==4: return 3 if world<2 else 2
	return maxi(2,SHOTS[world]+1-mode)

const MISSIONS=["Guard patrol","Sky run","Beacon raid","Demolition","Fortress finale"]
const BONUSES=["Save a shot","Break a beam","Win without a power","Win in 1–2 shots","Use a power"]
static func objective(level:int)->int:
	if level%20==19: return 4
	if level==0: return 0
	return [3,1,2,3,2,1,3,2,1,0][level%10]

const TRAIL_AT=[0,5,15,30,50,75,100]
const TRAIL_NAMES=["Classic","Mint","Sunset","Glacier","Orchid","Solar","Prism"]
const TRAILS=[[],["29ffcd","eefffc"],["ff6051","ffce5b"],["39b8ff","c7faff"],["a97dff","ff81eb"],["ffab19","fff466"],["ff565d","ffbe47","7fff7a","61edff","ba70ff"]]
static func trail_rank(count):
	var rank=0
	for i in TRAIL_AT.size():
		if count>=TRAIL_AT[i]: rank=i
	return rank
