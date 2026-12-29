extends RefCounted

const Filaments=preload("res://hero/weapon_filaments.gd")
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const Spirit=preload("res://shock/spirit_ink.gd")
const INK=Color("161427")
# Each row starts at the left edge of the sprite. Keep the same metal, jade
# and silk ramps for the 48 px emblems and the articulated in-world pieces.
const PALETTE={
	"k":INK,"s":Color("364464"),"i":Color("7391b5"),"l":Color("bfdff0"),"w":Color("fffcdf"),
	"b":Color("5e2930"),"o":Color("a65826"),"g":Color("e69939"),"y":Color("ffdb71"),
	"r":Color("961c34"),"R":Color("e73a32"),"f":Color("ff8650"),"h":Color("f9c687"),
	"j":Color("125152"),"a":Color("148669"),"m":Color("40d49b"),"t":Color("afffb2"),
	"p":Color("3e2c75"),"v":Color("7364e8"),"c":Color("65cfff"),"u":Color("befffc"),
}
const PIXELS={
	"K":[
		".....w","....wli","....wci","...lwcis","...lwuis","...lwcis","...lwcis","...lwcis",
		"...lwcis","...lwcis","...lwcis","...lwcis","...lwcis","...lwcis","...lwcvs","...lwcvs",
		"...lwcvs","...lwcis","...lwcis","...lwcvs","...lwcis","...lwiis","...lgsis","...oygo",
		"y..ygwgo..g","gyyyctcyygo",".ogojajogo","....ygy","....jms","....ajs","....jms",
		"....ajs","....jms","....ygy","....ogo",".....R","....RfR","....rR","....r"],
	"T":[
		"......w",".....wl",".....yli",".....wli","....ywwis","....lwwis","...ylwwlis","...ywgwlig",
		"...yggwgog","..gygowgogo","...ogoygo","....oyyo","....RfgRo","...RfygRRr","..Rfryg.rRr",
		".RfR.yo..rr","rrR..yg...r","rR...yg","r....yo",".....yg",".....go",".....go",".....go",
		".....go",".....go",".....yo",".....go",".....go",".....go",".....go",".....go",".....go",
		".....go",".....gb",".....gb",".....gb",".....gb",".....go",".....yg",".....go",".....g"],
	"B":[
		"...........w","..........wf",".........wfo","........wfRr",".......wfRRr","......wfRRro",
		".....wfRRRrg","....wfRRRryo","...wfRRRrgob","...wfRRRrgo","..wfRRRrrob","..yfRRRrgob",
		"..wfRRrgyo","..wfRRryrb","..wfRRrgob","..wfRRRrog","..wfRRRrgy","..wfRRRrog",
		"..wfRRrrob","..wfRrygo","..wfRryrb","..wfRroob","..yfRrrgb","..wfRryo","...gRgyo",
		"y..oywgo..g","gyyygRgyygo",".ogoRfRogo","...ogygb","....rRg","....Rrb","....rRg",
		"....Rrb","....rRg","....Rrb","....gyo","....ygo","....ogb"],
	"C":[
		"..y","..yg","...gy","...gog","...yogm","....yoga",".....yoga",".....myoga",
		"......myogj",".......tyogj",".......amygj",".......jmmyg",".......ayam","......aygo",
		"......joyg","......jygo",".......bgy",".......ogo",".......bgb",".......ogo",".......bgb",
		".......ogo",".......bgy","......jygo","......joyg","......aygo",".......ayam",".......jmmyg",
		".......amygj",".......tyogj","......myogj",".....myoga",".....yoga","....yoga","...yogm",
		"...gog","...gy","..yg","..y"],
	"N":[
		"............w","...........ywi","..........ywlgi","..........giilg","...........bwo",
		"....y.....ogygo.....g","..gyyyggggyywyygggggyyg",".yggoooogyoywyogoooooggo",
		"yggoaaaoygjywjygoaaaoggo","yoajjjj..yoywyoy..jjjaog","oaj......gghwhgg......jo",
		"yj.......ogowogo.......y","y........boywyobb.......g","..........gRwrb","..........ygwgb",
		"..........ywwgb",".........gwgyyo",".........ygobgo","..........bogob","..........ogbg",
		"..........ygoo",".........oygb",".........ygob","........gygob","........oygo",".........ob"],
	"X":[
		".......ll","......lwwi","......is.s","......lwis",".......si","......oygo","......yRgo",
		".....ilsli",".....wliis","....lwliss","....wlis","...lwlss","...wliis......l",
		"..lwlis......wl","..lwlss.....lwi","..lwliss...lwli","..lwliisssillii","...lwliiiiills",
		"...ilwlllllis","....islwwwls","......issi"],
	"H":[
		"........yyyyy","......yywwyyygg","....yyggooyooogggo","...ygoygajyjaoygoo",
		"..ygojaaatwtaaaajoo","..yojtygmmymmgymajg",".ygjaayjgyyygjymaaog",".yoajygoyojyogyoyaog",
		"ygjaayogyamaygoyagjgo","wgojaygytuwutygyaajoo","yygggygawwwwtagyggggg","ygojaygytuwutygyaajoo",
		"ygaaayogyamaygoyagjgo",".goajygoyojyogyoyaob",".ogjaayjgyyygjyjaaob","..gojmygmmymmgyjajb",
		"..ogojaaamgmaaaajbb","...ogoygajgjaoygob","....ogggoogoooggob","......ooggoggoo","........ooooo"],
	"P":[
		".......w","......uuc","......ucv","......ucv","u....uccvp....u","uc...ucwvp...uc","ucv..vuwcp..ucv",
		".ucp..vup..ucp",".ucvp..c..ucvp",".vucp.ucu.ucvp","..vuccuwuccvp","...vucuwucvp",
		"....gycvpgo",".....oyygo","......gvp","......ivp","......ivp","......ivp","......gyp","......ygo",
		"......cvp","......cvp","......cvp","......cvp","......ivp","......ivp","......gyp","......ygo",
		"......bvp","......vpp","......bvp","......vpp","......bvp","......vpp","......bvp","......vpp",
		"......ygo","......gvo","......vcp",".......v"],
	"L":[
		".yg.............gy","gywygggggggggggywyg","ojahhhhhhhhhhhhhajo",".jgwwwwwhwwwwwggj",
		".agwwwwRrwwwwwgja",".ygwhRrrRRrwhwggy",".ogwwwwrhwwwwwggo",".agwwwRrRwhwwwgja",
		".ogwhRwrwRwwhwggo",".ygwwwrrrwwwwwggy",".ogwwwwrhwwwwwggo",".agwhRrrRrwhwwgja",
		".ogwwwwrwhwwwwggo",".ygwhRRwRrwhwwggy",".ogwwwrwwRwrRwggo",".agwhrrwwwRrrwgja",
		".jghhhhhhhhhhhggj","oywyyyyyyyyyyyyywyo","gyyoggggggggggoyyyg",".jo.............oj"],
	"A":[
		".......yy..y","......ywygyg..g",".....yggwygooyg","....yyogyoggygo","....gojgyrggo",
		"......yyygygo",".....gyoygooyo","....gwgggoygogo","...gygowyyoggygo","..yyygggggggggggo",
		"..ogyyyyyyyyyyggo",".yjmmmmttttmmmmmjg",".ymtmmammtmamamajg",".ymaamtammmatamajg",
		".ymmmtaatmtmaamajg",".yjaaaaajajjajjajg","gyyyyyyyyyyyyyyygyo","oygggggggggggggggob",
		".orrRRRrrRRRrrrrob","..bbbbbbbbbbbbbbb"],
	"D":[
		"........g",".......y.g","......g...o",".....g.....o","....g.......o",".......yg",
		"......ywygo","....jjgygojjj","..ajmmgyggamjja","gyyyyyyyyyyyyyyyg","ojgojajjajajjogjo",
		".jgjpmujjjumpjgj",".jgjcumujumucjgj",".jgjcuwuuuwucjgj",".jgjcuwwwuwucjgj",
		".jgjmuwuwuwumjgj",".jgjjuuucuuujjgj","..ggaamamamaagg","..ogyyyyyyyyggo","....jjoogoojj",
		".......ygo",".......jaj",".......mtj",".......maj",".......aj","........j"],
	"link":[".lli","lwis","is.s","ls.s","iils",".is"],
	"slip":["yyyyy","RfgRR","ryyyR","RryrR","RyyyR","ryyyR","RryrR","RgygR","rgygr","rR.Rr"],
}

