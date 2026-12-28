extends Node2D

const Pixel=preload("res://tools/CanhSac/Pixel/actor.gd")
const Fauna=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
const WIND=.20
const CONTACT=.36
const RETURN=.56
const STEPS=40
var ribbon=Node2D.new()
var strip=PackedInt32Array()
var uv=PackedVector2Array()
var vertices=PackedVector2Array()
var edge=Color.WHITE
var phase=0.
var flare=0.
var head=Vector2.ZERO
var lead=Vector2.ZERO
var tail=Vector2.ZERO
var glow
var sweep_kind=&""
var orbit_center=Vector2.ZERO
var orbit_radius=Vector2.ZERO
var orbit_angle=0.

func _ready():
	hide()
	add_child(ribbon)
	ribbon.material=ShaderMaterial.new()
	ribbon.material.shader=preload("res://shock/crescent.gdshader")
	ribbon.draw.connect(draw_strip)
	for j in STEPS+1:
		uv.append(Vector2(float(j)/STEPS,0.))
		uv.append(Vector2(float(j)/STEPS,1.))
		if j==0:continue
		var k=j*2
		strip.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))
	vertices.resize(uv.size())

func begin(g,skill,aim):
	var m=g.hero
	m.equip(g.gear.kit)
	m.begin([&"spin",&"cut",&"rise"][g.combo],minf(.31,g.cooldown[0]),aim)
	var weapon="fist" if m.weapon<0 else ("spear" if m.weapon==7 else "sword")
	var style=clampi(int(m.wardrobe.get("blade",0)),0,4) if m.weapon>=0 else 0
	var tint=Pixel.EDGES[style-1] if style else ("ff973c" if weapon=="spear" else "36dfdf")
	skill.melee=true
	m.basic={"weapon":weapon,"clip":"cut_none" if weapon=="fist" else "cut_"+weapon,
		"style":style,"color":Color(skill.get("tint",tint)),"combo":g.combo,"skill":skill,
		"size":skill.radius*(1.2 if g.combo==0 else 1.),
		"amount":g.power()*skill.damage*(skill.combo if g.combo==0 else 1.),
		"contact":CONTACT,"carry":0.,"resolved":false,"wind":false,"sounds":[],"impacts":[],
		"frame":0,"dir":Pixel.heading(g.scene.screen_vector(aim))}
	if m.song_hanh:
		m.basic.bank=Pixel.Song.get_set(m.female)
		m.basic.progress=0.
	m.turn(g.scene.screen_vector(aim),0.)
	if m.duration<.16:wind(g,m.basic)

func wind(g,b):
	if b.wind:return
	b.wind=true
	var cue="thrust" if b.weapon=="spear" and b.combo==1 else b.weapon
	var rate=clampf(.24/g.hero.duration,1.,1.45)
	g.music.weapon_fx.play(g.music,cue,-9.,b.combo==0,rate)

func advance(g):
	var m=g.hero
	var b=m.basic
	var u=1.-m.swing
	if b.has("bank"):b.progress=u
	if not b.wind and u*m.duration>=WIND*m.duration-.035:wind(g,b)
	if u<WIND:b.frame=floori(4.*u/WIND)
	elif u<CONTACT:b.frame=4+floori(2.*(u-WIND)/(CONTACT-WIND))
	elif u<RETURN:b.frame=6+int(u>.48)
	else:b.frame=mini(11,8+floori(4.*(u-RETURN)/(1.-RETURN)))
	if b.resolved or u+.00001<CONTACT:return
	b.frame=6
	b.resolved=true
	var animal=g.scene.hunt(m.aim,b.size,b.combo==0)
	if animal!=null:contact(g,animal,26.,"flesh")
	g.strike(g.p,b.size,b.amount,m.aim,-1.1 if b.combo==0 else -.26,-1,null,null,b.skill)

func hit_foe(g,e,armored):
	var rock=e.species in [14,g.Zones.MOUNTAIN,g.Zones.TWIN]
	var surface="metal" if armored else ("stone" if rock else "flesh")
	var radius=e.get("body_radius",0.)
	var height=clampf(radius*.76,44.,104.)
	if Fauna.STYLE.has(e.species):
		height=Fauna.STYLE[e.species][7]*.9*e.a.scale.y
	# On large bosses, strike the near side of the body instead of its centre.
	var near_side=e.p.move_toward(g.p,minf(radius*.74,e.p.distance_to(g.p)*.52))
	e.a.white_flash=.075
	contact(g,near_side,height,surface)

