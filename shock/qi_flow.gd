extends RefCounted

# Gameplay owns hit times and reach. These profiles only animate the ink and light.
const Strips=preload("res://shock/school_fx.gd")
const Ink=preload("res://shock/spirit_ink.gd")
const Store=preload("res://codex_rules.gd")
# Core, bright, body, shadow, counterpoint.
const COLORS={
	"fire":[Color("fff7da"),Color("ffc247"),Color("f2541b"),Color("6e1020"),Color("5fd8ff")],
	"ice":[Color("ffffff"),Color("bdf4ff"),Color("3ba7f0"),Color("1b2a6b"),Color("c9a7ff")],
	"thunder":[Color("ffffff"),Color("e6d6ff"),Color("8e5cff"),Color("241257"),Color("ffe45c")],
	"leaf":[Color("fbffe0"),Color("b9f56a"),Color("2fbf71"),Color("0e4d45"),Color("ff9ec4")],
	"gold":[Color("ffffff"),Color("fff0b0"),Color("d9a83a"),Color("5a3a12"),Color("7fe8e0")],
	"earth":[Color("fff1d0"),Color("e0b070"),Color("a8652e"),Color("3e2416"),Color("9bd66b")],
	"jade":[Color("f1fffe"),Color("91f4e9"),Color("21b8ac"),Color("103e54"),Color("ffcd70")],
	"azure":[Color("f4fcff"),Color("94dcff"),Color("398cea"),Color("122f65"),Color("ffcb58")],
	"blood":[Color("fff2e6"),Color("ff929b"),Color("d73355"),Color("32133f"),Color("bc8bff")],
}

class Style:
	var band:String
	var motion:String
	var particles:int
	var speed:float
	var size:float
	var brightness:float
	var duration:float
	func _init(ramp:String,shape:String,n:int,rate:float,scale:float,light:float,seconds:float):
		band=ramp
		motion=shape
		particles=n
		speed=rate
		size=scale
		brightness=light
		duration=seconds

