shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, filter_linear;
void fragment(){
	vec2 uv=SCREEN_UV;
	vec2 d=SCREEN_PIXEL_SIZE*(1.25+2.*smoothstep(.32,.51,abs(uv.y-.5)));
	vec3 c=texture(screen,uv).rgb;
	vec3 halo=(texture(screen,uv+d).rgb+texture(screen,uv-d).rgb+
		texture(screen,uv+vec2(d.x,-d.y)).rgb+texture(screen,uv+vec2(-d.x,d.y)).rgb)*.25;
	c=mix(c,halo,.52*smoothstep(.32,.53,abs(uv.y-.5)));
	COLOR=vec4(c+.19*max(halo-.64,vec3(0.)),1.);
}
