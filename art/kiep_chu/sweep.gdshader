shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform float clock;
uniform vec3 hero;
varying vec4 data;

void vertex(){
	data=INSTANCE_CUSTOM;
}

float hash(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

float mist(vec2 p){
	vec2 k=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),
		mix(hash(k+vec2(0,1)),hash(k+1.),f.x),f.y);
}

void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=data.y;
	float t=clock+data.w*7.13;
	vec3 violet=vec3(.46,.018,1.);
	vec3 scarlet=vec3(1.,.008,.095);
	vec3 core=vec3(1.,.79,.93);
	vec3 color;
	float alpha;
	if(data.x<.5 || abs(data.x-2.)<.5){
		float theta=atan(p.y,p.x+.00001);
		float twirl=theta*4.+r*10.-t*12.;
		float ring=abs(r-.54-.05*sin(twirl));
		float arc=exp(-ring*38.)*smoothstep(-.5,.4,sin(twirl*.5));
		float rays=pow(abs(cos(theta*5.+t*2.)),10.)*exp(-3.8*r);
		float light=exp(-r*r*20.);
		color=mix(violet,scarlet,clamp(light*1.5+.22+sin(twirl)*.24,0.,1.));
		color+=core*(light*1.65+rays*2.4+arc*.76);
		alpha=(1.-smoothstep(.04,1.,r))*.83+light+arc+rays;
	}else if(data.x<1.5){
		float flow=UV.y*a*5.-t*16.;
		float twist=flow*.64+sin(1.8*flow)*.24;
		float q=abs(p.x+.023*sin(flow*2.));
		float helix=exp(-abs(p.x-.51*sin(twist))*31.);
		helix+=exp(-abs(p.x+.38*sin(twist+.8))*42.)*.77;
		float filament=exp(-q*q*155.);
		float halo=exp(-q*q*4.6);
		color=mix(violet,scarlet,exp(-q*q*13.));
		color+=vec3(.69,.25,.8)*helix+core*filament*(1.1+.25*sin(flow));
		alpha=halo*.83+filament+.55*helix;
	}else if(data.x<3.5){
		// Hot ejecta on diverging ballistic arcs, with a brief afterimage.
		float sparks=0.;
		for(int i=0;i<9;i++){
			float n=float(i)+data.w*11.;
			float u=fract(a*2.7+n*.618);
			float side=sin(n*71.3);
			vec2 pos=vec2(u*side,.32-(2.3+.74*cos(n))*u+2.65*u*u);
			vec2 d=p-pos;
			d.x-=d.y*side*.38;
			sparks+=exp(-dot(d*d,vec2(3000.,450.)))*(1.-u);
		}
		color=vec3(1.,.38,.14)+core*sparks;
		alpha=sparks*2.;
	}else{
		vec2 q=p*2.3+vec2(t*.16,data.w*15.+a*1.2);
		float cloud=mist(q+mist(q*1.7))*.74+.26*mist(q*3.7);
		color=mix(vec3(.18,.09,.135),vec3(.85,.72,.74),cloud*.67+a*.27);
		alpha=smoothstep(.045,.58,cloud*(1.-r*r))*.72;
	}
	vec2 dist=VERTEX.xy-hero.xy*VERTEX.z/min(-.01,hero.z);
	float clear=mix(.32,1.,smoothstep(.72,2.25,length(dist*vec2(1.,.66))));
	ALBEDO=color;
	ALPHA=clamp(alpha,0.,1.)*data.z*clear;
}