static var sprites:Dictionary={}
static var emblems:Dictionary={}

static func active(p:Variant)->String:
	var m:Variant=p.model
	if m.school_form=="" or m.mounted or m.lift>.1 or m.ride>.5 or m.meditating or p.meditation_preview:return ""
	if m.basic or (m.swing>0. and (m.spell_motion>=0 or m.action not in [&"cut",&"thrust",&"rise",&"spin",&"summon"])):return ""
	return m.school_form

static func held(form:String,gear:int)->int:
	match form:
		"":return gear
		"K":return 0
		"T":return 7
	return -1

static func view(d:int,action:StringName,u:float)->int:
	return posmod(d-roundi(8.*smoothstep(.1,.83,u)),8) if action==&"spin" else d

static func piece(p:CanvasItem,id:String,position:Vector2,pivot:Vector2,rotation:float,unit:Vector2)->void:
	p.draw_set_transform(position,rotation,unit)
	p.draw_texture(sprite(id),-pivot)
	p.draw_set_transform(Vector2.ZERO)

static func paint(p:Variant,form:String,hand:Vector2,tip:Vector2,d:int)->void:
	var m:Variant=p.model
	var t:float=p.t
	var u:float=1.-m.swing
	var attack:float=sin(u*PI) if m.swing>0. and not p.portrait else 0.
	var dir:Vector2=Vector2.DOWN.rotated(-PI*.25*d)
	var side:float=-1. if d==0 or d>4 else 1.
	var axis:Vector2=Vector2(side*(.55+.45*absf(dir.x)),dir.y*.49)
	var pulse:float=.72+sin(t*4.)*.16
	match form:
		"fan":
			var rot:float=side*(.32+attack*(1.42 if m.action!=&"rise" else -.75)+dir.y*.33)
			var spread:float=.48+.45*attack if m.action!=&"thrust" else .48-.29*attack
			var q:=hand+Vector2.UP.rotated(rot)*14.
			Filaments.wake(p,form,hand,q+Vector2.UP.rotated(rot)*19.,attack,side,t)
			Spirit.paint(p,"vermillion" if attack>.1 else "frost",q,Vector2(62.*spread,53.),rot)
			Aura.star(p,hand,3.,Color("ffcb70"),pulse)
		"seal":
			var q:=hand+Vector2(side*9.,-17.-attack*12.+sin(t*3.)*3.)
			Filaments.wake(p,form,hand,q,attack,side,t)
			Aura.light(p,q,24.,Color("67ff98"),pulse*.58)
			Spirit.paint(p,"stamp",q,Vector2.ONE*(35.+attack*6.),.09*side*sin(t*2.))
		"banner":
			var rot:float=side*(.18+attack*1.17+.07*sin(t*3.)+dir.y*.21)
			var q:=hand+Vector2(side*17.,-16.).rotated(rot)
			Filaments.wake(p,form,hand,hand+Vector2.UP.rotated(rot)*52.,attack,side,t)
			Spirit.paint(p,"standard",q,Vector2(side*(63.+5.*sin(t*6.)),80.),rot)
			Aura.star(p,hand+Vector2.UP.rotated(rot)*49.,3.,Color("e3b9ff"),pulse)
		"whisk":
			var sweep:float=attack*(1.16 if m.action!=&"rise" else -.68)
			var rot:float=side*(.43+sweep+.09*sin(t*2.5)+dir.y*.42)
			var shaft:=Vector2.UP.rotated(rot)
			var ring:=hand+shaft*27.
			Filaments.wake(p,form,hand,ring+shaft*12.,attack,side,t)
			Spirit.paint(p,"wand",hand+shaft*11.,Vector2(11.,36.),rot)
			var trail:float=side*(.47+.21*sin(t*3.)-.43*attack*cos(PI*u))
			for i in 2:
				var lag:float=trail+side*i*(.13+.35*attack)
				Spirit.paint(p,"tuft",ring+Vector2.DOWN.rotated(-lag)*19.,Vector2(side*23.,45.+5.*i),-lag,.92-i*.48)
			Aura.star(p,ring,4.1,Color("dfbaff"),pulse)
		"jade_sword":
			if m.action==&"thrust" and m.swing>0. and not p.portrait:return
			var q:=hand+Vector2(-side*(31.+attack*7.),-18.+sin(t*2.9)*3.-9.*attack)
			Filaments.wake(p,form,hand,q+Vector2.UP*23.,attack,-side,t)
			Aura.light(p,q,24.,Color("6fe3e1"),pulse*.55)
			Spirit.paint(p,"jade",q,Vector2(24.,64.),side*(-.29+.13*sin(t*2.)-.27*attack))
		"saber_guard":
			var thrust:float=attack if m.action==&"thrust" else 0.
			var swing:float=attack*(1. if m.action==&"cut" else -.43)
			var edge:Vector2=Vector2(side*cos(-.98+swing*1.46),sin(-.98+swing*1.46)+dir.y*.38).normalized()
			var grip:Vector2=hand+edge*18.
			Filaments.wake(p,form,hand,grip+edge*26.,attack,side,t)
			Spirit.paint(p,"saber",grip,Vector2(side*44.,56.),edge.angle()+PI*.5)
			var shield:Vector2=hand+Vector2(-side*(16.-thrust*12.),4.-thrust*5.)+dir*thrust*10.
			Spirit.paint(p,"buckler",shield,Vector2(30.-absf(dir.x)*5.,38.)*(1.+thrust*.19),side*(.13-.27*attack))
			Aura.star(p,shield+Vector2.UP*3.,2.7+thrust*4.,Color("ffe79d"),pulse)
		"bell":
			var float_at:Vector2=hand+Vector2(side*(17.+5.*attack),-16.+cos(t*3.2)*2.5-attack*8.)
			Filaments.wake(p,form,hand,float_at,attack,side,t)
			Aura.light(p,float_at,27.,Color("ffb74f"),pulse*.46)
			Spirit.paint(p,"bell",float_at,Vector2.ONE*(40.+7.*attack),.13*sin(t*3.)+side*attack*.42)
			Aura.star(p,float_at+Vector2.DOWN*13.,3.1,Color("fff2af"),pulse)
		"daggers":
			var forward=axis.normalized()
			var swing=attack*(1. if m.action==&"rise" else -1.)
			var offhand=hand+Vector2(-side*(17.-swing*6.),5.-9.*swing)
			var back=(-forward).rotated(side*(.82+swing))
			var front=forward.rotated(side*(-.55+swing))
			Filaments.wake(p,form,offhand,offhand+back*26.,attack,-side,t)
			Filaments.wake(p,form,hand,hand+front*30.,attack,side,t)
			dagger(p,offhand,back,.98)
			dagger(p,hand,front,1.14)
		"hammer":
			var windup=-1.16-.28*sin(t*1.8)
			if m.swing>0.:windup=lerpf(-1.98,.64,smoothstep(.12,.56,u))-1.8*smoothstep(.63,1.,u)
			var strike=Vector2(side*cos(windup),sin(windup)+dir.y*.36).normalized()
			Filaments.wake(p,form,hand,hand+strike*35.,attack,side,t)
			hammer(p,hand+strike*29.,strike,1.13+.19*attack,1.)
		"B","K","T":
			var blade:Vector2=tip-hand
			if blade.length()<1.:blade=Vector2(axis.x,.16+.26*dir.y)*62.
			var length:float=clampf(blade.length(),19.,76.)
			var apex:Vector2=hand+blade.normalized()*length
			var pivot:Vector2=Vector2(6.5,33.)
			var color:Color=Color("ff6939") if form=="B" else Color("77dbff")
			piece(p,form,hand,pivot,blade.angle()+PI*.5,Vector2(side*1.52,length/32.))
			Aura.light(p,apex,10.,color,.29*pulse)
			Aura.silk(p,hand-blade.normalized()*length*.15,PI*.55,13.,1.17,t*6.,Color("be1a32"),Color("ffcf63"))
		"ice_bow":
			Filaments.wake(p,form,hand,hand+axis.normalized()*33.,attack,side,t)
			ice_bow(p,hand,axis,side,m.bow_draw if m.swing>0. else 0.)
		"C":
			# Draw the string from the limb tips to the nock until release.
			var draw:float=smoothstep(.02,.43,u)*(1.-smoothstep(.43,.54,u))
			var angle:float=axis.angle() if side>0. else (axis.angle()+PI)
			p.draw_set_transform(hand,angle,Vector2(side*1.68,1.7))
			var nock:Vector2=Vector2(-6.-draw*12.,0.)
			var string:PackedVector2Array=PackedVector2Array([Vector2(-5,-19),nock,Vector2(-5,19)])
			p.draw_polyline(string,Color("41311d"),1.12)
			p.draw_polyline(string,Color("fce8ad"),.65)
			if draw>0.:
				var point:Vector2=nock+Vector2.RIGHT*31.
				p.draw_line(nock,point,Color("bc752e"),1.4)
				p.draw_line(nock,point,Color("ffe097"),.55)
				p.draw_colored_polygon([point+Vector2(1,0),point+Vector2(-5,-2.3),point+Vector2(-4,0),point+Vector2(-5,2.3)],Color("96ffc9"))
				p.draw_colored_polygon([nock,nock+Vector2(1,-2.1),nock+Vector2(6,0),nock+Vector2(1,2.1)],Color("249763"))
			p.draw_texture(sprite("C"),Vector2(-8.5,-20.5))
			p.draw_set_transform(Vector2.ZERO)
		"N":
			var recoil:float=sin(PI*smoothstep(.49,.63,u))
			var angle:float=axis.angle()+PI*.5-side*(.16+.11*recoil)
			piece(p,"N",hand,Vector2(13.5,21.),angle,Vector2(1.58,1.45+.4*absf(dir.x)))
		"X":
			# Each joint trails the wrist. Extend the hook along the strike
			# and let the last links fall back under their own weight.
			var q:Vector2=hand
			var a:float=0.
			for j:int in 10:
				var f:float=j/9.
				var sweep:float=smoothstep(.12,.48,u-f*.13)*(1.-smoothstep(.53,.92,u-f*.08))
				var curl:float=.96-1.5*f+sin(t*3.9-f*4.)*.27
				a=side*lerpf(curl,PI*.5-.44*dir.y+sin(f*4.+u*7.)*.4,sweep)
				var step:Vector2=Vector2(sin(a),cos(a))*(4.2+2.3*sweep)
				piece(p,"link",q+step*.5,Vector2(3,4),-a,Vector2(1.13 if j%2 else .68,1.04))
				q+=step
			piece(p,"X",q,Vector2(9,3),-a,Vector2(side*1.24,1.24))
		"H":
			var center:Vector2=hand+axis*6.
			var width:float=1.98-.56*absf(dir.x)+.22*attack
			piece(p,"H",center,Vector2(11.5,11.5),side*.09,Vector2(width,2.04))
			Aura.star(p,center,3.4+attack*3.,Color("ffcd68"),pulse)
		"P":
			var angle:float=side*(.38+.13*absf(dir.x)+attack*(.94+.38*dir.y))
			var crown:Vector2=hand+Vector2(0,-44.).rotated(angle)
			var fork:Vector2=Vector2(10,-6).rotated(angle)
			var blue:Color=Color("6cb5ff")
			Aura.light(p,crown,22.,blue,.47*pulse)
			piece(p,"P",hand,Vector2(8.5,28.),angle,Vector2(1.5,2.14))
			Aura.bolt(p,crown,crown+fork,t*2.,blue,pulse)
			Aura.star(p,crown,3.9,blue,pulse)
		"L","A","D":
			var q:Vector2=hand+Vector2(side*(14.+attack*4.),-16.+cos(t*3.2)*2.)
			var color:Color=Color("ffb341") if form!="D" else Color("39ffd2")
			Aura.light(p,q,24.,color,.32*pulse)
			if form=="L":
				piece(p,"L",q,Vector2(10.5,11.),side*.16+.09*sin(t*2.5),Vector2(1.22,1.51))
				for i:int in 2:
					var a:float=t*3.1+i*PI
					var slip:Vector2=q+Vector2(cos(a)*18.,sin(a)*6.+6.)
					piece(p,"slip",slip,Vector2(3.5,6),.37*cos(a),Vector2.ONE*1.17)
			elif form=="A":
				piece(p,"A",q,Vector2(10.5,11.),.04*sin(t*2.),Vector2.ONE*1.6)
				Aura.star(p,q+Vector2(-4.,-10.),3.5,color,pulse)
				for j:int in 3:
					var a:float=t*2.4+j*TAU/3.
					Aura.star(p,q+Vector2(14.*cos(a),15.+3.*sin(a)),2.,color,pulse)
			else:
				var a:float=sin(t*3.)*.19-side*.12
				q=hand+Vector2(side*7.,-17.)
				piece(p,"D",q,Vector2(9.5,12.),a,Vector2.ONE*1.39)
				Aura.star(p,q+Vector2(0,5),4.,color,pulse)
				for j:int in 4:
					var f:float=fposmod(t*.81+j*.25,1.)
					Aura.star(p,q+Vector2(sin(t*2.9+j*2.)*13.,6.-29.*f),2.2,color,sin(f*PI))

