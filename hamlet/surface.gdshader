shader_type spatial;
uniform vec3 daylight=vec3(1.);
render_mode specular_disabled, ambient_light_disabled, cull_disabled;
uniform int family;
uniform bool forbidden=false;
uniform vec4 dunes;
uniform vec4 vitrified;
uniform vec4 vortex;
uniform vec3 shelter[3];
uniform float sweep_angle;
uniform vec4 crystal_beam;
uniform float beam_heat;
uniform bool jade_city=false;
uniform bool khe=false;
uniform sampler2D canopy_map : filter_linear, repeat_disable;
uniform vec2 khe_sun;
uniform vec2 habitat_scale=vec2(0.);
uniform sampler2D habitat : filter_linear, repeat_disable;
uniform float breeze=1.;
uniform float coverage=1.;
uniform int season;
uniform vec3 biome=vec3(1.0);
uniform float map_unit;
uniform vec3 hero;
uniform vec3 rider;
uniform vec3 scorpion;
uniform vec2 travel;
uniform vec3 gust;
uniform vec4 skill_blast;
uniform float riding;
uniform vec3 pulse_at;
uniform vec3 pulse;
uniform vec3 element_light;
uniform vec3 element_at;
uniform vec4 white_fire;
uniform float clock;
uniform vec4 fault;
uniform vec4 pit;
uniform float fault_time=-1.;
uniform float fault_length=28.6;
uniform float focus_depth;
uniform vec3 haze=vec3(.72,.79,.84);
varying vec3 wp;
varying float seed;
varying vec3 paint;

float hash(vec3 v){
	v=fract(v*.1031);
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	seed=hash(MODEL_MATRIX[3].xyz);
	paint=mix(COLOR.rgb,sqrt(COLOR.rgb),.14);
	if(family==9){
		float phase=fract(seed*9.7+clock*(.11+.063*seed));
		float a=clock*2.6+seed*119.;
		float spin=sin(a)*1.38;
		VERTEX*=smoothstep(.0,.09,phase)*(1.-smoothstep(.89,1.,phase));
		vec3 leaf=(MODEL_MATRIX*vec4(VERTEX,0.)).xyz;
		leaf.yz=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*leaf.yz;
		vec3 drift=vec3(phase*1.73+.46*cos(a),3.9*(1.-phase)+.12*sin(a),.57*sin(a*.64));
		VERTEX=(inverse(MODEL_MATRIX)*vec4(leaf+drift,0.)).xyz;
		wp=MODEL_MATRIX[3].xyz+drift;
	}
	if(family==7){
		float t=fract(clock*(.92+seed*.42)+seed*3.7);
		VERTEX*=.94-.73*t;
		vec3 arc=vec3((seed-.5)*t*1.88,t*(1.-t)*(3.5+seed*5.)-.34,t*2.);
		VERTEX+=(inverse(MODEL_MATRIX)*vec4(arc,0.)).xyz;
	}
	if(family==1 || family==2 || family==5){
		float b=family==1?.071:(family==5?.084:.052);
		float wind=sin(clock*1.53+wp.x*.41+wp.z*.34)+.39*sin(clock*2.96+wp.z*.71+wp.x*.57);
		float strength=(family==2 ? UV.y : 1.);
		wind+=.48*sin(wp.x*1.63+wp.z*.81-clock*3.1);
		vec3 displacement=vec3(b*wind,.14*b*sin(3.12*clock+wp.z),b*wind*.32)*strength;
		if(khe)displacement*=breeze;
		if(family==2){
			// All petals on a stem use its root so they stay attached.
			vec2 root=UV2*map_unit;
			vec2 delta=root-hero.xz;
			float pace=clamp(length(travel),0.,1.);
			vec2 dir=travel/max(.001,length(travel));
			vec2 side=vec2(-dir.y,dir.x);
			float behind=clamp(-dot(delta,dir),0.,3.8);
			vec2 away=delta+dir*behind;
			float thrust=(1.-smoothstep(.4,1.75,abs(wp.y-hero.y)))*(1.-smoothstep(.14,1.28+.7*riding,length(away)))*(1.-smoothstep(.1,3.8,behind));
			// A bounded curve keeps distant stems finite on GL Compatibility.
			float lateral=2.*smoothstep(-.20,.20,dot(delta,side))-1.;
			vec2 part=mix(normalize(delta+vec2(.001)),side*lateral,pace);
			vec2 surge=root-gust.xy;
			float blade=gust.z*(1.-smoothstep(.12,2.65,length(surge)));
			float impact=skill_blast.w*(1.-smoothstep(.05,max(.1,skill_blast.z),length(root-skill_blast.xy)));
			if(khe)thrust*=1.-riding;
			float force=impact+thrust*(.29+.22*pace+.32*riding)+blade;
			vec2 push=part*thrust*(.5+.38*pace+.47*riding)+normalize(surge+vec2(.001))*blade;
			push+=normalize(root-skill_blast.xy+vec2(.001))*impact*1.8;
			push+=side*sin(clock*19.+behind*2.5)*(.18*thrust*riding+.19*blade);
			displacement.xz+=.47*strength*push/max(1.,length(push));
			displacement.y-=strength*.23*min(1.,force);
		}
		VERTEX+=(inverse(MODEL_MATRIX)*vec4(displacement,0.)).xyz;
		if(khe && family==2 && hash(vec3(UV2,1.))>=coverage)VERTEX=vec3(UV2.x,-50.,UV2.y);
	}
}
float jag(float x){
	float f=fract(x);
	return mix(hash(vec3(floor(x),9.,12.)),hash(vec3(floor(x)+1.,9.,12.)),f)*2.-1.;
}

