shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform sampler2D silhouette : filter_nearest, repeat_disable;
uniform vec4 actor_rect = vec4(128.,168.,256.,224.);
uniform vec2 feet;
uniform float pixels;
uniform float seconds;
varying flat vec4 ink;
const vec3 ICE=vec3(.51,1.,1.);
const vec3 SUN=vec3(1.,.68,.18);
const vec3 EMBER=vec3(1.,.175,.022);
const vec3 JADE=vec3(.04,.83,.87);
const vec3 ROSE=vec3(1.,.057,.33);
const vec3 ORCHID=vec3(.38,.25,1.);

void vertex(){ink=COLOR;}
float fog(vec2 uv){return texture(field,uv).r;}
float silk(float x){return pow(.5+.5*sin(x),6.);}
float soft(float x,float k){return exp(-abs(x)*k);}
float hair(float x,float k){return 1.-smoothstep(k,k+max(.003,fwidth(x)*.83),abs(x));}

// The paintings supply edge density and negative space only. From those
// masks grow sheets of fractured crystal with moving channels of light.
vec4 spirit(vec4 m,vec2 p,int kind,float form,float t,float vap,float dust){
	float w=length(p);
	float a=m.a;
	float l=dot(m.rgb,vec3(.30,.54,.16));
	float surface=l*a;
	float bevel=clamp(length(vec2(dFdx(surface),dFdy(surface)))*2.7,0.,1.);
	float cut=clamp(length(vec2(dFdx(a),dFdy(a)))*2.4,0.,1.);
	float motes=vap*.4+dust*.6;
	float threshold=(1.-form)*.87;
	float build=smoothstep(threshold,threshold+.14,motes);
	float rim=soft(motes-threshold-.04,18.);
	vec2 facet=mat2(vec2(.72,.52),vec2(-.39,1.))*p;
	vec2 tile=abs(fract(facet*vec2(9.,6.)+.18*vap)-.5);
	float crystal=hair(tile.x+tile.y-.5,.009);
	float glow=silk(27.*p.y+vap*10.-t*6.);
	float white=pow(l,4.);
	vec3 cold=kind==1?vec3(1.,.26,.04):EMBER;
	vec3 hot=SUN;
	if(kind==2){
		cold=m.rgb*.84+vec3(.035,.055,.09);
		hot=mix(cold,vec3(.95,1.,1.),.61);
	}
	if(kind==3){cold=vec3(1.,.37,.01);hot=vec3(1.,.82,.26);}
	if(kind==4){cold=ROSE;hot=vec3(1.,.48,.70);}
	if(kind==5 || kind==6){cold=vec3(.015,.53,.82);hot=ICE;}
	if(kind==7){cold=ORCHID;hot=vec3(.6,.88,1.);}
	if(kind==8){cold=vec3(.85,.42,.06);hot=vec3(1.,.83,.42);}
	float dense=(.18+.69*motes)*(.28+.57*l);
	float strength=bevel*.36+cut*.28+white*a*.41;
	vec3 tint=cold*(dense+.22*glow)*a+hot*strength;
	tint+=a*(rim+.31*glow*glow)*hot;
	if(kind==1){
		// Glowing eyes and the outline of the fangs survive as the mane disperses.
		float eyes=length((abs(p-vec2(.017,-.079))-vec2(.11,0.))*vec2(1.,2.));
		float face=1.-smoothstep(.18,.40,w);
		float lines=smoothstep(.18,.93,l);
		vec3 fire=vec3(1.,.36,.04)*(.31+.58*motes)*lines+vec3(1.,.87,.37)*white;
		tint=mix(tint*.75,(fire+SUN*bevel*.27)*a,face);
		tint+=vec3(1.,.84,.46)*soft(eyes,41.)*a;
		build*=mix(1.,smoothstep(.23,.61,motes),smoothstep(.23,.52,w));
	}
	if(kind==2 || kind==3){
		tint+=hot*crystal*a*(.08+.41*glow);
		tint+=vec3(.26,.18,.09)*bevel*l;
	}
	if(kind==4){
		tint=ROSE*(.28+dense*.56)*a+hot*(bevel*.38+cut*.58+white*.68*a)+vec3(.27,.16,.18)*glow*a;
	}
	if(kind>=5 && kind<=7){
		tint=tint*.64+hot*a*(.14+.42*soft(p.x,33.))+vec3(.39,.26,.06)*a*(1.-m.b);
	}
	if(kind==8)tint=(hot*white*.48+cold*.25)*a+hot*(cut+bevel)*.12;
	if(kind==9)tint=(EMBER*.62+SUN*white+EMBER*glow)*a*smoothstep(.16,.66,vap);
	// No opaque ink in a conjuration. Premultiplication allows highlights
	// to add energy without painting a solid sprite over the landscape.
	float opacity=kind==4?.42:(kind==1?.58:.31);
	return vec4(tint,opacity*a)*build;
}

