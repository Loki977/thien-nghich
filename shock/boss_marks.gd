extends ShaderMaterial

const Battle=preload("res://hero/quy_battle.gd")
const LIMIT=12
var marks=PackedVector4Array()
var ends=PackedVector2Array()
var count=0

func _init():
	shader=preload("res://shock/boss_marks.gdshader")
	render_priority=-10
	marks.resize(LIMIT)
	ends.resize(LIMIT)

func add(a,radius,progress,b=null):
	marks[count]=Vector4(a.x,a.y,radius,clampf(progress,0.,1.))
	ends[count]=b if b!=null else a
	count+=1

func sync(g,soil):
	count=0
	var battle=g.guardian
	var e=g.lair
	if battle and battle.boss:
		for spike in battle.spikes:
			var wind=battle.WINDUP[Battle.SPIKE if not battle.second else Battle.STOMP]
			if spike.age<0. and spike.age>=-wind:add(spike.p,spike.radius,1.+spike.age/wind)
		match battle.skill:
			Battle.ROAR:
				if battle.elapsed<0.:
					add(battle.origin,Battle.CONE_RANGE,1.+battle.elapsed/battle.WINDUP[Battle.ROAR])
					set_shader_parameter("direction",battle.direction)
					set_shader_parameter("half_angle",Battle.CONE_ANGLE)
			Battle.FIRE:
				for i in battle.cuts.size():
					var u=battle.elapsed/Battle.CUT_TIME-i
					if (i==0 or u>=-1.) and u<1.:
						add(battle.tip(i,u),Battle.BEAM_RADIUS,1.+u,battle.cuts[i][1])
		if battle.skill==Battle.STOMP and battle.elapsed<0.:
			add(battle.origin,Battle.STOMP_RADIUS,1.+battle.elapsed/battle.WINDUP[Battle.STOMP])
	elif e and e.hp>0. and e.has("kiep"):
		e.kiep.telegraph(self,e)
	elif e and e.hp>0. and e.wind>0. and e.has("sites"):
		for site in e.sites:
			var progress=1.-e.wind/e.charge
			if site is Array:add(site[0],e.radius,progress,site[1])
			else:add(site,e.radius,progress)
	if count==0 or g.sunder.busy() or g.warp_t>0.:
		if soil.next_pass==self:soil.next_pass=null
		return
	var region=g.scene.region
	set_shader_parameter("map_scale",Vector2(1.,region.D)*region.L.S)
	set_shader_parameter("plane",Battle.PLANE)
	set_shader_parameter("contracting",battle!=null or (e!=null and e.has("kiep") and e.kiep.raining()))
	set_shader_parameter("cone",battle!=null and battle.skill==Battle.ROAR)
	set_shader_parameter("rifts",e!=null and e.get("fox_art",false) and e.spell==2 and e.wind>0.)
	set_shader_parameter("marks",marks)
	set_shader_parameter("ends",ends)
	set_shader_parameter("count",count)
	if not soil.next_pass:soil.next_pass=self
