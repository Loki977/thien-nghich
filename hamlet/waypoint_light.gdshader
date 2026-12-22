shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float phase;
uniform float charge;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float t=phase*6.283185;
	float r=length(p);
	float a=atan(p.y,p.x+.0001);
	float light=pow(max(0.,1.-r),2.)*(.85+.15*sin(t*3.));
	float ring=exp(-abs(r-.64-.014*sin(6.*a+t*2.))*66.);
	float crest=pow(max(0.,cos(8.*a-2.*t)),6.);
	float thread=exp(-abs(r-.72)*105.)*smoothstep(.1,.8,cos(12.*a+t));
	ALBEDO=mix(vec3(1.,.53,.12),vec3(.22,.8,1.),smoothstep(.42,.81,r));
	ALPHA=(light+.3*ring*(.4+crest)+.2*thread)*(.8+charge);
}