vec4 sky(vec2 p,float t,float stage,bool dark){
	float r=length(p);
	vec2 d=p/max(r,.001);
	float twist=fog(p*.74+.19*t);
	float flare=fog(d*.40+vec2(.12*t,.035*t)+.16*twist);
	float plume=fog(d*1.28-r*.38+.26*twist-.11*t);
	float fingers=fog(d*3.4+twist*.18-r*.73+.28*t);
	float ray=pow(.47*plume+.31*fingers+.22*flare,3.0);
	float band=.392+.044*(flare-.5)+.033*(plume-.5);
	float edge=r-band;
	float burst=soft(edge,8.)*(ray*5.+.24)+ray*soft(edge,3.);
	vec3 tint=(dark?vec3(.45,.24,1.):EMBER)*burst;
	tint+=SUN*(soft(edge,33.)*.92+burst*.46)+vec3(1.,.88,.65)*soft(edge,114.);
	float mask=1.-smoothstep(.379,.392,r);
	float plasma=fog(1.37*p-.059*t+.27*twist);
	tint+=mask*mix(EMBER,vec3(1.,.91,.46),plasma*1.23)*1.32;
	float opacity=mask;
	if(dark){
		float occult=length(p-vec2((1.-stage)*.84,.016));
		float shadow=1.-smoothstep(.385,.397,occult);
		tint=mix(tint,vec3(.009,.004,.036)+vec3(.071,.022,.18)*plasma*pow(min(1.,occult*2.5),6.),shadow);
		opacity=max(opacity,shadow);
	}
	return vec4(tint,opacity)*(1.-smoothstep(.72,1.,r));
}

vec4 funnel(vec2 p,float t){
	float h=.5-.5*p.y;
	float radius=.13+.82*h*h+.06*sin(h*8.+t*5.);
	float x=(p.x+.055*sin(t*5.+h*7.))/radius;
	float bend=sqrt(max(0.,1.-x*x));
	float a=asin(clamp(x,-1.,1.));
	float v=h+.063*a-.071*bend;
	float n=fog(vec2(.12*a-t*.54,2.*v-.61*t));
	float fine=fog(vec2(.31*a-t,5.*v-.55*t)+n*.14);
	float streak=silk(v*94.-t*16.+fine*5.+n*2.);
	float haze=smoothstep(.13,.73,n*fine+.36*n);
	float width=1.-smoothstep(.61,1.22,abs(x));
	float fringe=soft(abs(x)-.9,9.);
	float fade=smoothstep(.0,.1,h)*(1.-smoothstep(.71,1.,h))*smoothstep(.0,.05,1.-abs(p.x));
	vec3 color=JADE*(.12*width+haze*width+.38*fringe)+ICE*streak*(.26+.48*haze)*(width+.38*fringe);
	return vec4(color,.24*width)*fade;
}

vec4 crescent(vec2 p,float t){
	float y=p.y;
	float h=1.-y*y;
	float x=.68-.61*y*y-p.x;
	float n=fog(vec2(x*.39-t*.9,y*.86));
	float w=fog(vec2(x*.69-t*1.6,y*3.+.33*n));
	float stream=silk(y*92.+n*6.-t*6.);
	float edge=x+.017*(n-.5);
	float blade=smoothstep(-.026,.01,edge)*(1.-smoothstep(.02,.34,edge/max(.02,h)));
	float core=soft(edge,38.)+hair(edge-.046*h,.012);
	float tail=smoothstep(-.05,.17,x)*(1.-smoothstep(.1,1.57,x))*(w*.57+.38*stream);
	vec3 tint=SUN*(blade+.51*tail)+vec3(1.,.94,.75)*(core+.49*blade)+JADE*tail*.68;
	return vec4(tint,.48*blade)*smoothstep(.0,.17,h)*smoothstep(0.,.19,p.x+1.);
}

vec4 shell(vec2 p,float t,float flash){
	float r=length(p);
	float z=sqrt(max(.0,1.-r*r));
	vec2 uv=p*(1.-z*.4);
	float n=fog(.87*uv+vec2(.19*t,-.08*t));
	float silkline=silk(uv.y*32.+8.*n-6.*t);
	float volume=(.065+silkline*.13+n*.12)*smoothstep(.37,1.,r)*(1.-smoothstep(.95,1.,r));
	float light=soft(r-.92,19.)*(.22+n*.61+flash)+hair(r-.923,.006)*.62;
	return vec4(JADE*volume+ICE*light,volume)*smoothstep(0.,.07,1.-r);
}