# Ramp, motion, particle count, flow speed, size, brightness, decorative seconds.
static var styles={
	"kiem.main":Style.new("jade","cut",15,1.34,1.05,1.0,.95),
	"kiem.ult":Style.new("gold","rain",24,1.06,1.5,1.08,1.17),
	"kiem.passive":Style.new("jade","cut",9,1.42,.65,.95,.52),
	"thuong.main":Style.new("azure","jet",18,1.45,1.15,1.0,.93),
	"thuong.ult":Style.new("azure","jet",24,1.64,1.6,1.08,1.2),
	"thuong.passive":Style.new("azure","orbit",7,.82,.55,.88,.66),
	"cung.main":Style.new("ice","ice",16,1.28,1.03,1.02,.95),
	"cung.rain":Style.new("gold","rain",19,1.32,1.15,1.0,1.1),
	"cung.ult":Style.new("fire","flame",20,1.23,1.22,1.1,1.04),
	"cung.passive":Style.new("azure","eye",7,.98,.51,.97,.4),
	"song_chuy.main":Style.new("blood","cut",13,1.85,.97,1.04,.84),
	"song_chuy.ult":Style.new("blood","cut",19,1.58,1.39,1.15,1.07),
	"song_chuy.passive":Style.new("blood","drop",6,.81,.5,1.0,.5),
	"chuy.main":Style.new("earth","stone",15,1.11,1.22,1.05,1.11),
	"chuy.ult":Style.new("earth","stone",23,1.24,1.66,1.16,1.18),
	"chuy.passive":Style.new("earth","stone",7,.72,.67,.86,.68),
	"dao_khien.main":Style.new("gold","ward",14,.92,1.0,1.04,1.0),
	"dao_khien.ult":Style.new("gold","cut",20,1.32,1.27,1.08,1.02),
	"dao_khien.passive":Style.new("gold","ward",8,.86,.73,.86,.78),
	"phat_tran.main":Style.new("ice","silk",16,1.03,1.13,.94,1.13),
	"phat_tran.ult":Style.new("jade","leaf",20,1.23,1.36,.98,1.17),
	"phat_tran.passive":Style.new("leaf","flower",11,.82,.86,1.02,.83),
	"phi_kiem.main":Style.new("jade","jet",15,1.24,.95,1.04,1.02),
	"phi_kiem.ult":Style.new("jade","seal",24,1.13,1.36,1.04,1.16),
	"phi_kiem.passive":Style.new("jade","orbit",8,1.28,.58,.96,.54),
	"quat.main":Style.new("fire","flame",19,1.36,1.15,1.05,1.03),
	"quat.ult":Style.new("fire","feather",27,1.21,1.59,1.18,1.16),
	"quat.passive":Style.new("fire","flame",8,1.43,.6,.96,.38),
	"bao_an.main":Style.new("leaf","stone",17,.93,1.11,1.0,1.05),
	"bao_an.ult":Style.new("earth","stone",24,.79,1.48,1.07,1.18),
	"bao_an.passive":Style.new("leaf","seal",10,.54,.89,.85,.87),
	"tran_ky.main":Style.new("thunder","seal",16,1.08,1.13,.96,1.05),
	"tran_ky.ult":Style.new("thunder","bolt",21,1.69,1.33,1.1,1.14),
	"tran_ky.passive":Style.new("thunder","seal",8,1.24,.7,.85,.67),
	"chuong.main":Style.new("gold","ward",16,.8,1.09,1.0,1.04),
	"chuong.ult":Style.new("gold","wave",19,1.12,1.34,1.07,1.13),
	"chuong.passive":Style.new("gold","wave",11,1.49,.85,.96,.5),
	"S1":Style.new("azure","jet",10,1.67,.81,.92,.8),
	"S2":Style.new("jade","ward",11,.86,.96,1.0,.95),
	"S3":Style.new("gold","orbit",15,.96,1.02,1.05,1.1),
	"S4":Style.new("earth","stone",13,1.23,1.01,1.0,.9),
	"S5":Style.new("thunder","silk",11,1.11,.89,.97,1.0),
	"S6":Style.new("leaf","flower",17,.84,1.13,1.07,1.15),
	"S7":Style.new("blood","cut",10,1.3,.8,1.02,.88),
	"S8":Style.new("thunder","seal",17,1.12,1.17,1.05,1.0),
	"P1":Style.new("gold","eye",7,1.16,.54,1.0,.2),
	"P2":Style.new("earth","ward",8,.74,.64,.92,.5),
	"P3":Style.new("leaf","drop",8,1.22,.54,.95,.34),
	"P4":Style.new("ice","ice",12,1.56,.83,1.08,.25),
	"P5":Style.new("thunder","bolt",11,1.72,.72,1.11,.28),
	"P6":Style.new("fire","flame",7,.98,.61,.99,.68),
	"P7":Style.new("thunder","orbit",9,1.31,.67,.96,.4),
	"P8":Style.new("jade","cut",9,1.55,.79,.9,.28),
	"P9":Style.new("blood","eye",8,1.24,.59,1.04,.55),
	"P10":Style.new("gold","wave",20,1.13,1.31,1.18,1.22),
}

static func defaults(id:String)->Dictionary:
	var s:Style=styles[id]
	return {"fx_particles":s.particles,"fx_speed":s.speed,"fx_size":s.size,
		"fx_light":s.brightness,"fx_time":s.duration,"tint":COLORS[s.band][2].to_html(false)}

static func style(id:String)->Style:
	var s:Style=styles[id]
	var patch:Dictionary=Store.get_row("skill/matrix/"+id+"/1")
	if patch.is_empty():return s
	return Style.new(s.band,s.motion,int(patch.get("fx_particles",s.particles)),
		patch.get("fx_speed",s.speed),patch.get("fx_size",s.size),
		patch.get("fx_light",s.brightness),patch.get("fx_time",s.duration))

static func palette(id:String,dragon:bool=false)->Array:
	var ramp:Array=COLORS["fire" if id=="S8" and dragon else styles[id].band]
	var patch:Dictionary=Store.get_row("skill/matrix/"+id+"/1")
	if not patch.has("tint"):return ramp
	var tint:=Color.from_string(str(patch.tint),ramp[2])
	return [ramp[0],tint.lerp(ramp[1],.52),tint,tint.lerp(ramp[3],.73),ramp[4]]

static func tier(realm:int)->int:
	if realm>=12:return 3
	if realm>=9:return 2
	return 1 if realm>=7 else 0

static func count(s:Style,rank:int,quality:int)->int:
	return maxi(3,roundi(s.particles*(.77+.14*rank)*[.48,.76,1.][clampi(quality,0,2)]))