// Sample the sword scar in ground coordinates, including paved roads and steps.
// Three broken edges expose a black seam, a molten lip and branching fractures.
void fault_line(vec2 point, inout vec3 base, inout vec3 glow){
	vec2 d=point-fault.xy;
	float x=dot(d,fault.zw);
	float y=dot(d,vec2(-fault.w,fault.z));
	float u=x/fault_length;
	if(u<0. || u>1. || abs(y)>5.4){return;}
	float age=fault_time;
	float heat=1.-smoothstep(.12,10.,age);
	float taper=pow(max(.00001,sin(u*3.14159)),.39);
	float extent=(.68+.32*heat)*taper;
	float jagged=.54*jag(x*1.4)+.26*jag(x*4.6)+.07*jag(x*11.);
	float mid=y-jagged*extent;
	float width=(1.28+.38*jag(1.18*x+9.)+.21*jag(4.1*x))*extent;
	float edge=abs(mid)-width;
	float branch=abs(mid)*.83;
	float n=x*.49-branch*.85+jag(x*6.+branch)*.12;
	float crack=abs(fract(n)-.5)-.067*max(0.,1.-branch/3.6)*extent;
	float veins=(1.-smoothstep(.0,.025,crack))*(1.-smoothstep(1.,4.6*extent+1.01,abs(y)));
	float dust=(1.-smoothstep(-.06,.91,edge));
	float rim=exp(-abs(edge)*8.);
	float seam=(1.-smoothstep(-.14,.04,edge));
	float lava=exp(-abs(mid+.16*jag(x*6.))*6.)*seam;
	float grain=hash(floor(vec3(x,mid,1.)*27.));
	float fade=(1.-smoothstep(.0,10.,age))*(1.-smoothstep(.10+age*5.,.19+age*5.,u));
	float amount=clamp(.64*dust+seam+veins,0.,1.)*fade;
	base=mix(base,vec3(.036,.013,.062)*(grain+.68),amount);
	vec3 hot=mix(vec3(1.,.16,.035),vec3(1.,.76,.16),heat*heat);
	vec3 fire=hot*(rim*1.72+veins*.64+lava*1.9)*(.67+grain*.32+.16*sin(age*7.+x*3.));
	fire+=seam*vec3(.33,.045,.096)*(abs(mid)+.07)*grain;
	fire+=vec3(.2,.78,.86)*exp(-age*3.8)*(rim+dust*.57+lava);
	glow=glow*(1.-amount)+fire*fade*(.45+.65*heat);
}
// Continuous brush texture in world space keeps the path still when the camera moves.
float brush(vec2 p){
	vec2 cell=floor(p);
	vec2 t=fract(p);
	t=t*t*(3.-2.*t);
	return mix(mix(hash(vec3(cell,3.)),hash(vec3(cell+vec2(1.,0.),3.)),t.x),
	           mix(hash(vec3(cell+vec2(0.,1.),3.)),hash(vec3(cell+vec2(1.),3.)),t.x),t.y);
}

#include "res://hamlet/caldera.gdshaderinc"