func contact(g,at,height,surface):
	var b=g.hero.basic
	var heavy=b.combo==0
	if b.sounds.is_empty():
		g.hitstop=maxf(g.hitstop,.072 if heavy else .056)
		g.shake=maxf(g.shake,4.25 if heavy else 3.15)
		if b.style in [1,2,3]:g.music.weapon_fx.play(g.music,["ice","fire","bolt"][b.style-1],-16.,heavy)
	# One voice per surface, even if the sweep catches an entire pack.
	if surface not in b.sounds:
		var cue="sword_hit" if b.weapon=="sword" and surface=="flesh" else surface
		g.music.weapon_fx.play(g.music,cue,-10.-5.*b.sounds.size(),heavy)
		b.sounds.append(surface)
	var tangent=tip(b,6)-tip(b,5)
	g.effect("weapon_hit",at,.22 if heavy else .18,b.color,tangent.normalized(),height,surface)
	var f=g.fx.back()
	f.heavy=heavy
	f.sparks=int(b.skill.get("sparks",10))
	b.impacts.append(f)

static func tip(b,frame):
	if b.has("bank"):return Pixel.Song.point(b.bank.basic_row(b,frame),8)
	var pose=Pixel.cut_pose(b,b.dir,frame)
	var row=Pixel.combat_row(b.clip,pose.x,pose.y)
	return Vector2(row[8],row[9])*Pixel.SCALE*Pixel.figure_scale

# Span from the collar of the spearhead or the sword guard to the tip.
func blade_span(b,scale_px):
	var grip
	if b.has("bank"):
		grip=Pixel.Song.point(b.bank.basic_row(b,b.frame),6)*scale_px
	else:
		var pose=Pixel.cut_pose(b,b.dir,b.frame)
		var row=Pixel.combat_row(b.clip,pose.x,pose.y)
		grip=Vector2(row[6],row[7])*scale_px*Pixel.SCALE*Pixel.figure_scale
	return [grip.lerp(head,129./168. if b.weapon=="spear" else 5.3/43.),head]

func refresh(g):
	var m=g.hero
	var b=m.basic
	var u=1.-m.swing
	visible=b!=null and u>=WIND and u<RETURN and not m.mounted
	if not visible:return
	var r=g.scene.region
	var card=r.player[0]
	var feet=card.global_position
	var px=r.player[1].scale.x*card.pixel_size
	# Project the same billboard scale, lift and baked tip as the character.
	position=r.cam.unproject_position(feet)
	var scale_px=position.distance_to(r.cam.unproject_position(feet+r.cam.global_basis.x*px/8.))
	var size=scale_px*(1. if b.has("bank") else Pixel.figure_scale)
	b.dir=Pixel.heading(m.direction)
	head=tip(b,b.frame)*scale_px
	# Keep the mark in world space after contact. Pick the part of the visible
	# body nearest the tip before recoil separates the two on the next frame.
	for f in b.impacts:
		var k=r.pixel_scale(f.p)
		var delta=(position+head+g.cam-r.project_at(f.p))/k+Vector2(0,f.r)
		var bounds=Vector2(.74,.65)*f.r
		f.offset=(delta/bounds).limit_length()*bounds
		f.sweep=delta-f.offset
	b.impacts.clear()
	tail=tip(b,3)*scale_px
	var mid=tip(b,4 if b.frame<6 else 5)*scale_px
	if b.combo==0 and b.frame==6 and b.weapon!="fist":
		for i in [4,5]:
			var point=tip(b,i)*scale_px
			if head.distance_squared_to(point)>head.distance_squared_to(tail):tail=point
		tail=head+(tail-head).normalized()*maxf(137.*size,head.distance_to(tail)*1.14)
	if b.has("bank") and b.combo!=0:
		# Sample the actual blade trajectory through the bank, independently
		# of presentation FPS and the coarse twelve-step damage timeline.
		var start=maxf(.12,u-.21)
		tail=Pixel.Song.point(b.bank.basic_at(b,start),8)*scale_px
		mid=Pixel.Song.point(b.bank.basic_at(b,lerpf(start,u,.54)),8)*scale_px
	elif b.frame>6:
		tail=tail.lerp(tip(b,5)*scale_px,.65)
		mid=tip(b,6)*scale_px
	var span=head-tail
	var thrust=b.weapon=="spear" and b.combo==1
	var blade=blade_span(b,scale_px) if b.weapon!="fist" else []
	if thrust:
		# Keep the wake along the moving shaft in a foreshortened view.
		var shaft=head-blade[0]
		tail=head-shaft*3.25
		mid=tail.lerp(head,.5)+shaft.orthogonal()*.09
		span=head-tail
	elif span.length_squared()<1. and not blade.is_empty():
		tail=blade[0]
		span=head-tail
	if span.length_squared()<1.:
		hide()
		return
	var normal=span.normalized().orthogonal()
	var center=(tail+head)*.5
	var bend=normal.dot(mid-center)
	var side=signf(bend) if absf(bend)>2.*size else (1. if b.combo==2 else -1.)
	var weight=1.34 if b.combo==0 else 1.
	var curvature=.09 if thrust else .32
	lead=center+normal*side*clampf(absf(bend)*1.8,span.length()*curvature,span.length()*.79)*weight
	flare=minf(size*weight*{"sword":17.,"spear":21.,"fist":6.}[b.weapon],span.length()*.27)
	build_strip(blade)
	edge=b.color
	glow=g.scene.glow
	phase=(u-WIND)/(RETURN-WIND)
	sweep_kind=&"" if blade.is_empty() else (&"spin" if b.combo==0 else (&"thrust" if thrust else (&"cleave" if b.combo==2 else &"cut")))
	if sweep_kind==&"spin":
		orbit_center=Vector2(0.,-46.)*size
		orbit_radius=Vector2(1.,.43)*size*(128. if b.weapon=="spear" else 94.)
		orbit_angle=((head-orbit_center)/orbit_radius).angle()
	ribbon.material.set_shader_parameter("phase",phase)
	ribbon.material.set_shader_parameter("thrust",thrust)
	ribbon.material.set_shader_parameter("armed",b.weapon!="fist")
	ribbon.queue_redraw()
	queue_redraw()