static func dagger(p:CanvasItem,hand:Vector2,axis:Vector2,z:float):
	p.draw_set_transform(hand,axis.angle(),Vector2.ONE*z)
	p.draw_polygon([Vector2(-6,-2),Vector2(6,-2),Vector2(26,-5),Vector2(17,2),Vector2(7,4),Vector2(-6,2)],
		[INK,Color("7850a9"),Color.WHITE,Color("b8b3fa"),Color("393447"),INK])
	p.draw_polygon([Vector2(4,0),Vector2(22,-3),Vector2(12,1)],[Color("6138be"),Color.WHITE,Color("db76ff")])
	p.draw_polygon([Vector2(5,-7),Vector2(8,0),Vector2(4,6),Vector2(3,0)],[Color("ffe6be"),INK,Color("cebfee"),INK])
	p.draw_circle(Vector2(5,0),2.,Color("ff304e"),true,-1.,true)
	p.draw_set_transform(Vector2.ZERO)

static func hammer(p:CanvasItem,head:Vector2,axis:Vector2,z:float,a:float):
	p.draw_set_transform(head,axis.angle()-PI*.5,Vector2.ONE*z)
	var iron=Color("292039",a)
	var edge=Color("f4be73",a)
	var amber=Color("ff6721",a)
	var fire=Color("fff6a3",a)
	p.draw_polygon([Vector2(-2.5,-35),Vector2(2.5,-35),Vector2(2.5,-2),Vector2(-2.5,-2)],[iron,Color("956748",a),iron,iron])
	p.draw_circle(Vector2(0,-35),3.7,edge,true,-1.,true)
	p.draw_circle(Vector2(0,-35),2.,iron,true,-1.,true)
	for i in 5:p.draw_rect(Rect2(-2.6,-34.+5.*i,5.2,1.25),edge)
	p.draw_polygon([Vector2(-16,-7),Vector2(-11,-10),Vector2(11,-10),Vector2(16,-7),Vector2(16,7),Vector2(11,10),Vector2(-11,10),Vector2(-16,7)],
		[iron,edge,Color("a2755e",a),iron,iron,Color("672c2b",a),iron,Color("403451",a)])
	for side in [-1.,1.]:
		p.draw_set_transform(head,axis.angle()-PI*.5,Vector2(side*z,z))
		p.draw_polygon([Vector2(7,-11),Vector2(12,-11),Vector2(14,-8),Vector2(14,8),Vector2(11,11),Vector2(7,11)],
			[edge,iron,Color("875648",a),iron,edge,iron])
		p.draw_polyline([Vector2(10,-9),Vector2(10,9)],edge,.74,true)
		for y in [-6.,6.]:
			p.draw_circle(Vector2(12.,y),.86,edge,true,-1.,true)
		p.draw_polyline([Vector2(7,-8),Vector2(4,-5),Vector2(2,-6)],edge,.44,true)
		p.draw_polyline([Vector2(7,8),Vector2(4,5),Vector2(2,6)],edge,.44,true)
		p.draw_polyline([Vector2(0,-10),Vector2(6,-3),Vector2(4,2),Vector2(7,5),Vector2(3,10)],amber,1.4,true)
	p.draw_polygon([Vector2(0,-9),Vector2(5,0),Vector2(0,9),Vector2(-5,0)],[iron,amber,fire,amber])
	p.draw_polygon([Vector2(0,-5),Vector2(2,0),Vector2(0,5),Vector2(-2,0)],[fire,edge,fire,amber])
	p.draw_set_transform(Vector2.ZERO)