void fragment(){
	// The centre of the mask is above the feet and closer to the camera than
	// the upright player billboard. Include that depth gap under the eaves.
	bool town=khe || jade_city;
	bool obstacle=family==1 || family==5 || ((family==0 || family==10 || family==3) && wp.y>hero.y+1.);
	if(town)obstacle=family!=8 && (wp.y>hero.y+.16 || family==1 || family==5);
	if(hero.y<50. && obstacle && VERTEX.z>rider.z+(town ? -.68 : .1)){
		vec2 rel=VERTEX.xy-rider.xy*VERTEX.z/min(-.01,rider.z);
		bool wide=forbidden || jade_city || khe;
		float fade=1.-smoothstep(wide ? 1.45 : .82,wide ? 3.25 : 1.68,length(rel*vec2(1.,.78)));
		if(fade>.0 && hash(vec3(floor(FRAGCOORD.xy),1.))<fade*(town ? 1. : .99))discard;
	}
	if(family==2 && dunes.z>0.){
		float d=length((wp.xz-dunes.xy)*vec2(1.,.58));
		if(hash(vec3(floor(wp.xz*1.4),2.))<dunes.z*(1.-smoothstep(19.,37.,d)))discard;
	}
	if(scorpion.z<-.1 && obstacle && VERTEX.z>scorpion.z){
		vec2 rel=VERTEX.xy-scorpion.xy*VERTEX.z/scorpion.z;
		float veil=1.-smoothstep(7.5,11.5,length(rel*vec2(.86,1.)));
		if(hash(vec3(floor(FRAGCOORD.xy),3.))<veil)discard;
	}
	if(pit.z>0. && wp.y<pit.w+1.95 && distance(wp.xz,pit.xy)<pit.z) discard;
	float g=hash(floor(wp*18.));
	float patches=hash(floor(wp*4.));
	vec3 base=paint*(.91+g*.072+patches*.068);
	if(family==1 || family==5){
		float fleck=hash(floor(wp*8.));
		float mottling=brush(wp.xz*3.1+wp.y*2.);
		base=paint*(.76+.051*g+.08*patches+.045*fleck+.26*smoothstep(.38,.71,mottling));
		if(paint.r>paint.g*1.25 && paint.r>.44){
			float bloom=smoothstep(.69,.98,fleck+.13*g);
			base=mix(base,vec3(1.,.78,.66),bloom*.16);
		}
	}
	if(family==8){
		vec2 p=wp.xz;
		float broad=brush(p*.19);
		float medium=brush(p*.89+1.52*broad);
		float fine=brush(p*vec2(4.1,7.3)+medium*.81);
		float shade=broad*.53+medium*.31+fine*.16;
		float clearing=smoothstep(.24,.81,shade);
		vec3 grass=mix(paint*vec3(.68,.78,.88),paint*vec3(1.16,1.13,1.04),clearing);
		if(khe)grass=mix(vec3(.12,.39,.31),vec3(.69,.84,.40),clearing);
		grass+=vec3(.059,.049,.022)*smoothstep(.62,.79,medium*.62+fine*.38);
		grass*=.93+fine*.09+g*.05;
		float edge=UV.x-6.55+UV.y*2.6+(medium-.5)*2.9+(fine-.5)*1.3;
		float track=1.-smoothstep(-1.2,.93,edge);
		float verge=1.-smoothstep(.28,2.14,abs(edge+.3));
		vec3 soil=mix(vec3(.63,.394,.277),vec3(.92,.73,.50),.18+.34*broad+.25*medium+.13*fine+.10*g);
		soil*=1.-.10*verge;
		base=mix(grass*(1.-.12*verge),soil,track);
		float cloud=brush(p*.072+vec2(clock*.034,clock*.022));
		if(!khe)base*=mix(vec3(.79,.87,.95),vec3(1.02,1.,.96),smoothstep(.22,.64,cloud));
	}
	if(family==6){
		float stratum=brush(vec2(wp.x+wp.z,wp.y*2.1)+brush(wp.xz*2.3));
		float moss=brush(wp.xz*1.9+wp.y*.53);
		base*=.72+.32*smoothstep(.25,.64,stratum)+.13*patches;
		base=mix(base,vec3(.33,.42,.26),.51*smoothstep(.57,.75,moss));
	}
	if(family==3){
		float grain=hash(floor(wp*vec3(5.,16.,5.)));
		vec2 p=wp.xz;
		float vein=sin(p.y*21.+sin(p.x*4.)+2.*sin(p.y*2.+p.x*1.8));
		base*=.973+.039*vein;
		base*=.95+grain*.09;
	}
	float from_focus=-VERTEX.z-focus_depth;
	float mist=smoothstep(3.,48.,from_focus)*.83;
	if(family==6) mist=max(mist,.22);
	if(!khe && family!=4 && family!=7){
		float cloud=brush(wp.xz*.119+vec2(clock*.02,clock*.011))+.14*sin(wp.z*.53);
		float sun=smoothstep(.31,.72,cloud+.1*(patches-.5));
		base*=mix(vec3(.82,.92,1.04),vec3(1.14,1.09,.99),sun);
		if(family==1 || family==2 || family==5 || family==8) {
			float spots=brush(wp.xz*1.45+.27*wp.y+vec2(.09*clock,.0));
			base+=vec3(.154,.124,.049)*smoothstep(.59,.85,spots)*sun;
		}
	}
	if(family==1 || family==2 || family==5 || family==8){
		base*=biome;
		if(season==0) {
			base*=vec3(1.04,1.12,.99);
			if(family==1 && paint.r>paint.g)base=mix(base,vec3(.97,.57,.71),.34);
		}
		if(season==1)base*=vec3(.87,1.05,.97);
		if(season==2){
			float leaf=family==8?.16:.57;
			if(khe)leaf=(family==1 || family==5) ? .54*smoothstep(.0,.2,paint.r-paint.g) : .04;
			base=mix(base,vec3(1.18,.58,.16)*max(base.g,base.r)*1.36,leaf*(.63+patches*.44));
		}
	}
	if(khe && family!=4 && family!=7){
		vec2 p=wp.xz;
		vec2 uv=(p*vec2(8.,4.64)+32.)/vec2(1088.,464.);
		vec3 shade=texture(canopy_map,uv).rgb;
		float grove=texture(canopy_map,uv+vec2(khe_sun.x*.018,-.009)).g;
		float cloud=.5+.26*sin(p.x*.21+clock*.19)+.24*cos(p.y*.17+p.x*.11+clock*.14);
		float sun=khe_sun.y*(.18+.82*smoothstep(.18,.72,cloud));
		float dapples=brush(p*1.17+vec2(sin(clock*1.2+p.y),cos(clock*.81+p.x))*.14*breeze);
		float canopy=grove*(1.-smoothstep(2.,6.,wp.y));
		float spots=smoothstep(.50,.78,dapples)*canopy;
		if(family==1 || family==5){
			if(paint.g>paint.r)base*=vec3(.78,1.13,1.13);
			else base=mix(base,vec3(1.,.57,.47),.18);
		}
		if(family==0 && paint.b>paint.r)base*=vec3(.88,1.27,1.19);
		if(family==3 && wp.y<1.6)base=mix(base,vec3(.72,.74,.71)*(.81+.27*base.g),.28);
		base*=1.-(.37*shade.r+.25*shade.b)*(1.-smoothstep(.7,3.,wp.y));
		base*=mix(vec3(.73,.88,1.04),vec3(1.21,1.18,1.06),sun*(1.-canopy*.81));
		base+=vec3(.39,.36,.17)*spots*sun;
		mist=max(mist,.18*smoothstep(1.,19.,from_focus));
	}
	if(season==3 && family!=4 && family!=7 && family!=9){
		float up=clamp((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y,0.,1.);
		float cover=brush(wp.xz*.82+wp.y*.32)*.52+.27*patches+.21*g;
		float frost=smoothstep(.45,.87,cover+.16*up)*smoothstep(.04,.66,up);
		if(family==1 || family==5)frost=max(frost,smoothstep(.65,.84,cover)*.65);
		if(family==8)frost*=.52+.48*smoothstep(5.,9.,UV.x);
		base=mix(base*vec3(.74,.86,1.05),vec3(.71,.82,.95)+.12*cover,.73*frost);
	}
	if(white_fire.w>0. && (family==8 || family==2 || family==0 || family==3)){
		float d=distance(wp.xz,white_fire.xy);
		float ash=1.-smoothstep(white_fire.z*.66,white_fire.z,d+patches*1.85+g*.7);
		vec3 coal=vec3(.04,.032,.055)+.09*patches+.048*g;
		base=mix(base,coal,ash*.93);
		if(family==2)base*=1.-ash*.67;
	}
	float luminance=dot(base,vec3(.22,.68,.10));
	base=mix(base,vec3(luminance),.137);
	base=mix(base,vec3(.34,.40,.52),.087);
	if(forbidden && family!=4 && family!=7) {
		float grove=brush(wp.xz*.35+.17*brush(wp.xz*.87));
		float sunbeam=smoothstep(.55,.91,grove+.18*sin(wp.x*.42-wp.z*.96+clock*.08));
		base*=vec3(.81,.855,.94)+vec3(.64,.57,.34)*sunbeam;
		if(family==1 || family==5 || family==2) {
			float pixel=hash(floor(wp*6.));
			base+=vec3(.14,.16,.055)*smoothstep(.68,.96,pixel)*smoothstep(.26,.68,grove);
		}
		if(family==0)base*=vec3(1.3,1.11,1.04);
		if(family==3 && wp.y<3.) {
			vec2 rock=floor(wp.xz*12.);
			float fleck=hash(vec3(rock,11.));
			float lichen=brush(rock*.068)+.17*fleck;
			base*=.93+.16*fleck;
			base=mix(base,base*vec3(.76,1.26,.65),smoothstep(.69,.91,lichen)*.74);
		}
		base=mix(vec3(dot(base,vec3(.26,.60,.14))),base,1.22);
		mist=max(mist,.27*smoothstep(1.,24.,from_focus));
	}
	ALBEDO=base*(1.-mist);
	EMISSION=ALBEDO*vec3(.51,.53,.6);
	if(forbidden && family!=4)EMISSION+=ALBEDO*vec3(.22,.21,.21);
	if(family==1 || family==2 || family==5) EMISSION+=ALBEDO*.062;
	if(family==4) EMISSION=paint*1.34;
	if(family==7) EMISSION=paint*.82;
	if(family==9) EMISSION=paint*.71*(1.-mist);
	EMISSION+=(forbidden ? mix(vec3(.10,.24,.31),vec3(.32,.37,.51),smoothstep(3.,22.,wp.y)) : mix(haze,vec3(.98,.88,.74),smoothstep(4.,31.,wp.y)))*mist;
	// Keep lit paper, petals and windowpanes luminous after sunset.
	if(family!=4){
		ALBEDO*=daylight;
		EMISSION*=daylight;
	}
	if(family==2 && UV.x>.5){
		EMISSION+=paint*(.16+.41*(1.-daylight.r));
	}
	vec3 diff=wp-pulse_at;
	// Preserve material texture under overlapping skill and elemental lights.
	vec3 delta=wp-element_at;
	vec3 radiance=pulse*exp(-dot(diff,diff)*.019)+element_light*exp(-dot(delta,delta)*.035);
	EMISSION+=(vec3(1.)-exp(-radiance*1.24))*(.47+base*.64)*clamp(1.05-base*.91,vec3(.35),vec3(1.));
	if(family==10) {
		vec2 wall=vec2(wp.x+.54*wp.z,wp.y+.17*wp.z+.14*brush(wp.xz*1.7));
		float grit=brush(wall*vec2(3.,5.)+patches*.18);
		float band=fract(wp.y*.63+.16*brush(wall*.91)+grit*.068);
		float crack=abs(brush(wall*vec2(1.65,.32)+grit*.26)-.51);
		ALBEDO*=.61+.76*grit+.43*smoothstep(.87,1.,band);
		EMISSION+=vec3(.094,.076,.086)*grit;
		EMISSION+=vec3(.85,.18,.023)*(1.-smoothstep(.0,.055,crack))*smoothstep(.22,.81,grit);
	}
	if(family==8 && caldera.z>0. && distance(wp.xz,caldera.xy)<caldera.z*1.14){
		lava_bed(wp.xz-caldera.xy,ALBEDO,EMISSION);
	}
	if(family==8 && habitat_scale.x>0.){
		vec2 p=wp.xz;
		vec2 fill=texture(habitat,p*habitat_scale).rg;
		float depth=max(fill.x,fill.y);
		if(depth>.001){
			float cover=smoothstep(0.,.034,depth);
			float shore=1.-smoothstep(.015,.16,depth);
			float grain=brush(p*1.7+clock*.09);
			if(fill.r>fill.g){
				vec2 u=p*vec2(.77,2.2);
				float wave=brush(u+grain+vec2(clock*.39,0.));
				float shine=smoothstep(.63,.84,wave)*smoothstep(.42,.83,grain);
				float foam=shore*(.46+.37*wave)+.17*smoothstep(.88,1.,cos(43.*depth-clock*2.+grain*6.))*shore;
				float d=length(p-hero.xz);
				float rings=smoothstep(.8,1.,cos(d*9.-clock*5.))*(1.-smoothstep(.34,2.,d))*(1.-smoothstep(.1,1.1,abs(wp.y-hero.y)));
				vec3 teal=mix(vec3(.23,.68,.56),vec3(.025,.31,.37),smoothstep(.0,.68,depth));
				teal*=.79+.36*wave+.21*grain;
				teal+=vec3(.65,1.,.92)*(shine*.86+foam*.55+rings*.49);
				ALBEDO=mix(ALBEDO,teal*daylight,cover);
				EMISSION=mix(EMISSION,teal*daylight*.54,cover);
			}else{
				float flow=brush(p*.67+vec2(.31,-.22)*clock+grain*.41);
				float crack=1.-smoothstep(.028,.126,abs(flow-.5));
				float heat=clamp(crack*.79+shore*.55+grain*.29+.1*sin(clock*2.+flow*8.),.0,1.);
				vec3 crust=mix(vec3(.18,.054,.081),vec3(.94,.16,.023),heat);
				ALBEDO=mix(ALBEDO,crust,cover);
				EMISSION=mix(EMISSION,crust*.66+vec3(1.1,.66,.08)*heat*heat,cover);
			}
		}
	}
	if(family==8 && dunes.z>0.){
		vec2 loc=wp.xz-dunes.xy;
		float grit=brush(wp.xz*6.);
		float shore=1.-smoothstep(26.,39.,length(loc*vec2(1.,.58))+grit*4.);
		float cover=shore*dunes.z;
		float swell=sin(loc.y*.36+loc.x*.1+sin(loc.x*.32)*1.9);
		float ripples=sin(loc.y*6.6+loc.x*2.4+3.2*swell+grit*.57);
		float dune=.42+.24*swell+.12*grit+.048*ripples;
		vec3 sand=mix(vec3(.31,.088,.078),vec3(1.,.681,.31),dune);
		if(vortex.z>0.){
			vec2 q=(wp.xz-vortex.xy)/vortex.z;
			float r=length(q);
			float swirl=sin(atan(q.y,q.x+.001)*6.+r*29.+vortex.w*11.+grit);
			sand=mix(sand,vec3(.084,.019,.086)+r*.28+swirl*.11,1.-smoothstep(.1,1.,r));
		}
		if(vitrified.w>0.){
			vec2 q=wp.xz-vitrified.xy;
			float r=length(q);
			float theta=mod(atan(q.y,q.x+.0001)-vitrified.z+TAU,TAU);
			float melt=step(theta,sweep_angle)*vitrified.w*step(r,61.11);
			float heat=0.;
			if(beam_heat>0.){
				vec2 ray=crystal_beam.zw-crystal_beam.xy;
				float t=clamp(dot(q,ray)/max(dot(ray,ray),.001),0.,1.);
				float gap=length(q-t*ray);
				heat=beam_heat*(1.-smoothstep(.08,2.24,gap+grit*.28));
				melt=max(melt,heat);
			}
			for(int i=0;i<3;i++){
				vec2 p=shelter[i].xy-vitrified.xy;
				float along=clamp(dot(q,p)/max(.001,dot(q,q)),0.,1.);
				melt*=step(shelter[i].z,length(q*along-p));
			}
			vec2 uv=wp.xz*.74;
			float coarse=brush(uv);
			float facet=brush(uv*2.6+.52*coarse);
			float spec=.36*(1.-smoothstep(.0,.058,abs(coarse+.24*facet-.53)))+.22*pow(facet,3.);
			vec3 quartz=mix(vec3(.058,.12,.33),vec3(.32,.58,.82),facet*coarse);
			quartz+=vec3(.55,.91,1.)*spec+vec3(.74,.23,.57)*pow(grit,6.);
			sand=mix(sand,quartz,melt*.89);
			float veins=smoothstep(.42,.69,facet+.25*coarse);
			sand+=vec3(.85,.23,.08)*heat*(.18+.81*veins);
		}
		sand*=mix(vec3(1.),vec3(.29,.32,.68),dunes.w);
		ALBEDO=mix(ALBEDO,sand,cover);
		EMISSION=mix(EMISSION,sand*.57,cover);
	}
	if(fault_time>=0. && (family==3 || family==0 || family==8) && wp.y<4.6){
		fault_line(wp.xz,ALBEDO,EMISSION);
	}
}
void light(){
	float a=max(.0,dot(NORMAL,LIGHT));
	float soft=(family==1 || family==2 || family==5) ? .29+.65*a : .07+.93*a;
	DIFFUSE_LIGHT+=ALBEDO*soft*ATTENUATION*vec3(.63,.595,.51);
}
