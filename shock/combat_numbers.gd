extends Node2D
# Pixel figures and popup motion adapted from Lunemira/src/ui/battle_fx.gd.
var game

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for style in ["normal","crit","hurt"]:
		for i in 12:digit(style,i)

# Two short columns keep simultaneous drops clear of the nameplate and feet.
const LANES=8
const LIFE=1.52
var gains=[]
func receive(now,label,amount,tint):
	if amount<=0:return
	var free_at=[]
	free_at.resize(LANES)
	free_at.fill(now)
	for line in gains:
		if line.label==label and now-line.start<.22:
			line.amount+=amount
			return
		free_at[line.lane]=maxf(free_at[line.lane],line.start+LIFE)
	var lane=free_at.find(free_at.min())
	gains.append({"label":label,"amount":amount,"tint":Color(tint),"lane":lane,"start":free_at[lane]})

func rewards():
	if gains.is_empty():return
	var now=game.clock
	var feet=game.scene.camera.unproject_position(game.scene.region.player[0].global_position)
	var font=game.ui.bold
	for i in range(gains.size()-1,-1,-1):
		var line=gains[i]
		var u=(now-line.start)/LIFE
		if u>=1.:
			gains.remove_at(i)
			continue
		if u<0.:continue
		var text="+%d %s"%[line.amount,line.label]
		var size=21 if line.label=="EXP" else 19
		var width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var x=feet.x+54. if line.lane%2==0 else feet.x-54.-width
		var y=feet.y-22.-floori(line.lane/2.)*28.-72.*u-19.*u*u
		var at=Vector2(clampf(x,9.,1431.-width),y).round()
		var fade=1.-smoothstep(.48,1.,u)
		draw_texture_rect(game.scene.glow,Rect2(at-Vector2(42,38),Vector2(width+84,59)),false,Color(.025,.045,.08,.86*fade))
		draw_string_outline(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color(.035,.061,.093,fade))
		draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(line.tint,fade))

func _draw():
	if not game:return
	rewards()
	var occupied: Array[Rect2]=[]
	for e in game.fx:
		if e.kind in ["damage","critical"]:damage_popup(e,occupied)

# Five-bit rows for the outlined combat numerals, minus and critical accent.
const FIGURES = [
	[14,27,27,27,27,27,14],[4,12,28,12,12,12,30],
	[30,3,3,14,24,24,31],[30,3,3,14,3,3,30],
	[6,14,30,22,31,6,6],[31,24,24,30,3,3,30],
	[14,24,24,30,27,27,14],[31,3,6,6,12,12,12],
	[14,27,27,14,27,27,14],[14,27,27,15,3,3,14],
	[0,0,0,31,0,0,0],[12,12,12,12,8,0,8]]
const PALETTES = {
	"normal":["faffff","c2faff","72d7ee","113253"],
	"crit":["fffde5","ffe651","ff9126","671432"],
	"hurt":["fff5e7","ff9398","ff505f","4b1329"],
	"lotus":["fff8fd","ffa5d9","ff4f9b","531637"],
	"burn":["fff4ad","ffb550","ff6938","53213d"]}
var digits := {}

func digit(style: String,index: int) -> Texture2D:
	var key := style+str(index)
	if digits.has(key):
		return digits[key]
	var img := Image.create(8,11,false,Image.FORMAT_RGBA8)
	var palette: Array = PALETTES[style]
	for pass_id in 2:
		for y in 7:
			for x in 5:
				if (FIGURES[index][y] & (16>>x))==0:
					continue
				var col := x+1+int(y<3)
				if pass_id==0:
					img.fill_rect(Rect2i(col-1,y+1,3,4),Color("090e23"))
					img.fill_rect(Rect2i(col-1,y+1,3,3),Color(palette[3]))
				else:
					img.set_pixel(col,y+2,Color(palette[0 if y<3 else (1 if y<5 else 2)]))
	var tex := ImageTexture.create_from_image(img)
	digits[key] = tex
	return tex

func damage_popup(e: Dictionary,occupied: Array[Rect2]):
	var t := clampf(e.t/e.life,0.,1.)
	var crit: bool = e.style=="crit"
	var label := ("-" if e.style=="hurt" else "")+str(e.amount)+("!" if crit else "")
	var fade := 1.-smoothstep(.68,1.,t)
	var pop := .6+.72*(1.-pow(1.-minf(1.,t/.14),3.))-.39*smoothstep(.14,.33,t)
	var size := (4.15 if crit else (2.7 if e.style=="burn" else 3.35))*pop*(.42+.58*fade)
	var dir: float = [0.,-1.,1.,-.56,.56][e.lane]
	var height: float = [0.,14.,24.,60.,69.][e.lane]
	var anchor: Vector2 = game.scene.pin(e.p)-game.cam
	anchor.y -= e.height*game.scene.region.pixel_scale(e.p)
	var viewport := get_viewport_rect().size
	if not Rect2(Vector2.ZERO,viewport).grow(60.).has_point(anchor):return
	var p := anchor+Vector2(dir*(48.+46.*sqrt(t)),-18.-height-112.*sqrt(t)+16.*t*t)
	var half := size*(3.5*label.length()+1.)
	p.x = clampf(p.x,half+8.,viewport.x-8.-half)
	p.y = clampf(p.y,viewport.y*.15,viewport.y*.8056)
	var extent := Vector2(half,5.5*size)
	var origin := p
	for offset in [0.,-1.,1.,-2.,2.,-3.,3.]:
		p.y = clampf(origin.y+offset*(extent.y+24.),viewport.y*.15,viewport.y*.8056)
		var bounds := Rect2(p-extent,extent*2.)
		var collision := false
		for other in occupied:
			if bounds.intersects(other):
				collision = true
				break
		if not collision:
			break
	occupied.append(Rect2(p-extent,extent*2.))
	if crit and t<.46:
		var phase := t/.46
		for i in 12:
			var ray := Vector2.from_angle(i*TAU/12.+.22)
			var tail := p+ray*Vector2(half+5.,extent.y+4.)*(.95+phase*.5)
			var tip := tail+ray*(1.-phase)*(55. if i%2==0 else 27.)
			var edge := ray.orthogonal()*(1.-phase)*8.
			if edge.length()>.2:
				draw_colored_polygon(PackedVector2Array([tail-edge,tip,tail+edge]),Color(1.,.32,.06,1.-phase))
				draw_line(tail,tip,Color(1.,.93,.42,1.-phase),2.)
	for i in label.length():
		var ch := label[i]
		var id := 11 if ch=="!" else (10 if ch=="-" else int(ch))
		var offset := Vector2((i-(label.length()-1)*.5)*7.-4.,-5.5)
		if crit:
			offset.y -= i*.38
		draw_texture_rect(digit(e.style,id),Rect2((p+offset*size).round(),Vector2(8.,11.)*size),false,Color(1.,1.,1.,fade))


