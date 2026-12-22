shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

void fragment(){
	vec2 p=(floor(UV*vec2(112.,136.))/vec2(112.,136.)-.5)*vec2(2.,2.44);
	p.y+=.33;
	float r=length(p);
	float a=atan(p.y,p.x+.0001);
	float t=TIME*.53;
	float glow=exp(-6.*r*r);
	float ring=exp(-120.*abs(r-.56))*.64+exp(-90.*abs(r-.62))*.38;
	float leaf=abs(r-.65-.18*cos(a*8.-t));
	float leaves=exp(-85.*leaf)*smoothstep(.48,.78,r);
	float seed=floor((p.x+1.)*9.);
	float phase=fract(TIME*.27+seed*2.618);
	vec2 mote=vec2(fract((p.x+1.)*9.)-.5,(p.y-1.42+phase*2.15)*6.);
	float sparks=(1.-smoothstep(.0,.21,length(mote)))*sin(phase*3.14159);
	ALBEDO=vec3(.22,.93,.54)*(leaves+.23*glow)+vec3(1.,.77,.27)*(ring+sparks);
	ALPHA=.68+.16*sin(t*3.);
}
