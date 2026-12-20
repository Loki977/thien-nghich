shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_prepass_alpha, blend_premul_alpha;

uniform sampler2D pose : source_color, filter_nearest, repeat_disable;
uniform vec2 footprint;
uniform float shade;
varying vec2 offset_view;

void vertex() {
	// Preserve the frame's projected pivot, including the full stride below it.
	offset_view = VERTEX.xy * vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX.xy = offset_view;
}

void fragment() {
	// The transparent SubViewport already contains premultiplied colour.
	vec4 ink = texture(pose, UV) * COLOR;
	vec2 ground = offset_view / (footprint * vec2(1.0, max(INV_VIEW_MATRIX[2].y, 0.2)));
	float shadow = shade * (1.0 - smoothstep(0.02, 1.0, dot(ground,ground))) * (1.0 - ink.a);
	if (ink.a + shadow < 0.004) discard;
	ALBEDO = ink.rgb + vec3(0.035, 0.045, 0.085) * shadow;
	ALPHA = ink.a + shadow;

	// Only the low part of a camera-facing card can pierce terrain. Slide
	// these fragments along their own view ray to the plane at the feet.
	float fall = max(0.0, 0.32 - offset_view.y * INV_VIEW_MATRIX[1].y);
	float ray_height = max(0.01, -(mat3(INV_VIEW_MATRIX) * VERTEX).y);
	vec4 clip = PROJECTION_MATRIX * vec4(VERTEX * (1.0 - min(fall / ray_height, 0.8)), 1.0);
	DEPTH = (clip.z / clip.w - CLIP_SPACE_FAR) / (1.0 - CLIP_SPACE_FAR);
}