static func envelope(u:float)->Vector3:
	# The hot point disappears first. The shredded fringe persists after the body.
	return Vector3(1.-smoothstep(.08,.54,u),1.-smoothstep(.23,.76,u),1.-smoothstep(.47,1.,u))

static func span(s:Style,rank:int)->float:
	return s.duration*[1.,1.55,2.29,3.27][rank]

var rank:=0
var detail:=2
var dragon:=false
var positions:=PackedVector2Array()
var colors:=PackedColorArray()
var uvs:=PackedVector2Array()
var triangles:=PackedInt32Array()
var light:Node2D

static func light_layer()->Node2D:
	var layer:=Node2D.new()
	layer.show_behind_parent=true
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://shock/qi_light.gdshader")
	var noise:=FastNoiseLite.new()
	noise.frequency=.063
	noise.fractal_octaves=3
	mat.set_shader_parameter("grain",ImageTexture.create_from_image(noise.get_seamless_image(128,128)))
	layer.material=mat
	return layer

func begin(h:Variant,preview:bool=false)->void:
	rank=tier(h.g.cultivation.realm)
	detail=h.g.settings.detail
	dragon=h.g.pet.dragon
	light=null if preview else h.qi_light
	if light:
		light.material.set_shader_parameter("phase",fposmod(h.g.clock,3600.))
		var hero:Vector2=h.g.scene.pin(h.g.p)-h.g.cam+Vector2.UP*39.*h.g.scene.region.pixel_scale(h.g.p)
		light.material.set_shader_parameter("hero",hero)
		positions.clear()
		colors.clear()
		uvs.clear()
		triangles.clear()

func flush()->void:
	if light and not positions.is_empty():
		RenderingServer.canvas_item_add_triangle_array(light.get_canvas_item(),triangles,positions,colors,uvs)

# Additive quads are submitted together, behind the existing ink and all HUD labels.
func glimmer(p:Vector2,extent:Vector2,angle:float,c:Color,a:float,kind:int=0)->void:
	if not light or a<.01 or extent.x<=0. or extent.y<=0.:return
	var i:=positions.size()
	var x:=Vector2.from_angle(angle)
	var y:=x.rotated(PI*.5)*extent.y
	x*=extent.x
	positions.append(p-x-y)
	positions.append(p+x-y)
	positions.append(p+x+y)
	positions.append(p-x+y)
	var u:=2.*kind
	uvs.append(Vector2(u,0.))
	uvs.append(Vector2(u+1.,0.))
	uvs.append(Vector2(u+1.,1.))
	uvs.append(Vector2(u,1.))
	for j in 4:colors.append(Color(c,a))
	triangles.append_array([i,i+1,i+2,i,i+2,i+3])

# Stable samples keep the same paths at 30 and 120 fps, without consuming combat RNG.
static func jitter(i:int)->float:
	return fposmod(sin(78.233*i+17.4)*43758.5453,1.)

const FLECK={
	"rain":"shard","ice":"crystal","stone":"shard","ward":"arc","leaf":"bamboo",
	"flower":"petal","feather":"plume","flame":"blaze","bolt":"arc","silk":"cord",
	"orbit":"leaf","seal":"arc","wave":"shard","drop":"leaf","eye":"arc","cut":"arc","jet":"scale"
}

