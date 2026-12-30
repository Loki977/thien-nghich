extends ShaderMaterial

const Battle=preload("res://hero/quy_battle.gd")
const LIMIT=12
var marks=PackedVector4Array()
var ends=PackedVector2Array()
var count=0
var tracks=PackedVector4Array()
var ages=PackedFloat32Array()
var wave_radii=PackedFloat32Array()

func _init():
	shader=preload("res://shock/boss_marks.gdshader")
	render_priority=-10
	tracks.resize(LIMIT)
	ages.resize(LIMIT)
	wave_radii.resize(LIMIT)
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
	var thunder=e.thunder if e and e.hp>0 and e.has("thunder") else null
	var gaps=PackedVector2Array()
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
	elif thunder and e.wind>0. and thunder.skill==thunder.STORM:
		for i in range(thunder.wave,5):
			var delay=i*thunder.BEAT
			add(e.sites[i],e.radius,(thunder.windup+thunder.time)/(thunder.windup+delay))
	elif e and e.hp>0. and e.wind>0. and e.has("sites"):
		for site in e.sites:
			var progress=1.-e.wind/e.charge
			if site is Array:add(site[0],e.radius,progress,site[1])
			else:add(site,e.radius,progress)
		if thunder and thunder.charging() and thunder.broken>=2:
			for drum in thunder.drums:
				if drum.hp==0:gaps.append(drum.dir)
			set_shader_parameter("gap_cos",thunder.GAP_COS)
	elif thunder and thunder.skill==thunder.CLAW and thunder.wave in [1,2]:
		var i=thunder.wave
		var u=inverse_lerp(thunder.CUTS[i-1],thunder.CUTS[i],thunder.time)
		for lane in (e.sites if i==2 else [e.sites[1]]):add(lane[0],e.radius,u,lane[1])
	set_shader_parameter("gap_count",gaps.size())
	if gaps:
		gaps.resize(5)
		set_shader_parameter("gaps",gaps)
	var n=0
	if thunder:
		wave_radii.fill(0.)
		if thunder.trail:
			var trail=thunder.trail
			tracks[n]=Vector4(trail.from.x,trail.from.y,trail.to.x,trail.to.y)
			ages[n]=trail.age/3.
			wave_radii[n]=-trail.radius
			n+=1
		for fx in thunder.events:
			if fx.kind=="scorch":
				for lane in fx.detail:
					tracks[n]=Vector4(lane[0].x,lane[0].y,lane[1].x,lane[1].y)
					ages[n]=fx.age/fx.duration
					n+=1
			elif fx.kind=="nova":
				tracks[n]=Vector4(fx.at.x,fx.at.y,fx.at.x,fx.at.y)
				ages[n]=fx.age/fx.duration
				wave_radii[n]=fx.detail
				n+=1
		if n:
			set_shader_parameter("tracks",tracks)
			set_shader_parameter("ages",ages)
			set_shader_parameter("wave_radii",wave_radii)
	elif e and e.hp>0 and e.has("crystal"):
		var b=e.crystal
		wave_radii.fill(0.)
		# Reserve impact slots for all stars before the debris from that wave.
		for fx in b.events:
			if n>=LIMIT:break
			if fx.kind!="star":continue
			tracks[n]=Vector4(fx.at.x,fx.at.y,fx.at.x,fx.at.y)
			ages[n]=fx.age/fx.duration
			wave_radii[n]=fx.detail
			n+=1
		for fx in b.events:
			if n>=LIMIT:break
			if fx.kind=="furrow":
				var u=1.
				if fx.detail.grow:u=minf(1.,(floorf(fx.age/b.ROW_DELAY)+1.)/b.ROW_STEPS)
				for lane in fx.detail.lanes:
					if n>=LIMIT:break
					var end=lane[0].lerp(lane[1],u)
					tracks[n]=Vector4(lane[0].x,lane[0].y,end.x,end.y)
					ages[n]=fx.age/fx.duration
					n+=1
			elif fx.kind in ["wreck","eruption"]:
				tracks[n]=Vector4(fx.at.x,fx.at.y,fx.at.x,fx.at.y)
				ages[n]=fx.age/fx.duration
				n+=1
		if n:
			set_shader_parameter("tracks",tracks)
			set_shader_parameter("ages",ages)
			set_shader_parameter("wave_radii",wave_radii)
	set_shader_parameter("crystal_tracks",e!=null and e.has("crystal"))
	set_shader_parameter("thunder_tracks",thunder!=null)
	set_shader_parameter("track_count",n)
	set_shader_parameter("burn_count",0)
	if (count==0 and n==0) or g.sunder.busy() or g.warp_t>0.:
		if soil.next_pass==self:soil.next_pass=null
		return
	var region=g.scene.region
	set_shader_parameter("map_scale",Vector2(1.,region.D)*region.L.S)
	set_shader_parameter("plane",Battle.PLANE)
	set_shader_parameter("contracting",battle!=null or thunder!=null or (e!=null and e.has("kiep") and e.kiep.raining()))
	set_shader_parameter("cone",battle!=null and battle.skill==Battle.ROAR)
	set_shader_parameter("crystal_rows",e!=null and e.has("crystal") and e.crystal.skill==e.crystal.SPIKES)
	set_shader_parameter("rifts",e!=null and e.get("fox_art",false) and e.spell==2 and e.wind>0.)
	set_shader_parameter("marks",marks)
	set_shader_parameter("ends",ends)
	set_shader_parameter("count",count)
	if not soil.next_pass:soil.next_pass=self
