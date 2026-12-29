shader_type canvas_item;
render_mode blend_add, unshaded;

uniform sampler2D grain : repeat_enable, filter_linear;
uniform float phase;
uniform vec2 hero;
varying vec2 screen_point;

void vertex() {
	screen_point = VERTEX;
}

// U spans disjoint pairs of units so every particle in a cast shares one draw.
void fragment() {
	float kind = floor(UV.x * 0.5);
	vec2 p = vec2(UV.x - 2.0 * kind, UV.y) * 2.0 - 1.0;
	float mask;
	if (kind < 0.5) {
		float r = max(0.0, 1.0 - dot(p, p));
		mask = r * r * r * r;
	} else if (kind < 1.5) {
		vec2 q = abs(p);
		float tip = max(0.0, 1.0 - max(q.x,q.y));
		mask = pow(tip, 2.0) * (0.4 + 0.6 * exp(-44.0 * min(q.x, q.y)));
	} else {
		vec2 uv = p * vec2(0.52, 0.31) - vec2(phase * 0.21, phase * 0.039);
		float n = texture(grain, uv).r * 0.72 + texture(grain, uv * 2.6 + phase * 0.08).r * 0.28;
		float falloff = max(0.0, 1.0 - p.x * p.x);
		float eddy = sin(5.8 * p.x - phase * 3.3) * 0.1 + (n - 0.5) * 0.52;
		float edge = abs(p.y - eddy * falloff);
		float wake = (0.5 + 0.32 * p.x) * falloff;
		float torn = wake * (n * 1.8 + 0.08) - edge;
		float dissolve = (1.0 - COLOR.a) * 0.29;
		mask = smoothstep(dissolve, dissolve + 0.18, torn) * (0.22 + n * 0.62);
		mask += smoothstep(0.0, 0.13, 0.13 - edge) * wake * 0.73;
	}
	// Leave the face and silhouette readable even when a buff and a shield overlap.
	float distance_to_hero = length((screen_point - hero) / vec2(21.0, 39.0));
	float visibility = mix(0.13, 1.0, smoothstep(0.5, 1.4, distance_to_hero));
	COLOR.a *= mask * visibility;
}