static func ice_bow(p:CanvasItem,hand:Vector2,axis:Vector2,side:float,draw:float):
	var angle=axis.angle() if side>0. else axis.angle()+PI
	p.draw_set_transform(hand,angle,Vector2(side,1.))
	var nock=Vector2(-10.-draw*21.,0.)
	for sign_y in [-1.,1.]:
		var bend=Vector2(-10.-draw*7.,sign_y*(37.-draw*4.))
		p.draw_line(bend,nock,Color("c7f7ff"),1.15,true)
		var limb=PackedVector2Array([Vector2(0.,sign_y*3.),Vector2(3.,sign_y*10.),
			Vector2(0.,sign_y*18.),bend+Vector2(-3.,-7.*sign_y),bend])
		p.draw_polyline(limb,Color("22558e"),5.,true)
		p.draw_polyline(limb,Color("c2fbff"),2.,true)
		for i in 3:
			var base=limb[i+1]
			var d=Vector2(8.-i,sign_y*(11.-i))
			p.draw_polygon([base,base+d*.5+Vector2(3,0),base+d,base+d*.5-Vector2(2,0)],
				[Color("2872ce"),Color("82e7ff"),Color.WHITE,Color("538eff")])
		Filaments.feather(p,bend,Vector2(0.,-sign_y),sign_y,12.,Color("2c99eb"),Color("d2a7ff"))
		p.draw_circle(limb[1],2.6,Color("5bd9ff"),true,-1.,true)
		p.draw_circle(limb[1],1.4,Color.WHITE,true,-1.,true)
	if draw>0.:
		var arrow=nock+Vector2.RIGHT*54.
		p.draw_line(nock,arrow,Color("cffaff"),1.9,true)
		p.draw_polygon([arrow+Vector2(6,0),arrow+Vector2(-6,-4),arrow+Vector2(-3,0),arrow+Vector2(-6,4)],
			[Color.WHITE,Color("58dfff"),Color("65b8ff"),Color("afffff")])
	p.draw_set_transform(Vector2.ZERO)

