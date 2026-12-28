shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D atlas: source_color, filter_linear, repeat_disable;
uniform float angle;
void vertex(){
	vec2 q = VERTEX.xy * vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX.xy=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)))*q;
}
void fragment(){
	vec2 resolution=vec2(462.,308.);
	vec4 c=texture(atlas,(floor(UV*resolution)+.5)/resolution);
	if(c.a<.08)discard;
	ALBEDO=floor(c.rgb*22.+.5)/22.*1.7;
	ALPHA=smoothstep(.07,.8,c.a)*COLOR.a;
}
