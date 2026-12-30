extends RefCounted
const WORLDS=["Palm Bay","Ember Dunes","Frost Ridge","Jade Falls","Neon Heights"]
const RANKS=["Rookie","Scout","Ranger","Expert","Master"]
const HEROES=["Sheru","Zara","Ayaan"]
const MODES=["Casual","Classic","Expert"]
const SHOTS=[5,4,4,3,3]
const LAND=[
	["a5dc32","578e24","bd5e36","ff5370"],
	["ffdb79","e58933","a73f2a","e32452"],
	["f1ffff","89dcff","416db6","2dc6fc"],
	["7ff175","138e68","20585b","ff7cdc"],
	["43fffa","7159ef","302566","ff56ea"]]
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
	image.atlas=preload("res://worlds.png")
	var size=image.atlas.get_size()*0.5
	image.region=Rect2(Vector2((region-1)%2,(region-1)/2)*size+Vector2(4,4),size-Vector2(8,8))
	image.filter_clip=true
	return image