func dust(h:CanvasItem,s:Style,p:Vector2,axis:Vector2,z:float,t:float,u:float,ramp:Array,a:float,pull:bool=false,loop:bool=false)->void:
	var n:=count(s,rank,detail)
	var seed:=int(s.size*400.)+int(s.speed*91.)
	for i in n:
		var k:=i+seed
		var v:=jitter(k)
		var drift:=jitter(k+45)
		var life:=.66+.33*jitter(k+17)
		var age:float=fposmod(t*(.7+.55*drift)+v,1.) if loop else (u-(1.-life)*v)/life
		if age<=0. or age>=1.:continue
		var f:=1.-age if pull else age
		var theta:=i*2.4+v*.76+f*(1.1+drift)*(-1. if i%2 else 1.)
		var d:=Vector2.from_angle(theta)
		var distance:float=(1.-pow(1.-f,1.63+1.34*jitter(k+3)))*(.67+.66*drift)
		var off:=d*Vector2(56.,39.)*distance
		var turn:=theta+f*3.1
		if not pull:
			match s.motion:
				"flame","feather","flower","drop","leaf":
					off=Vector2(off.x+sin(t+theta+age*3.)*12.,off.y*.67-55.*age)
					if s.motion=="feather" or s.motion=="leaf":off+=Vector2.DOWN*74.*age*age
				"stone","ice","rain":
					off.y=off.y*.58+63.*(age*age-.77*sin(PI*age))
					if s.motion=="rain":off.y=166.*(age-.56)
				"jet","cut","silk":
					off=axis*(off.x-45.*age)+axis.orthogonal()*off.y
					turn=axis.angle()+.4*sin(theta+t)+PI*.5
				"eye","wave","seal","ward","orbit":
					off=d*Vector2(51.,24.)*(.56+distance*.56)+Vector2.UP*age*18.
					turn=theta+PI*.5
				"bolt":off.y-=32.*age+7.*sin(17.*age+k)
		var at:=p+off*z
		var fade:float=smoothstep(0.,.12,age)*(1.-smoothstep(.48,1.,age))*a
		var hue:Color=ramp[4] if i%4==0 else ramp[2]
		var color:Color=ramp[1].lerp(hue,smoothstep(0.,.42,age)).lerp(ramp[3],smoothstep(.55,1.,age))
		var size:float=(.66+.68*jitter(k+29))*(1.-.44*age)*z
		glimmer(at,Vector2.ONE*8.*size,turn,hue,.58*fade)
		Ink.paint(h,FLECK[s.motion],at,Vector2(7.,14.)*size,turn,fade,color)
		if i%3==0:
			Ink.paint(h,"seed",at,Vector2(14.,19.)*size,turn*.32,fade*.96,ramp[1])
			glimmer(at,Vector2(14.,7.)*size,turn,ramp[1],fade,1)

# The stroke follows the weapon. Inner eddies slide across it while its thin end
# tears away. Use screen space only for ornament, never for the playable edge.
func strand(h:CanvasItem,p:Vector2,axis:Vector2,z:float,s:Style,t:float,ramp:Array,a:float,i:int)->void:
	if a<.015:return
	var side:=1. if i==0 else -1.
	var path:=PackedVector2Array()
	var angle:=axis.angle()
	var length:=17 if detail else 11
	var radial:bool=s.motion in ["ward","seal","wave","orbit","flower","stone","eye"]
	var speed:=t*(1.83 if i==0 else -1.16)+i*2.39
	var body:Color=ramp[2] if not i else ramp[4]
	for j in length:
		var u:=float(j)/(length-1)
		var v:=1.-u
		var pos:Vector2
		if radial:
			var r:=Vector2(48.,23.)
			if s.motion=="ward":r=Vector2(36.,43.)
			if s.motion=="eye":r=Vector2(41.,13.)
			if s.motion in ["stone","seal","wave"]:r=Vector2(63.,19.)
			var arc:=speed+u*(4.8 if i==0 else 3.6)
			if s.motion=="eye":arc=PI*(u+i)+.14*sin(t*2.)
			pos=Vector2.from_angle(arc)*r*(1.-.21*i+.067*sin(t*3.+u*9.))
			pos.y+=3.*sin(t*3.+u*6.)-8.*u if s.motion=="orbit" else 1.7*cos(3.*arc+t)
		else:
			var wav:=sin(5.*u+t*3.+1.54*i)
			pos=Vector2(-67.*v+9.,(10.+10.*wav)*v*side+12.*sin(u*PI)*side)
			match s.motion:
				"cut":pos=Vector2(102.*(u-.56),side*(30.*sin(PI*u)+4.*wav))
				"silk","jet":pos=Vector2(-108.*v,side*19.*sin(u*5.+t*4.+i)*v)
				"ice","rain":pos=Vector2(-85.*v,side*(v*18.+sin(PI*u)*8.))
				"bolt":pos=Vector2(-85.*v,side*(sin(PI*u)*13.+(jitter(j+int(floor(t*9.)))-.5)*28.*v))
				"flame","feather","drop","leaf":
					pos=Vector2(-59.*v,side*(13.*wav+14.*sin(PI*u))*v)
			pos=pos.rotated(angle)
		path.append(p+pos*z)
	var pts:=PackedVector2Array()
	var cols:=PackedColorArray()
	for j in length:
		var x:=float(j)/(length-1)
		var n:Vector2=(path[mini(j+1,length-1)]-path[maxi(j-1,0)]).normalized().orthogonal()
		var q:=path[j]
		var foam:=.64+.25*sin(x*23.-t*6.)+.11*cos(x*35.+t*3.)
		var taper:=smoothstep(0.,.56,x)*(1.-smoothstep(.85,1.,x))
		var w:=n*z*(8.8 if not i else 5.3)*taper*(.67+.65*foam)
		var opacity:=a*taper*foam*smoothstep(0.,.28,foam+taper*.54-(1.-a)*.66)
		pts.append_array([q-w*1.6,q-w*.48,q,q+w*.19,q+w])
		cols.append_array([Color(ramp[3],0.),Color(ramp[3],opacity*.78),Color(body,opacity),Color(ramp[1],opacity*.96),Color(body,0.)])
	RenderingServer.canvas_item_add_triangle_array(h.get_canvas_item(),Strips.strip_indices(length,5),pts,cols)
	var head:=path[length-3]
	var heading:=path[length-5].direction_to(head)
	glimmer(head-heading*12.*z,Vector2(28.,9.)*z,heading.angle(),body,a,2)
	Ink.paint(h,"seed",head,Vector2(16.,10.)*z,heading.angle(),a,ramp[1])

