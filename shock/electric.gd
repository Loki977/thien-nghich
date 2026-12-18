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

func _draw():
	if g==null:return
	var tick=g.clock
	var cyan=Color("65eaff")
	for gate in g.z.gates:
		var a=g.scene.pin(gate.p)
		if a.distance_to(g.p)>1240:continue
		sheet(FACE,a,Vector2(138,72),Color(cyan,0.66))
		sheet(ARC,a-Vector2(0,68),Vector2(119,124),Color(cyan,0.82),fmod(tick*2.3,1),2,2,tick)
	if g.gear.guard>0:
		sheet(SHOCK,g.scene.pin(g.p)-Vector2(0,37),Vector2(180,173),Color("87ffda"),fmod(tick*1.6,0.76),3,3)
	if g.gear.kit.boost[0]>=5 and not g.casting():
		var h=g.hero
		var at=g.scene.pin(g.p)+Vector2(h.facing*15,-37)
		var c=Color(["59f9ff","ffcb43","ff5872"][min(2,g.gear.kit.boost[0]/5-1)])
		sheet(SPINE,at,Vector2(31,112),c,fmod(tick*3.5,1),4,1,h.facing*0.82)
	for f in g.fx:
		if f.kind not in ["shock","bolt","loot","pillar","sigil","array","arc","wave","slash"]: continue
		var u=clampf(f.t/f.life,0,1)
		var a=g.scene.effect_origin(f)
		var r=f.r*g.scene.view_scale()
		var aim=g.scene.screen_vector(f.v) if f.kind in ["slash","wave","arc"] else f.v
		if f.kind=="arc": aim=g.scene.pin(f.p+f.v)-a
		var c=Color(f.color,min(1,(1-u)*1.75))
		match f.kind:
			"shock":
				sheet(SHOCK,a-Vector2(0,22),Vector2(2.9,1.92)*r,c,u,3,3)
				sheet(IMPACT,a,Vector2(2.8,1.74)*r,Color(c,.63*(1-u)))
			"bolt","loot":
				var size=550 if f.kind=="bolt" else 132
				sheet(STORM,a-Vector2(0,size*0.5),Vector2(size*0.59,size),c,0,1,1,PI if int(u*22)%2 else 0)
				sheet(FLASH,a,Vector2.ONE*(174 if size==550 else 66),c,u,4,4)
			"pillar":
				sheet(SPINE,a-Vector2(0,146),Vector2(146,292),c,fmod(u*2,1),4,1)
			"sigil","array":
				sheet(FACE,a,Vector2(2.0,1.27)*r,c)
				sheet(ARC,a,Vector2(2.4,1.55)*r,c,fmod(u*4,1),2,2)
			"arc":
				sheet(BEAM,a+aim/2,Vector2(aim.length()*1.16,105),c,u,3,3,aim.angle())
				sheet(CHAIN,a+aim/2,Vector2(aim.length(),66),c,fmod(u*3,1),1,2,aim.angle())
				sheet(FLASH,a+aim,Vector2.ONE*102,c,u,4,4)
			"wave":
				var d=g.scene.wave_delta(f,u)
				sheet(BEAM,a+d/2,Vector2(d.length()+77,174),c,u,3,3,d.angle())
				sheet(SHOCK,a+d,Vector2.ONE*224,c,u,3,3)
			"slash":
				sheet(BLADE,a+aim*r*0.55,Vector2.ONE*r*1.72,Color(c,c.a*0.69),u,3,4,aim.angle())
				sheet(ARC,a,Vector2.ONE*r*2.27,c,u,2,2,aim.angle())
