shader_type spatial;
render_mode specular_disabled, ambient_light_disabled, cull_disabled;
uniform int family;
uniform sampler2D shade_map : filter_linear, repeat_disable;
uniform vec3 hero;
uniform vec3 rider;
uniform vec2 travel;
uniform vec3 gust;
uniform float riding;
uniform vec3 pulse_at;
uniform vec3 pulse;
uniform float clock;
uniform vec4 fault;
uniform vec4 pit;
uniform float fault_time=-1.;
uniform float fault_length=28.6;
uniform float focus_depth;
uniform vec3 haze=vec3(.54,.745,.81);
uniform vec2 shade_scale=vec2(.0125,.0116);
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
	if(family==7){
		float t=fract(clock*(.92+seed*.42)+seed*3.7);
		VERTEX*=.94-.73*t;
		vec3 arc=vec3((seed-.5)*t*1.88,t*(1.-t)*(3.5+seed*5.)-.34,t*2.);
		VERTEX+=(inverse(MODEL_MATRIX)*vec4(arc,0.)).xyz;
	}
	if(family==1 || family==2 || family==5){
		float b=family==1?.23:(family==5?.045:.09);
		float wind=sin(clock*1.53+wp.x*.41+wp.z*.34)+.39*sin(clock*2.96+wp.z*.71+wp.x*.57);
		float strength=(family==2 ? UV.y : 1.);
		vec3 displacement=vec3(b*wind,.14*b*sin(3.12*clock+wp.z),b*wind*.32)*strength;
		if(family==2){
			// All petals on a stem use its root so they stay attached.
			vec2 root=UV2*.125;
			vec2 delta=root-hero.xz;
			float pace=clamp(length(travel),0.,1.);
			vec2 dir=travel/max(.001,length(travel));
			vec2 side=vec2(-dir.y,dir.x);
			float behind=clamp(-dot(delta,dir),0.,3.8);
			vec2 away=delta+dir*behind;
			float thrust=(1.-smoothstep(.14,1.28+.7*riding,length(away)))*(1.-smoothstep(.1,3.8,behind));
			// A bounded curve keeps distant stems finite on GL Compatibility.
			float lateral=2.*smoothstep(-.20,.20,dot(delta,side))-1.;
			vec2 part=mix(normalize(delta+vec2(.001)),side*lateral,pace);
			vec2 surge=root-gust.xy;
			float blade=gust.z*(1.-smoothstep(.12,2.65,length(surge)));
			float force=thrust*(.49+.32*pace+.44*riding)+blade;
			vec2 push=part*thrust*(.5+.38*pace+.47*riding)+normalize(surge+vec2(.001))*blade;
			push+=side*sin(clock*19.+behind*2.5)*(.18*thrust*riding+.19*blade);
			displacement.xz+=strength*push/max(1.,length(push));
			displacement.y-=strength*.54*min(1.,force);
		}
		VERTEX+=(inverse(MODEL_MATRIX)*vec4(displacement,0.)).xyz;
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

void fragment(){
	// Dither only foreground branches over the rider, preserving depth elsewhere.
	if((family==1 || family==5 || family==0) && VERTEX.z>rider.z+.1){
		vec2 rel=VERTEX.xy-rider.xy*VERTEX.z/min(-.01,rider.z);
		float fade=1.-smoothstep(.92,2.8,length(rel*vec2(1.,.74)));
		if(fade>.0 && hash(vec3(floor(FRAGCOORD.xy/2.),1.))<fade*.88)discard;
	}
	if(pit.z>0. && wp.y<pit.w+1.95 && distance(wp.xz,pit.xy)<pit.z) discard;
	float g=hash(floor(wp*18.));
	float patches=hash(floor(wp*4.));
	vec3 base=paint*(.91+g*.072+patches*.068);
	if(family==1 || family==5){
		float fleck=hash(floor(wp*8.));
		float mottling=brush(wp.xz*3.1+wp.y*2.);
		base=paint*(.77+.077*g+.10*patches+.06*fleck+.26*mottling);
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
		grass+=vec3(.059,.049,.022)*smoothstep(.62,.79,medium*.62+fine*.38);
		grass*=.93+fine*.09+g*.05;
		float edge=UV.x-6.55+UV.y*2.6+(medium-.5)*2.9+(fine-.5)*1.3;
		float track=1.-smoothstep(-1.2,.93,edge);
		float verge=1.-smoothstep(.28,2.14,abs(edge+.3));
		vec3 soil=mix(vec3(.63,.394,.277),vec3(.92,.73,.50),.18+.34*broad+.25*medium+.13*fine+.10*g);
		soil*=1.-.10*verge;
		base=mix(grass*(1.-.12*verge),soil,track);
		float cloud=brush(p*.072+vec2(clock*.034,clock*.022));
		base*=mix(vec3(.79,.87,.95),vec3(1.02,1.,.96),smoothstep(.22,.64,cloud));
	}
	if(family==3){
		float grain=hash(floor(wp*vec3(5.,16.,5.)));
		vec2 p=wp.xz;
		float vein=sin(p.y*21.+sin(p.x*4.)+2.*sin(p.y*2.+p.x*1.8));
		base*=.973+.039*vein;
		base*=.95+grain*.09;
	}
	float from_focus=-VERTEX.z-focus_depth;
	float mist=smoothstep(9.,80.,from_focus)*.78;
	if(family==6) mist=max(mist,.14);
	if(family!=4 && family!=6){
		float ao=texture(shade_map,wp.xz*shade_scale).r;
		float visibility=family==8 ? mix(ao,1.,.12) : mix(ao,1.,smoothstep(.3,3.7,wp.y));
		base*=mix(vec3(.38,.48,.72),vec3(1.),visibility);
	}
	float luminance=dot(base,vec3(.22,.68,.10));
	base=mix(base,vec3(luminance),.105);
	base=mix(base,vec3(.31,.45,.50),.045);
	ALBEDO=base*(1.-mist);
	EMISSION=ALBEDO*vec3(.49,.54,.61);
	if(family==1 || family==2 || family==5) EMISSION+=ALBEDO*.095;
	if(family==4) EMISSION=paint*1.34;
	if(family==7) EMISSION=paint*.82;
	EMISSION+=mix(haze,vec3(.98,.88,.74),smoothstep(4.,31.,wp.y))*mist;
	vec3 diff=wp-pulse_at;
	EMISSION+=pulse*exp(-dot(diff,diff)*.036);
	if(fault_time>=0. && (family==3 || family==0 || family==8) && wp.y<4.6){
		fault_line(wp.xz,ALBEDO,EMISSION);
	}
}
void light(){
	float a=max(.0,dot(NORMAL,LIGHT));
	float soft=(family==1 || family==2 || family==5) ? .29+.65*a : .07+.93*a;
	DIFFUSE_LIGHT+=ALBEDO*soft*ATTENUATION*vec3(.70,.635,.53);
}
