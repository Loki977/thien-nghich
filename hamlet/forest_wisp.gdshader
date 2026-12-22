shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

varying float phase;

void vertex() {
	phase = MODEL_MATRIX[3].x * .52 + MODEL_MATRIX[3].z;
	VERTEX.xy += vec2(5. * sin(TIME * .73 + phase), 3. * sin(TIME * 1.46 + phase));
}

void fragment() {
	vec2 p = (floor(UV * 64.) + .5) / 32. - 1.;
	float t = TIME * 3.1 + phase;
	float aura = exp(-6.5 * dot(p, p));
	float h = max(.0, -p.y);
	p.x += h * (.26 * sin(6. * h - t) + .19 * sin(9. * h - t * 1.7));
	float body = length(vec2(p.x * (1. + 3. * h), p.y * (p.y < 0. ? .32 : .86)));
	float flame = 1. - smoothstep(.16, .22, body);
	float eyes = 1. - step(.031, length(vec2(abs(p.x) - .065, .47 * (p.y - .05))));
	vec3 tint = mix(vec3(.34, .085, .89), vec3(.29, .75, 1.), flame);
	tint += vec3(.65, .33, .24) * (1. - smoothstep(.07, .15, body));
	ALBEDO = mix(tint, vec3(.033, .019, .17), eyes);
	ALPHA = min(.97, flame * .8 + aura * (.53 + .09 * sin(t)));
}
