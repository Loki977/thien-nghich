extends RefCounted

# Each entry is an atlas row, map x, map y and, optionally, a roost.
# Perches are anchored to the terrain. Only the birds take off.
const BRANCH=0
const NEST=1
const ROCK=2
const AIR=3
# Sparse sites away from the main paths. The first field bird remains huntable.
const HOMES={
	0:[[5,216,248],[12,561,260,ROCK],[10,781,232,AIR],[10,790,235,AIR]],
	1:[[23,79,191],[4,203,206],[1,443,183,AIR],[17,493,277]],
	2:[[23,110,310],[5,252,126],[16,373,277,AIR]],
	5:[[6,239,285],[20,343,182,AIR]]
}
const DENSITY=.235
const SIZE=[.32,.31,.43,.4,.4,.38,.44,.32,.27,.28,.27,.31,.38,.34,.31,.36,.26,.31,.32,.3,.26,.38,.29,.28,.22]
var textures={}
var group
var timer=0.

func sprite(file,scale_px,baseline):
	if not textures.has(file):
		var image=Image.load_from_file("res://tools/CanhSac/Pixel/"+file+".png")
		textures[file]=ImageTexture.create_from_image(image)
	var s=Sprite3D.new()
	s.texture=textures[file]
	s.pixel_size=scale_px
	s.offset.y=baseline
	s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	s.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.add_child(s)
	return s

func populate(w):
	if is_instance_valid(group):group.queue_free()
	w.fauna.clear()
	group=Node3D.new()
	group.name="LinhDieu"
	w.region.add_child(group)
	timer=0.
	for spec in HOMES.get(w.z.id,[]):
		var row=spec[0]
		var role=spec[3] if spec.size()>3 else -1
		var p=w.z.xy(spec[1],spec[2])
		if role==-1 and not w.z.valid(p):p=Vector2(w.z.nearest(p))*w.z.STEP
		var base=w.region.world_point(p,.7)
		var perch=null
		var lift=0.
		if role in [BRANCH,NEST,ROCK]:
			perch=sprite("Roost"+str(role),.24,21.)
			if role==ROCK:base.y=-5.8
			lift=(24. if role==ROCK else 48.)*.24
		if perch:perch.position=base
		var shadow=null
		if role==-1:
			shadow=sprite("Shade",SIZE[row]*DENSITY,0.)
			shadow.position=base
			shadow.billboard=BaseMaterial3D.BILLBOARD_DISABLED
			shadow.rotation.x=-PI/2
			shadow.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
		var s=sprite("Birds",SIZE[row]*DENSITY,21.)
		s.hframes=24
		s.vframes=25
		s.visible=false
		var index=w.fauna.size()
		w.fauna.append({"p":p,"home":p,"id":row,"role":role,"base":base,"lift":lift,
			"node":s,"shadow":shadow,"phase":index*2.39 if row!=10 else index*.42,"due":0.,"flight":-1.,"away":Vector2.ZERO,
			"bird":true,"dir":Vector2.RIGHT if index%2==0 else Vector2.LEFT})
	tick(w,0.)

func tick(w,dt):
	timer+=dt
	var cam=w.camera
	var right=Vector2(cam.basis.x.x,cam.basis.x.z)
	var view=Rect2(-180,-110,1800,1100)
	for a in w.fauna:
		var s=a.node
		if a.due>w.t:
			s.visible=false
			if a.shadow:a.shadow.visible=false
			continue
		var phase=a.phase
		var lift=a.lift
		var base=a.base
		var flying=a.role==AIR
		if flying:
			var angle=timer*(.54+.07*sin(phase))+phase
			var span=15. if a.id==10 else 29.
			a.p=a.home+Vector2(sin(angle)*span,cos(angle)*span*.35)*w.z.s
			a.dir=Vector2(cos(angle),-sin(angle)*.6)
			lift=21.+6.*sin(angle*2.)+sin(timer*7.+phase)*.85
			base=w.region.world_point(a.p)
		else:
			var dist=a.home.distance_to(w.g.p)
			if a.flight<0. and dist<64.:
				a.away=w.g.p.direction_to(a.home)
				if a.away.is_zero_approx():a.away=Vector2.RIGHT
				a.flight=0.
			if a.flight>=0.:
				a.flight+=dt
				var u=clampf(a.flight/4.,0.,1.)
				var arc=sin(PI*u)
				var drift=a.away.orthogonal()*sin(timer*2.+phase)*.38*arc*arc
				if u>=.48 and u<.55 and dist<80.:
					a.flight=1.92
					arc=.998
				a.dir=a.away if u<.5 else -a.away
				var offset=(a.away*arc+drift)*117.
				a.p=a.home+offset
				base+=Vector3(offset.x,0.,offset.y/.58)/3.6
				lift+=arc*33.+absf(sin(timer*6.+phase))*arc
				flying=true
				if u>=1.:
					a.flight=-1.
					a.p=a.home
					flying=false
		var at=base+cam.basis.z*.6
		if a.role in [BRANCH,NEST,ROCK]:
			at+=cam.basis.y*a.lift+Vector3.UP*(lift-a.lift)
			if a.role==NEST:at+=cam.basis.x*2.1
		else:at+=Vector3.UP*lift
		var visible=not cam.is_position_behind(at/8.) and view.has_point(cam.unproject_position(at/8.))
		if s.visible!=visible:s.visible=visible
		if a.shadow:a.shadow.visible=visible and not flying
		if not visible:continue
		s.position=at
		s.flip_h=a.dir.dot(right)<0.
		var frame=posmod(floori(timer*((18. if a.id in [1,2,6] else 24.) if flying else 4.3)+phase),12)
		var next=a.id*24+(12 if flying else 0)+frame
		if s.frame!=next:s.frame=next
		if a.p.distance_to(w.g.p)<230. and w.t>w.next_call:
			w.g.music.play("birdsong",-22.,.91+.15*sin(phase))
			w.next_call=w.t+7.5+.9*cos(phase)
