shader_type canvas_item;
render_mode unshaded;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float seconds;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	float x=UV.x*2.-1.;
	float h=1.-UV.y;
	float seed=tint.r*14.38;
	float t=seconds*1.45+seed;
	float a=texture(field,vec2(.3*x+.11*t,.52*h-.81*t)).r;
	float b=texture(field,vec2(.54*x+.23*a,.88*h-1.54*t)).r;
	x+=h*(.42*sin(5.*h+4.*t)+.71*(a-.5));
	float cone=1.-abs(x)*1.21-h*1.01;
	float flame=cone+(a*.62+b*.38-.51)*(.48+1.1*h);
	float d=smoothstep(-.07,.19,flame)*smoothstep(0.,.14,h)*(1.-smoothstep(.74,.99,h));
	vec3 col=mix(vec3(1.,.055,.005),vec3(1.,.56,.025),smoothstep(.0,.53,flame));
	col=mix(col,vec3(1.,.97,.67),smoothstep(.47,.85,flame));
	COLOR=vec4(col,d*tint.a);
}