vec4 mist(vec2 p,float t,float age){
	float n=fog(.48*p-.062*t);
	float w=fog(.79*p+.33*n+.125*t);
	float haze=fog(p*2.+.29*w);
	float d=length(p)+.43*(n-.5);
	float smoke=smoothstep(.08,.76,w*haze+n*.51)*(1.-smoothstep(.42,.93,d));
	float bloom=soft(d-.32-age*.45,13.)*(1.-age)*w;
	return vec4(ROSE*smoke+vec3(1.,.54,.72)*bloom,.63*smoke)*smoothstep(0.,.21,1.-length(p));
}

vec4 rift(vec2 p,float t,float pulse){
	float breadth=1.-p.x*p.x;
	float n=fog(vec2(p.x*.89,.18*t));
	float base=p.y+(n-.5)*.45;
	float w=fog(vec2(2.1*p.x,base-.42*t));
	float y=abs(base+.21*(w-.5));
	float cut=y-breadth*(.12+.23*n)*pulse;
	float dark=1.-smoothstep(-.015,.016,cut);
	float lava=soft(cut,9.)+hair(cut,.01)*.55;
	vec3 light=EMBER*(lava+.75*w*soft(cut,4.))+SUN*soft(cut,41.)+ORCHID*dark*w*.26;
	return vec4(light,dark*.97)*smoothstep(.0,.28,breadth)*smoothstep(.0,.25,1.-abs(p.y));
}

#include "res://shock/fireball.gdshaderinc"
#include "res://shock/water.gdshaderinc"

void fragment(){
	// One draw list preserves front/back order. A zero green channel selects
	// the procedural brush; blue encodes its own formation/decay parameter.
	int kind=int(round(ink.r*255.));
	vec4 out_color;
	vec2 p=UV*2.-1.;
	if(ink.g<.001 && kind==28){
		out_color=water_drop(UV,seconds,ink.b)*ink.a;
	}else if(ink.g<.001 && kind==29){
		out_color=water_spine(UV,seconds)*ink.a;
	}else if(ink.g<.001 && kind==30){
		out_color=water_ripple(p,ink.b,seconds)*ink.a;
	}else if(ink.g<.001 && kind==31){
		out_color=water_crown(p,ink.b,seconds)*ink.a;
	}else if(ink.g<.001 && kind>=25 && kind<=27){
		out_color=fire_blast(UV,ink.b,kind-25)*ink.a;
	}else if(ink.g<.001 && kind>=19 && kind<=24){
		out_color=fire_orb(UV,seconds,ink.b,kind)*ink.a;
	}else if(ink.g>0.001 || kind>18 || kind==0){
		out_color=vec4(COLOR.rgb*COLOR.a,COLOR.a);
	}else{
		float stage=ink.b;
		if(kind<=9){
			float vap=fog(UV*.69+vec2(.08*seconds,-.19*seconds));
			float dust=fog(UV*1.83+vec2(.21*vap,.29*seconds));
			vec2 at=UV+vec2(vap-.5,dust-.5)*((1.-stage)*.17+.009);
			if(kind==1){
				at-=p*.5*max(0.,length(p)*.5-.16)*.19*(vap-.36);
				at.y-=max(0.,at.y-.54)*.10*(.5+.5*sin(seconds*22.));
			}
			if(kind==9)at.x+=(vap-.5)*.24*(1.-at.y);
			out_color=spirit(texture(TEXTURE,at),p*.5,kind,stage,seconds,vap,dust);
		}
		else if(kind==10 || kind==11)out_color=sky(p,seconds,stage,kind==11);
		else if(kind==12)out_color=funnel(p,seconds);
		else if(kind==13)out_color=crescent(p,seconds);
		else if(kind==14)out_color=shell(p,seconds,stage);
		else if(kind==15)out_color=mist(p,seconds,stage);
		else if(kind==16)out_color=rift(p,seconds,stage);
		else if(kind==17){
			float v=smoothstep(.09,1.27,length(p));
			out_color=vec4(vec3(.012,.018,.063),.61+.34*v);
		}else{
			vec4 m=texture(TEXTURE,UV);
			out_color=vec4(vec3(.046,.016,.031),1.)*m.a;
		}
		if(kind==6 || kind==8){
			vec2 at=((SCREEN_UV*vec2(1440.,810.)-feet)/max(pixels,.01)+actor_rect.xy)/actor_rect.zw;
			if(all(greaterThanEqual(at,vec2(0.))) && all(lessThanEqual(at,vec2(1.))))out_color*=1.-texture(silhouette,at).a;
		}
		out_color*=ink.a;
	}
	COLOR=out_color;
}
