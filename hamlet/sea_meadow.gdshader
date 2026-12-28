shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled;

uniform int layer;
uniform bool city=false;
uniform vec2 plan_size=vec2(640.,400.);
uniform float lift;
uniform float sun_strength;
uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform sampler2D card : repeat_disable, filter_linear_mipmap;
uniform sampler2D shade_map : repeat_disable, filter_linear;
uniform vec2 plane;
uniform vec3 hero;
uniform vec3 rider;
uniform float clock;
uniform float wind=1.;
uniform vec3 daylight=vec3(1.);
uniform vec2 sun_shift;
uniform float focus_depth;
uniform int season;
varying vec3 pos;
varying vec3 tint;
varying float variant;

varying vec3 wash;

// Sample broad lighting per vertex so dense overlapping grass only samples its blade atlas.
vec3 sunlight(vec2 p){
	vec2 q=p*plane;
	vec2 uv=q/plan_size;
	float cloud=textureLod(paper,p*.006-vec2(.0031,.0012)*clock,0.).r;
	float sun=smoothstep(.28,.69,cloud);
	if(city && layer<2){
		float pool=textureLod(shade_map,uv,0.).a;
		float flecks=textureLod(paper,p*.18+.008*wind*sin(p*.6+clock),0.).r;
		sun+=pool*(.61+smoothstep(.33,.74,flecks))*1.51*sun_strength*(.34+.66*sun);
	}
	float shadow=0.;
	if(layer<2){
		vec3 contact=textureLod(shade_map,uv,0.).rgb;
		float spot=textureLod(paper,p*.16+wind*.009*sin(clock*1.8+p*.47),0.).r;
		float canopy=textureLod(shade_map,uv-sun_shift,0.).g;
		shadow=max(contact.r, max(contact.b,canopy*(1.-.84*smoothstep(.57,.81,spot))));
		shadow=max(shadow,.69*contact.g);
		shadow=max(shadow,.66*(1.-smoothstep(.12,.93,length((p-hero.xz)*vec2(1.,1.7)))));
	}

	return mix(vec3(.73,.88,1.04),vec3(1.21,1.18,1.06),sun)*mix(vec3(1.),vec3(.35,.53,.69),shadow);
}
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	tint=COLOR.rgb;
	if(layer!=0)wash=sunlight(pos.xz);
	if(layer==1 || layer==2){
		vec3 base=MODEL_MATRIX[3].xyz;
		variant=floor(4.*fract(dot(base.xz,vec2(1.72,2.61))));
		float phase=dot(base.xz,vec2(.44,.21))-clock*2.2;
		float gust=.48+.42*sin(phase*.48)+.12*sin(phase*1.6);
		float top=1.-UV.y;
		vec3 move=vec3(1.,-.12,.38)*wind*gust*(.105+.049*sin(phase*2.1))*top*top;
		if(layer==2){
			move*=1.55;
		}else{
			vec2 away=base.xz-hero.xz;
			float push=(1.-smoothstep(.19,1.58,length(away)))*(1.-smoothstep(1.,17.,lift));
			move.xz+=away*.68*push*top;
			VERTEX.y-=top*push*.79;
		}
		VERTEX+=(inverse(MODEL_MATRIX)*vec4(move,0.)).xyz;
	}
}
void fragment(){
	vec2 p=pos.xz;
	vec3 base=tint;
	if(layer==1 || layer==2){
		vec4 leaf=texture(card,vec2((variant+UV.x)*.25,UV.y));
		if(leaf.a<.45)discard;
		base*=leaf.r*1.58;
		base+=vec3(.135,.152,.073)*pow(1.-UV.y,2.);
	}
	if(layer>=2){
		vec2 rel=VERTEX.xy-rider.xy*VERTEX.z/min(-.01,rider.z);
		float veil=1.-smoothstep(1.45,3.25,length(rel*vec2(1.,.78)));
		if(VERTEX.z>rider.z-.68 && fract(dot(floor(FRAGCOORD.xy),vec2(.53,.32)))<veil)discard;
	}
	if(layer==3){
		vec3 n=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
		float bark=texture(paper,vec2(p.x+p.y*.42,pos.y*.12)*.55).r;
		base*=.64+.52*bark+.56*max(0.,n.x*.84+n.z*.44);
		base=mix(base,vec3(.23,.31,.12),.58*(1.-smoothstep(.1,1.1,pos.y+.56*bark)));
	}
	if(layer==0){
		float mottle=texture(paper,p*.062).r;
		float grit=texture(paper,p*.37).r;
		float speck=texture(paper,p*1.32).r;
		float edge=UV.x+(mottle-.5)*7.+(grit-.5)*3.6+(speck-.5)*1.8;
		float road=(1.-smoothstep(4.5,8.8,edge))*smoothstep(2.,6.,UV.y);
		vec3 dirt=mix(vec3(.48,.312,.235),vec3(.68,.49,.362),mottle);
		dirt+=.086*(grit-.5)+.085*(speck-.5)+.1*smoothstep(.78,.9,speck);
		if(city){
			vec2 q=p*plane;
			float district=smoothstep(593.,613.,max(q.x,q.y+236.));
			vec2 tiles=p*(district>.5 ? vec2(.68,1.12) : vec2(.87,1.54));
			tiles.x+=.5*mod(floor(tiles.y),2.);
			vec2 seam=abs(fract(tiles)-.5);
			float gap=smoothstep(.433,.5,max(seam.x,seam.y));
			float worn=texture(paper,floor(tiles)*.132).r;
			vec3 stone=mix(vec3(.37,.385,.373),vec3(.75,.70,.58),worn*.7+grit*.3);
			stone*=1.-.34*gap;
			float court=1.-smoothstep(.94,1.,max(abs(q.x-320.)/45.,abs(q.y-189.)/35.));
			float d=length((q-vec2(320.,209.))/vec2(1.,.58));
			float ring=min(abs(d-17.),abs(d-14.));
			vec2 local=(q-vec2(320.,209.))/vec2(1.,.58);
			float theta=atan(local.y,local.x+.0001);
			float petal=abs(d-(7.2+4.2*cos(theta*8.)));
			float petal2=abs(d-(6.8+3.9*sin(theta*8.)));
			float ticks=step(14.,d)*step(d,17.)*(1.-smoothstep(.06,.19,abs(sin(theta*12.))));
			float inlay=max(ticks,1.-smoothstep(.16,.42,min(ring,min(petal,petal2))));
			stone=mix(stone,vec3(.16,.31,.32),.58*(1.-smoothstep(16.8,17.,d)));
			stone=mix(stone,vec3(.87,.69,.36),inlay*.94);
			road=max(road,court);
			dirt=mix(dirt,stone,max(court,1.-smoothstep(4.,7.,edge)));
			// The same distance field rounds the kerb through forks and gate openings.
			float verge=UV.x+.42*(grit-.5)+.22*(speck-.5);
			float bevel=smoothstep(.37,.45,max(seam.x,seam.y))*(1.-gap);
			vec3 slab=mix(vec3(.40,.50,.53),vec3(.77,.76,.66),worn*.77+grit*.23);
			slab+=.105*bevel-.20*gap+.08*(speck-.5);
			vec3 kerb=vec3(.26,.365,.385)+.18*worn-.13*gap;
			kerb=mix(kerb,vec3(.82,.75,.55),1.-smoothstep(.04,.17,abs(verge-5.57)));
			slab=mix(slab,kerb,smoothstep(5.08,5.34,verge));
			float avenue=district*smoothstep(1.,4.,UV.y);
			dirt=mix(dirt,slab,avenue);
			road=mix(road,1.-smoothstep(6.56,7.17,verge),avenue);
		}
		vec3 greens=mix(vec3(.12,.39,.31),vec3(.69,.84,.40),smoothstep(.28,.80,mottle*.67+grit*.33));
		base=mix(mix(tint,greens,.32)*(.59+.37*grit+.3*mottle+.17*speck),dirt,road);
	}
	if(season==3)base=mix(base,vec3(.8,.85,.89),.44);
	base*=layer==0 ? sunlight(p) : wash;
	float fog=smoothstep(focus_depth+6.,focus_depth+30.,-VERTEX.z);
	ALBEDO=mix(base,vec3(.61,.81,.84),fog*.26)*daylight;
	EMISSION=ALBEDO*vec3(.58,.66,.74);
}
void light(){
	DIFFUSE_LIGHT+=ALBEDO*LIGHT_COLOR*.134*ATTENUATION;
}