func build_strip(blade):
	# Keep the curved wake. Orient both rails consistently so they cannot
	# swap sides where the wake joins the moving cutting edge.
	var flip=not blade.is_empty() and (head-lead).orthogonal().dot(blade[1]-blade[0])<0.
	for j in STEPS+1:
		var u=float(j)/STEPS
		var center=tail.lerp(lead,u).lerp(lead.lerp(head,u),u)
		var offset=(lead-tail).lerp(head-lead,u).normalized().orthogonal()*flare*(-1.6 if flip else 1.6)
		if blade.is_empty():
			vertices[2*j]=center-offset
			vertices[2*j+1]=center+offset
		else:
			var attach=smoothstep(.56,1.,u)
			vertices[2*j]=center+(-offset).lerp(blade[0]-head,attach)
			vertices[2*j+1]=center+offset.lerp(blade[1]-head,attach)

func draw_strip():
	RenderingServer.canvas_item_add_triangle_array(ribbon.get_canvas_item(),strip,vertices,PackedColorArray([edge]),uv)

static func shard(w,at,axis,length,radius,color):
	if axis.length_squared()*absf(length*radius)<0.001: return
	var n=axis.orthogonal()*radius
	var points=PackedVector2Array([at-axis*length,at+n,at+axis*length*.42,at-n*.76])
	if Geometry2D.triangulate_polygon(points).is_empty(): return
	w.draw_colored_polygon(points,color)

# Tapered wakes made from paired rails. No collision feedback lives here.
func secondary_trail():
	var fade=sin(PI*phase)
	var thrust=sweep_kind==&"thrust"
	var spin=sweep_kind==&"spin"
	for layer in (3 if spin or thrust else 2):
		var rails=PackedVector2Array()
		var colors=PackedColorArray()
		var sign_y=1. if layer%2 else -1.
		var tint=edge.lightened(.53) if layer==1 else edge.lerp(Color(edge.b,edge.r,edge.g),.18)
		for j in STEPS+1:
			var t=float(j)/STEPS
			var arch=sin(PI*t)
			var center=tail.lerp(lead,t).lerp(lead.lerp(head,t),t)
			var normal=(lead-tail).lerp(head-lead,t).normalized().orthogonal()
			if spin:
				var a=orbit_angle+(1.-t)*(3.7+phase*1.4)+layer*.73
				var radial=Vector2.from_angle(a)
				center=orbit_center+radial*orbit_radius*(.76+layer*.13+.07*sin(3.*a+phase*TAU))
				center.y+=flare*(.45-layer*.4+sin(a*2.-phase*PI)*.23)
				normal=Vector2(radial.x*.43,radial.y).normalized()
			elif thrust:
				var wave=sin((t*1.6-phase)*TAU+layer*TAU/3.)
				center+=normal*flare*(.71+wave*.55)*sign_y*arch
			else:
				var ripple=sin(t*11.+phase*TAU+layer)
				center+=normal*flare*sign_y*arch*(1.12+.21*ripple+(.32 if sweep_kind==&"cleave" else 0.))
			var w=flare*arch*(.15 if layer==1 else .29)*(.35+.65*t)
			rails.append(center-normal*w)
			rails.append(center+normal*w)
			colors.append(Color(tint,fade*arch*.74))
			colors.append(Color(edge,fade*arch*.09))
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),strip,rails,colors)