func paint(h:CanvasItem,id:String,p:Vector2,d:Vector2,z:float,seconds:float,u:float,alpha:float=1.,pull:bool=false,loop:bool=false)->void:
	if alpha<.018 or u>=1. or u<0. or z<=0.:return
	var s:=style(id)
	var ramp:=palette(id,dragon)
	var axis:=d.normalized() if not d.is_zero_approx() else Vector2.RIGHT
	var stretch:float=s.duration/styles[id].duration
	var t:=seconds*s.speed/(stretch if loop else 1.)
	if not pull and not loop and stretch!=1.:u=pow(u,clampf(stretch,.3,2.))
	var f:=envelope(u)
	var a:=minf(1.,alpha*s.brightness)
	var scale:=z*s.size
	if pull:
		f=Vector3.ONE*(.29+.71*u)
		scale*=1.-.56*smoothstep(.62,1.,u)
	elif loop:
		f=Vector3(.49+.23*sin(t*5.),.79,1.)
	else:scale*=.7+.44*(1.-pow(1.-u,3.))
	var hue:Color=ramp[2]
	if rank>=1:
		var haze:Color=ramp[3].lerp(hue,.34)
		Ink.paint(h,"cloud",p+axis*(8.-25.*u)*scale,Vector2(139.,65.)*scale,.24*sin(t),.42*f.z*a,haze)
	if rank>=2:glimmer(p,Vector2(90.,52.)*scale,axis.angle(),hue,.31*a*f.y)
	glimmer(p,Vector2.ONE*35.*scale,0.,hue,minf(1.,.66*alpha*s.brightness)*f.y)
	strand(h,p,axis,scale,s,t,ramp,a*f.y,0)
	if detail>0:strand(h,p,axis,scale,s,t,ramp,.88*a*f.z,1)
	dust(h,s,p,axis,scale,t,u,ramp,a*f.z,pull,loop)
	var flare:=a*f.x
	glimmer(p,Vector2(42.,11.)*scale,axis.angle()+.21,ramp[1],flare,1)
	Ink.paint(h,"seed",p,Vector2(25.,37.)*scale,.17*sin(t)+.1,flare,ramp[0])

# Only retain world coordinates and a clock. A fading trail never holds a target,
# replays a hit, or keeps the combat controller busy.
var traces:Array[Dictionary]=[]

func release(g:Variant,e:Dictionary)->void:
	if not styles.has(e.id):return
	var life:=span(style(e.id),tier(g.cultivation.realm))
	if e.age>=life:return
	traces.append({"id":e.id,"origin":e.origin,"age":e.age,"release":e.spec.release,"life":life,"dir":e.dir})

func advance(dt:float)->void:
	for i in range(traces.size()-1,-1,-1):
		var trace:=traces[i]
		trace.age+=dt
		if trace.age>=trace.life:traces.remove_at(i)

