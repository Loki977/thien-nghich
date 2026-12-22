shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 tint : source_color;
uniform float charge;
uniform bool ground;

void fragment() {
	vec2 uv=floor(UV*vec2(96.,72.))/vec2(96.,72.);
	float x=uv.x*2.-1.;
	float t=TIME*1.42;
	float depth=uv.y-.27*x*x;
	float wave=sin(5.*x+t+cos(3.3*x-t))*.18;
	float rays=.5+.5*sin(16.*x+wave*6.+1.8*uv.y);
	float glow=smoothstep(.03,.86,depth+wave*.35+.12*rays);
	float line=abs(depth-.54-.17*wave-.06*sin(3.*x-t*1.6));
	float silk=exp(-27.*line)+.42*exp(-59.*abs(line-.078));
	float phase=fract(uv.y+t*.25+sin(floor(uv.x*36.)*41.));
	float spark=step(.964,phase)*step(.94,sin(floor(uv.x*36.)*3.1+t));
	ALBEDO=mix(tint,vec3(.6,1.,.91),.44)*glow*(.33+rays*.46+charge)
		+vec3(1.,.69,.21)*(.55*silk+spark+pow(uv.y,12.));
	ALPHA=(1.-smoothstep(.64,.99,abs(x)))*smoothstep(.02,.4,uv.y);
	if(ground){
		float r=length(uv*2.-1.);
		float ring=abs(r-.53-.05*sin(t*1.75));
		ALBEDO=mix(tint,vec3(.72,1.,.89),.34);
		ALPHA=(.33+.52*charge)*exp(-3.*r*r)+.39*exp(-54.*ring);
	}
}
