shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D cast_sheet : source_color, filter_nearest, repeat_disable;
void vertex(){
	UV = (UV + INSTANCE_CUSTOM.xy) / vec2(32.0,24.0);
}
void fragment(){
	vec4 ink = texture(cast_sheet,UV);
	if (ink.a < 0.5) discard;
	ALBEDO = ink.rgb * COLOR.rgb;
}