func _draw():
	var a=sin(PI*phase)
	if sweep_kind:secondary_trail()
	var size=Vector2.ONE*flare*3.7
	draw_texture_rect(glow,Rect2(head-size*.5,size),false,Color(edge,a*.55))
	for i in 6:
		var t=fposmod(phase+i*.381,1.)
		var along=(head-lead).normalized().rotated(.53*sin(4.7*i))
		var origin=head.lerp(lead,.1+i*.08)
		var p=origin+along*flare*3.*t+along.orthogonal()*sin(i*2.)*flare*sin(PI*t)
		shard(self,p,along,flare*(.21+.45*t),flare*.092,Color(edge.lightened(.48),a*sin(PI*t)))

# Nine paired cross sections with one tip at each end. Connect them directly
# so a thin arc at a grazing angle does not depend on polygon triangulation.
static var hit_strip=hit_indices()

static func hit_indices():
	var indices=PackedInt32Array()
	for i in 18:
		indices.append(i)
		indices.append(i+1+i%2)
		indices.append(i+2-i%2)
	return indices

static func paint_hit(w,f,at,k,u):
	var color=Color(f.color)
	var size=k*(1.32 if f.heavy else 1.)
	var fade=pow(1.-u,1.6)
	var hot=Color("fff8dc") if f.txt in ["metal","stone","wood"] else color.lightened(.72)
	var spark=Color("ffab38") if f.txt in ["metal","wood"] else color
	var axis=f.v
	var origin=at+(f.get("offset",Vector2.ZERO)-Vector2(0,f.r))*k
	var reach=f.get("sweep",Vector2.ZERO)
	# At the rim of the hitbox, carry a short curved afterimage into the mark.
	if reach.length()>8. and reach.length()<142. and u<.58:
		var start=origin+reach*k*(1.-smoothstep(.14,.72,u))
		var arc=reach.orthogonal().normalized()*size
		for i in 2:
			var points=PackedVector2Array([origin])
			for j in range(1,10):
				var t=j*.1
				var bend=sin(t*PI)
				var mid=origin.lerp(start,t)+arc*reach.length()*.095*bend
				var thickness=arc*(4. if i==0 else 1.6)*fade*bend
				points.append(mid+thickness)
				points.append(mid-thickness)
			points.append(start)
			var colors=PackedColorArray([Color(color if i==0 else Color.WHITE,1.-u/.58)])
			RenderingServer.canvas_item_add_triangle_array(w.get_canvas_item(),hit_strip,points,colors)
	w.glow(origin,65.*size,Color(color,.72*fade))
	w.glow(origin,43.*size,Color(Color.WHITE,fade))
	for i in 2:
		var dir=axis.rotated(i*1.51)
		var extent=(56. if i==0 else 24.)*size*(.72+u)
		shard(w,origin,dir,extent,5.*size*fade,Color(color.darkened(.32),fade))
		shard(w,origin,dir,extent*.9,2.4*size*fade,Color(Color.WHITE,fade))
	for i in f.sparks:
		var dir=axis.rotated(sin(i*2.41)*1.17+(PI if i%4==0 else 0.))
		var speed=(38.+29.*sin(i*9.8))*size
		var p=origin+dir*speed*(1.-.84*pow(1.-u,3.))+Vector2.DOWN*size*(34.*u*u-15.*u)
		var travel=dir.rotated(u*.6*signf(dir.x))
		shard(w,p,travel,(6.+3.*sin(i))*size,1.8*size*fade,Color(spark,fade))
		shard(w,p,travel,4.*size,.8*size*fade,Color(hot,fade))
