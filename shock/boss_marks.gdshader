shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

// Reuse the soil triangles and depth test. Map coordinates are compressed along Z.
uniform vec2 map_scale;
uniform vec2 plane;
uniform int count;
uniform vec4 marks[12]; // center, radius, windup progress
uniform vec2 ends[12];
uniform bool contracting;
uniform bool cone;
uniform bool rifts;
uniform vec2 direction;
uniform float half_angle;
varying vec2 point;

void vertex() {
	point = VERTEX.xz * map_scale;
	VERTEX.y += 0.06;
}

void fragment() {
	vec2 pixel = fwidth(point / plane);
	float aa = max(0.01, length(pixel) * 0.55);
	float fill = 0.0;
	float rim = 0.0;
	float timer = 0.0;
	float nearest = 1e6;
	for (int i = 0; i < count; i++) {
		vec4 mark = marks[i];
		vec2 q = (point - mark.xy) / plane;
		vec2 axis = (ends[i] - mark.xy) / plane;
		float along = clamp(dot(q, axis) / max(dot(axis, axis), 0.001), 0.0, 1.0);
		float dist = length(q - along * axis);
		float edge = dist - mark.z;
		if (edge > 2.0 * aa + 5.0) { continue; }
		if (cone) {
			float cross_dir = abs(dot(q, vec2(-direction.y, direction.x)));
			edge = max(edge, cross_dir * cos(half_angle) - dot(q, direction) * sin(half_angle));
		}
		float width = max(aa, min(mark.z * 0.04, 5.0));
		float border = 1.0 - smoothstep(width * 0.55, width + aa, abs(edge));
		nearest = min(nearest, edge / width);
		rim = max(rim, border);
		fill = max(fill, (0.13 + 0.18 * mark.w) * (1.0 - smoothstep(-aa, aa, edge)));
		if (dot(axis,axis) > 0.0) {
			timer = max(timer, (1.0 - smoothstep(0.0, width + aa, dist)) * step(along, mark.w));
		} else if (contracting) {
			float ring = abs(dist - mark.z * (1.0 - mark.w));
			timer = max(timer, (1.0 - smoothstep(0.0, width + aa, ring)) * step(edge, 0.0));
		} else {
			float angle = fract(atan(q.y, q.x + 0.0001) / TAU + 1.0);
			timer = max(timer, border * step(angle, mark.w));
		}
	}
	// Keep overlapping claw lanes legible as one hazard with finer strokes inside.
	if (rifts) {
		rim = max(0.24 * rim, 1.0 - smoothstep(0.5, 1.65, abs(nearest)));
		timer *= 0.42;
	}
	vec3 border_color = vec3(0.74, 0.015, 0.045);
	vec3 timer_color = contracting || rifts ? vec3(1.0, 0.93, 0.64) : vec3(1.0, 0.13, 0.10);
	ALBEDO = mix(mix(vec3(0.81,0.09,0.14), border_color, rim), timer_color, timer);
	ALPHA = max(fill, max(rim, timer));
}
