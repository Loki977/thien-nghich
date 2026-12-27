shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform float clock;
uniform float wind = 1.;
uniform float night;
uniform float density;
uniform vec3 leaf : source_color;
uniform vec3 glow : source_color;
varying float fade;
varying float firefly;
varying float phase;

void vertex(){
	vec4 seed=INSTANCE_CUSTOM;
	float t=clock*(.72+seed.b*.42)+seed.g*37.;
	float f=fract(t*.115+seed.r);
	phase=t;
	firefly=step(seed.a,night*.86);
	float a=sin(t*1.61)+f*3.7+seed.r*6.28;
	vec3 drift=vec3((f-.5)*49.*wind+sin(a)*6.,(1.-f)*53.+3.,cos(a*.83)*8.);
	drift=mix(drift,vec3(12.*sin(t),9.+5.*sin(t*1.4),8.*cos(t*.83)),firefly);
	vec4 pos=MODELVIEW_MATRIX*vec4(drift,1.);
	float span=mix(2.5+seed.g*1.5,7.2,firefly)/8.;
	vec2 side=vec2(cos(a),sin(a));
	vec2 offset=side*VERTEX.x+vec2(-side.y,side.x)*VERTEX.y*mix(.53+.33*sin(t*4.),1.,firefly);
	pos.xy+=offset*span;
	POSITION=PROJECTION_MATRIX*pos;
	fade=density*mix(smoothstep(.0,.14,f)*(1.-smoothstep(.78,1.,f))*(1.-night*.83),.59+.39*sin(t*2.4),firefly);
}
void fragment(){
	vec2 p=(floor(UV*10.)+.5)*.1-.5;
	float l=abs(p.x)+abs(p.y+.16*sin(p.x*5.))*.78;
	float halo=max(0.,1.-length(UV-.5)*2.);
	float spark=step(length(p),.12);
	vec3 pigment=mix(leaf,vec3(1.,.94,.81),.17+.24*step(.0,p.y)+.08*cos(phase));
	ALBEDO=mix(pigment,glow*(1.+1.7*spark),firefly);
	ALPHA=fade*mix((1.-step(.47,l))*.84,max(spark,halo*halo*.55),firefly);
}