static func sprite(id:String)->Texture2D:
	if sprites.has(id):return sprites[id]
	var rows:Array=PIXELS[id]
	var width:int=0
	for row:String in rows:width=maxi(width,row.length())
	var im:Image=Image.create(width+2,rows.size()+2,false,Image.FORMAT_RGBA8)
	for y:int in rows.size():
		var row:String=rows[y]
		for x:int in row.length():
			var dot:String=row[x]
			if dot==".":continue
			im.set_pixel(x+1,y+1,PALETTE[dot])
			for off:Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var q:Vector2i=Vector2i(x+1,y+1)+off
				if im.get_pixelv(q).a==0.:im.set_pixelv(q,INK)
	sprites[id]=ImageTexture.create_from_image(im)
	return sprites[id]

static func icon(form:String)->Texture2D:
	if emblems.has(form):return emblems[form]
	if not PIXELS.has(form):return null
	var source:Image=sprite(form).get_image()
	var angle:float=.69 if form in ["B","T","K","P","N"] else (-.42 if form=="C" else 0.)
	var half:Vector2=Vector2(source.get_size())*.5
	var factor:float=44./maxf(half.x*2.,half.y*2.)
	var im:Image=Image.create(96,96,false,Image.FORMAT_RGBA8)
	for y:int in 96:
		for x:int in 96:
			var q:Vector2i=Vector2i((half+Vector2(x-47.5,y-47.5).rotated(-angle)/(factor*2.)).floor())
			if Rect2i(Vector2i.ZERO,source.get_size()).has_point(q):im.set_pixel(x,y,source.get_pixelv(q))
	im.fix_alpha_edges()
	im.resize(48,48,Image.INTERPOLATE_LANCZOS)
	emblems[form]=ImageTexture.create_from_image(im)
	return emblems[form]
