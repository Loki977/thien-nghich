shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
uniform vec4 tint : source_color;
uniform float charge;
void fragment(){
	vec2 p=(UV-.5)*2.48;
	float r=length(p);
	float a=atan(p.y,p.x+.0001);
	float wave=charge*1.19;
	float halo=exp(-abs(r-wave)*21.)*charge;
	float rim=exp(-abs(r-.99)*17.)*(.16+.07*sin(3.*a+TIME));
	float core=exp(-r*4.)*(.19+charge*.62);
	float orbit=pow(max(0.,cos(a*6.-TIME)),12.)*exp(-abs(r-.91)*68.);
	ALBEDO=tint.rgb+vec3(.12);
	ALPHA=clamp(halo*.44+rim*.65+core+.22*orbit,0.,1.);
}
