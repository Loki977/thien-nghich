extends Node2D
# Textures from Electricity & Shock Stylized VFX Starter Kit 1.1.
# The particle lifecycle, projection and spell events are native Godot.
const FACE=preload("res://shock/Shock_DecalFINAL.png")
const BEAM=preload("res://shock/Shock_Beam_3x3_Horizontal.png")
const STORM=preload("res://shock/Lightning1_Ray1.png")
const FLASH=preload("res://shock/FlarePlasma_4x4.png")
const SHOCK=preload("res://shock/ShockFizzle_Expanding_3x3.png")
const IMPACT=preload("res://shock/GroundCrack_RadialPostExplody.png")
const BLADE=preload("res://shock/AnimeSlashFlipbook.png")
const CHAIN=preload("res://shock/Lightning_2x1.png")
const ARC=preload("res://shock/Eletric_Flipbook_V1.png")
const SPINE=preload("res://shock/Tx_electricity_05.png")
var g

func _ready():
	material=CanvasItemMaterial.new()
	material.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD

func sheet(tex,pos,size,col,u=0.0,nx=1,ny=1,angle=0.0):
	var frame=clampi(int(u*nx*ny),0,nx*ny-1)
	var step=tex.get_size()/Vector2(nx,ny)
	var corner=step*Vector2(frame%nx,frame/nx)
	draw_set_transform(pos,angle)
	draw_texture_rect_region(tex,Rect2(-size*0.5,size),Rect2(corner+Vector2.ONE,step-Vector2.ONE*2),col)
	draw_set_transform(Vector2.ZERO)

func illuminate(at,radius,tint):
	var extent=Vector2(1.36,.84)*radius
	draw_texture_rect(g.scene.glow,Rect2(at-extent,extent*2.),false,tint)

func _draw():
	if g==null:return
	var tick=g.clock
	for mark in g.field_magic.traces:
		var age=tick-mark[0]
		if age<0. or age>.62:continue
		var power=(1.-smoothstep(.02,.62,age))*(.29 if mark[6] else .15)
		var radius=clampf(mark[5],60.,212.)*g.scene.region.pixel_scale(mark[2])
		illuminate(g.scene.pin(mark[2]),radius,Color(g.field_magic.INK[mark[3]],power))
	if g.emissary:g.emissary.lightning(self,g)
	var hero_scale=g.scene.region.figure_scale(g.p)
	var hero_screen=g.scene.camera.unproject_position(g.scene.region.player[0].global_position)+g.cam
	g.path_arts.wings.light(self,g,hero_screen,hero_scale)
	if g.gear.guard>0:
		sheet(SHOCK,hero_screen-Vector2(0,37)*hero_scale,Vector2(180,173)*hero_scale,Color("ffd676" if g.story.dao==1 else "87ffda"),fmod(tick*1.6,0.76),3,3)
	if g.gear.kit.boost[0]>=5 and not g.casting():
		var h=g.hero
		var at=hero_screen+Vector2(h.facing*15,-37)*hero_scale
		var c=Color(["59f9ff","ffcb43","ff5872"][min(2,g.gear.kit.boost[0]/5-1)])
		sheet(SPINE,at,Vector2(31,112)*hero_scale,c,fmod(tick*3.5,1),4,1,h.facing*0.82)
	for f in g.fx:
		if f.kind not in ["pickup","shock","bolt","loot","pillar","sigil","array","arc","wave","slash"]: continue
		var u=clampf(f.t/f.life,0,1)
		var a=g.scene.effect_origin(f)
		var magnify=g.scene.region.pixel_scale(f.p)
		if f.kind in ["pillar","sigil","array","arc","wave","slash"]:magnify*=preload("res://skill_rules.gd").VISUAL
		var r=f.r*magnify
		var aim=g.scene.screen_vector(f.v) if f.kind in ["slash","wave","arc"] else f.v
		if f.kind=="arc": aim=g.scene.pin(f.p+f.v)-a
		var c=Color(f.color,min(1,(1-u)*1.75))
		var center=a
		if f.kind=="wave":center+=g.scene.wave_delta(f,u)
		elif f.kind=="slash":center+=aim*r*.55
		elif f.kind=="arc":center+=aim
		illuminate(center,clampf(r,68.*magnify,227.*magnify),Color(c,.31*c.a*(1.-u)))
		c.r*=1.19
		c.g*=1.19
		c.b*=1.19
		match f.kind:
			"pickup":
				var lift=Vector2(sin(u*PI)*.18,-u*.62)*r
				sheet(FLASH,a+lift,Vector2.ONE*r*1.45,c,u,4,4)
				if g.settings.detail>0:
					sheet(ARC,a+lift,Vector2.ONE*r,Color(c,.55*(1.-u)),u,2,2)
			"shock":
				sheet(SHOCK,a-Vector2(0,22)*magnify,Vector2(2.9,1.92)*r,c,u,3,3)
				sheet(IMPACT,a,Vector2(2.8,1.74)*r,Color(c,.63*(1-u)))
			"bolt","loot":
				var size=(550. if f.kind=="bolt" else 132.)*magnify
				if f.kind=="bolt" and f.r>=200.:
					if not Rect2(g.cam-Vector2(230,100),Vector2(1900,1460)).has_point(a):continue
					size*=1.45
				sheet(STORM,a-Vector2(0,size*0.5),Vector2(size*0.59,size),c,0,1,1,PI if int(u*22)%2 else 0)
				sheet(FLASH,a,Vector2.ONE*(maxf(174.*magnify,r*1.6) if f.kind=="bolt" else 66.*magnify),c,u,4,4)
			"pillar":
				sheet(SPINE,a-Vector2(0,146)*magnify,Vector2(146,292)*magnify,c,fmod(u*2,1),4,1)
			"sigil","array":
				sheet(FACE,a,Vector2(2.0,1.27)*r,c)
				sheet(ARC,a,Vector2(2.4,1.55)*r,c,fmod(u*4,1),2,2)
			"arc":
				sheet(BEAM,a+aim/2,Vector2(aim.length()*1.16,105*magnify),c,u,3,3,aim.angle())
				sheet(CHAIN,a+aim/2,Vector2(aim.length(),66*magnify),c,fmod(u*3,1),1,2,aim.angle())
				sheet(FLASH,a+aim,Vector2.ONE*102*magnify,c,u,4,4)
			"wave":
				var d=g.scene.wave_delta(f,u)
				sheet(BEAM,a+d/2,Vector2(d.length()+77*magnify,174*magnify),c,u,3,3,d.angle())
				sheet(SHOCK,a+d,Vector2.ONE*224*magnify,c,u,3,3)
			"slash":
				sheet(BLADE,a+aim*r*0.55,Vector2.ONE*r*1.72,Color(c,c.a*0.69),u,3,4,aim.angle())
				sheet(ARC,a,Vector2.ONE*r*2.27,c,u,2,2,aim.angle())
