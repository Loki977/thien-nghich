shader_type canvas_item;
render_mode unshaded;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float seconds;
uniform float eclipse;
uniform float storm;
uniform vec2 center;
uniform vec2 caster;
uniform float lightning;
uniform float pupil;
uniform float flare;

float mass(vec2 p){
	return texture(field,p).r*.63+texture(field,p*2.21+.31).r*.26+texture(field,p*5.27).r*.11;
}
void fragment(){
	vec2 px=UV*vec2(1440.,810.);
	vec2 v=px-center;
	float t=seconds;
	float edge=length((px-caster)*vec2(.95,1.36));
	float shade=(.035+.32*smoothstep(34.,630.,edge))*eclipse+(.05+.145*smoothstep(65.,289.,edge))*storm;
	vec3 tint=mix(vec3(.008,.017,.09),vec3(.064,.038,.14),UV.y);
	tint+=lightning*vec3(.14,.22,.42);
	float alpha=clamp(shade,0.,.78);
	if(storm>.001 && px.y<323. && abs(v.x)<360.){
		// Rolling thunderheads. Two independently advected banks self-shadow
		// against the colder, far side of the clouds.
		vec2 air=v/vec2(1260.,970.);
		air.x*=.82+.15*storm;
		air.y+=.03*sin(UV.x*5.+t*.49);
		vec2 p=air+vec2(.018*t,.003*t);
		float front=mass(p+vec2(.0,-.018*t));
		float high=mass(air*1.31+vec2(-.023*t,.16+.005*t)+front*.048);
		float layer=front*.61+high*.39;
		float shelf=175.+(layer-.52)*222.;
		float cloud_radius=length(vec2(v.x/360.,(v.y-9.)/169.));
		float boundary=cloud_radius+(layer-.52)*.32;
		float cover=(1.-smoothstep(.72,1.09,boundary))*(1.-smoothstep(305.,360.,abs(v.x)))*storm;
		float ridge=pow(max(0.,1.-abs(layer-.51)*3.3),4.);
		float flash=lightning*(.37+.63*smoothstep(.32,.75,high));
		vec3 clouds=mix(vec3(.01,.012,.046),vec3(.17,.215,.35),smoothstep(.25,.76,front)*high);
		clouds+=vec3(.07,.10,.17)*ridge*(.28+high);
		clouds+=vec3(.2,.34,.52)*flash*(.5+ridge);
		clouds+=vec3(.13,.11,.23)*smoothstep(.31,.74,high)*(1.-smoothstep(.24,.48,front));
		clouds+=vec3(.25,.34,.54)*pow(max(0.,1.-abs(px.y-shelf+35.)/104.),3.)*.48;
		tint=mix(tint,clouds,cover);
		alpha=mix(alpha,.993,cover);
	}
	if(pupil>.001){
		// Spiral in a tilted plane. The outer cloud filaments trail the
		// bright inner accretion ring at a slower angular speed.
		vec2 q=v/vec2(187.,59.)/(.24+.76*pupil);
		float r=length(q);
		if(r<1.65){
			float phi=atan(q.y,q.x+.00001);
			float twist=3.45*t-r*7.4+2.23/(r+.34);
			float c=cos(twist),s=sin(twist);
			vec2 spun=mat2(vec2(c,s),vec2(-s,c))*q;
			float mist=mass(spun*.22+.21+vec2(t*.014,0.));
			float bands=sin(5.*phi-12.*r-5.4*t+mist*5.);
			float thread=pow(max(0.,.5+.5*cos(4.*phi-10.*r-7.6*t+mist*4.)),5.);
			float f=r+.23*(mist-.5)+.043*bands;
			float cover=(1.-smoothstep(.67,1.45,f))*pupil;
			float cloud=smoothstep(.25,.75,mist+bands*.095);
			vec3 disk=mix(vec3(.008,.011,.058),vec3(.25,.32,.67),cloud*(1.-smoothstep(.35,1.37,f)));
			disk+=vec3(.20,.75,.98)*thread*cloud;
			disk+=vec3(.38,.91,1.)*exp(-abs(f-.48)*8.8)*(.43+cloud);
			disk+=vec3(.97,.68,.26)*exp(-abs(r-.32+.04*bands)*18.);
			disk+=vec3(1.,.96,.85)*exp(-abs(r-.25+.012*bands)*56.);
			disk=mix(vec3(.008,.005,.031),disk,smoothstep(.12,.28,r));
			disk+=vec3(.59,.85,1.)*exp(-abs(r-.2)*32.);
			disk+=vec3(1.1,.88,.67)*flare*exp(-r*3.25);
			tint=mix(tint,disk,cover);
			alpha=mix(alpha,1.,cover);
		}
	}
	COLOR=vec4(tint,alpha);
}
