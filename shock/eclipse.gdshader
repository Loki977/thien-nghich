shader_type canvas_item;
render_mode unshaded;
uniform float power;
uniform vec2 center;
uniform float reach;
void fragment(){
	vec2 d=(UV*vec2(1440.,810.)-center)/max(reach, .4);
	float r=length(d*vec2(.92,.77));
	float halo=smoothstep(45.,235.,r);
	float edge=smoothstep(160.,760.,r);
	float border=1.-smoothstep(.0,.20,min(UV.y,1.-UV.y));
	vec3 col=mix(vec3(.035,.10,.18),vec3(.008,.011,.047),edge);
	COLOR=vec4(col,clamp((.025+.58*halo+.21*edge+.08*border)*power,0.,.89));
}

