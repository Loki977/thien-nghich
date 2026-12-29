shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D cast_sheet : source_color, filter_nearest, repeat_disable;
void vertex(){
	UV = (UV * vec2(64.0,88.0) + INSTANCE_CUSTOM.xy) / vec2(textureSize(cast_sheet,0));
}
void fragment(){
	vec4 ink = texture(cast_sheet,UV);
	if (ink.a < 0.5) discard;
	ALBEDO = ink.rgb * COLOR.rgb;
}
