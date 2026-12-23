shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_prepass_alpha, blend_premul_alpha;

uniform sampler2D pose : source_color, filter_nearest, repeat_disable;
uniform float flash=0.;
uniform vec3 guard_rider;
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
	if (ink.a < 0.004) discard;
	if (guard_rider.z < -0.01) {
		vec2 delta = VERTEX.xy - guard_rider.xy * VERTEX.z / guard_rider.z;
		ink *= mix(0.30, 1.0, smoothstep(1.1, 3.0, length(delta * vec2(1.0, 0.68))));
	}
	ALBEDO = mix(ink.rgb,vec3(ink.a),flash);
	ALPHA = ink.a;

	// Only the low part of a camera-facing card can pierce terrain. Slide
	// these fragments along their own view ray to the plane at the feet.
	float fall = max(0.0, 0.32 - offset_view.y * INV_VIEW_MATRIX[1].y);
	float ray_height = max(0.01, -(mat3(INV_VIEW_MATRIX) * VERTEX).y);
	vec4 clip = PROJECTION_MATRIX * vec4(VERTEX * (1.0 - min(fall / ray_height, 0.8)), 1.0);
	DEPTH = (clip.z / clip.w - CLIP_SPACE_FAR) / (1.0 - CLIP_SPACE_FAR);
}
