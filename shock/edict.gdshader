shader_type canvas_item;
render_mode unshaded;
uniform float gleam;
varying vec4 tint;
void vertex(){ tint=COLOR; }

void fragment(){
	vec2 step_uv=TEXTURE_PIXEL_SIZE*2.6;
	float a=texture(TEXTURE,UV).a;
	float top=texture(TEXTURE,UV-step_uv).a;
	float low=texture(TEXTURE,UV+step_uv).a;
	float outline=max(max(top,low),max(texture(TEXTURE,UV+vec2(-step_uv.x,step_uv.y)).a,texture(TEXTURE,UV+vec2(step_uv.x,-step_uv.y)).a));
	float brush=fract(sin(dot(floor(UV*vec2(2610.,243.)),vec2(12.9,78.23)))*39211.);
	float x=fract(UV.x*4.);
	float y=UV.y;
	vec3 gold=mix(vec3(1.,.97,.73),vec3(1.,.52,.075),smoothstep(.26,.81,y));
	gold+=.18*sin(16.*y+x*4.)+.1*brush;
	gold+=vec3(.85,.7,.44)*exp(-abs(x-gleam+.14*y)*15.);
	gold+=vec3(.65,.44,.27)*(1.-top)-vec3(.11,.31,.2)*(1.-low);
	vec3 pigment=mix(vec3(.26,.061,.009),gold,a);
	COLOR=tint*vec4(pigment,max(a,outline*.96));
}