func wake(h:Variant)->void:
	var sky:=false
	for trace in traces:
		var s:=style(trace.id)
		var z:float=h.g.scene.region.pixel_scale(trace.origin)
		var p:Vector2=h.g.scene.pin(trace.origin)-h.g.cam
		var ramp:=palette(trace.id,dragon)
		var t:float=trace.age-trace.release
		var u:float=t/maxf(.01,trace.life-trace.release)
		var a:float=(1.-smoothstep(.03,1.,u))*s.brightness
		var dir:Vector2=h.g.scene.screen_vector(trace.dir*Strips.PLANE).normalized()
		var at:=p-Vector2.DOWN*9.*z
		if rank>=2:
			glimmer(at,Vector2(121.,55.)*z*s.size,.08,ramp[2],.37*a)
			glimmer(p+Vector2.UP*41.*z+dir*14.*z,Vector2(19.,52.)*z,.07,ramp[1],.27*a)
		if rank>=1 and detail>0:
			for j in 2:
				var roll:float=t*(.78 if j==0 else -1.31)+PI*j
				var q:=at+Vector2.from_angle(roll)*Vector2(45.,12.)*z
				Ink.paint(h,"cloud",q,Vector2(100.,38.)*z,.14*sin(roll),a*.27,ramp[2 if j else 3])
				var hue:Color=ramp[4 if j else 1]
				Ink.paint(h,"seal"+str(j),q,Vector2(18.,12.)*z,roll*.3,a*.79,hue)
				if rank==3:
					var swirl:=q+Vector2(17.*cos(roll),-20.-12.*sin(roll))*z
					Ink.paint(h,"wind",swirl,Vector2(85.,51.)*z,roll*.43,a*.72,hue)
					glimmer(swirl,Vector2(57.,14.)*z,roll*.43-.7,hue,a*.61,2)
		dust(h,s,at,dir,z*s.size*.94,t*s.speed,u,ramp,a*.54)
		if rank<3 or sky or not trace.id.ends_with(".ult") or detail==0:continue
		sky=true
		var intensity:=smoothstep(0.,.18,t)*a
		# Light stays at the edges of the playable canvas, behind labels and menus.
		for side in [-1.,1.]:
			var lane:=Vector2(720.+side*629.,148.+67.*sin(t+side))
			glimmer(lane,Vector2(425,92),side*.87,ramp[2],intensity*.44,2)
			glimmer(lane+Vector2(0,213),Vector2(387,46),side*1.02,ramp[4],intensity*.28,2)

# Run in the live player's transparent SubViewport, before painting the pixel body.
func behind(h:CanvasItem,g:Variant,casts:Variant)->void:
	var e:Variant=casts.pending
	if e==null and not traces.is_empty():e=traces.back()
	if e==null or not styles.has(e.id):return
	var release_time:float=e.spec.release if e.has("spec") else e.release
	var t:float=e.age
	var rel:=t-release_time
	var strength:float=smoothstep(0.,minf(.13,release_time),t)*(1.-smoothstep(0.,.6,rel))
	if strength<.01:return
	var ramp:=palette(e.id,g.pet.dragon)
	var s:=style(e.id)
	var p:=Vector2(0,-38)
	var r:float=(.71+.29*smoothstep(0.,.21,rel))*s.size
	var a:float=strength*s.brightness
	var stage:=tier(g.cultivation.realm)
	if stage>=2 and g.settings.detail>0:
		var rise:=smoothstep(-.17,.32,rel)
		var shadow:=p+Vector2(-32.-11.*rise,-12.-24.*rise)
		if e.id.ends_with(".ult"):
			var size:=minf(1.,.68*r)
			Ink.paint(h,"immortal",shadow,Vector2(124.,143.)*size,-.07,.74*a,ramp[1])
			Ink.paint(h,"seed",shadow+Vector2(2.,-42.)*size,Vector2(31.,57.)*size,t*.6,a,ramp[4])
		for j in (3 if stage==3 else 1):
			var tail:=shadow+Vector2(-10.*j,14.+14.*j+4.*sin(t*6.+j))
			Ink.paint(h,"wind",tail,Vector2(103.-j*8.,63.),.47+j*.36-rise*.53,.76*a,ramp[4 if j==1 else 1])
	for i in 3:
		var angle:=i*TAU/3.+t*s.speed*2.
		var q:=p+Vector2.from_angle(angle)*Vector2(28.,23.)*r
		Ink.paint(h,"arc",q,Vector2(79.,44.)*r,angle+.76,a*.91,ramp[4 if i==1 else 1])
		Ink.paint(h,"seed",q,Vector2(48.,32.)*r,angle,a*.69,ramp[2])
	if stage>=1 and e.id.ends_with(".ult"):
		Ink.paint(h,"seal2",p,Vector2.ONE*94.*r,-t*.54,a*.42,ramp[4])
