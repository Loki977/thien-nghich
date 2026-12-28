shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

// UV2 identifies the painted surface and a per-particle phase. Displacements
// are in village units, before the common 1/8 world transform.
varying float life;

float grain(vec2 a) {
	vec3 p = fract(a.xyx * vec3(.1031, .103, .0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise_at(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(grain(i), grain(i + vec2(1., 0.)), f.x),
		mix(grain(i + vec2(0., 1.)), grain(i + vec2(1.)), f.x), f.y);
}

void vertex() {
	int kind = int(UV2.x + .5);
	float s = UV2.y;
	life = 1.;
	if (kind == 2) {
		float t = fract(TIME * (.58 + .29 * fract(s * 137.)) + s);
		float a = s * 213.;
		float h = 21. + 49. * fract(s * 33.);
		VERTEX.xz += vec2(cos(a), sin(a)) * t * (28. + 51. * fract(s * 47.));
		VERTEX.y += 4. * h * t * (1. - t) - t * 41.;
		life = 1. - t * .78;
	} else if (kind == 3) {
		float t = fract(TIME * .24 + s);
		VERTEX += vec3(t * (31. + 14. * sin(s * 41.)), 114. * t, t * sin(s * 61.) * 24.);
		life = sin(t * 3.14159);
	} else if (kind == 4) {
		life = sin(TIME * 3.3 + s * 2.) * .5 + .5;
		VERTEX.z += sin(TIME * 9. + VERTEX.x * .08) * 1.8;
	} else if (kind == 5) {
		VERTEX += vec3(7.3 * sin(TIME * .43 + s), 2.1 * sin(TIME * .76 + s * 4.), 0.);
	} else if (kind == 6) {
		VERTEX += vec3(3. * sin(TIME + s * 71.), 4. * sin(TIME * .76 + s * 51.), 0.);
		life = .66 + .34 * sin(TIME * 2.8 + s * 129.);
	} else if (kind == 8) {
		life = .81 + .19 * sin(TIME * 2.1 + s * 63.);
	}
}

void fragment() {
	int kind = int(UV2.x + .5);
	vec2 p = UV * 2. - 1.;
	float d = dot(p, p);
	if (kind < 2) {
		vec2 q = vec2(UV.x * 5. + UV2.y, UV.y * 9. - TIME * (kind == 0 ? 2.6 : 7.));
		float swirl = noise_at(q);
		float fleck = noise_at(q * 2.9 + swirl * 2.);
		float edge = abs(p.x + .28 * (swirl - .5));
		if (kind == 0) {
			float heat = clamp(.72 - edge * edge * .87 + .48 * swirl + .32 * fleck, 0., 1.);
			float crust = 1. - smoothstep(.55, .86, fleck * .6 + swirl * .5);
			ALBEDO = mix(vec3(.38, .027, .021), vec3(1.6, .22, .019), smoothstep(.04, .79, heat));
			ALBEDO += vec3(.46, .77, .15) * pow(heat, 6.) * crust;
			ALPHA = 1. - smoothstep(.87, 1.1, edge);
		} else {
			float foam = smoothstep(.68, .96, swirl * .48 + fleck * .59 + .18 * edge);
			ALBEDO = mix(vec3(.098, .5, .59), vec3(.82, 1.03, 1.08), foam);
			ALPHA = (.73 + .26 * foam) * (1. - smoothstep(.77, 1., edge));
		}
	} else if (kind == 7) {
		if (d > 1.) discard;
		vec2 q = p * vec2(10., 14.);
		float roll = noise_at(q + TIME * .47);
		float crust = noise_at(q * 2.7 + roll * 1.43 - TIME * .18);
		float heat = smoothstep(.006, .089, abs(crust - .5 + .34 * (roll - .5)));
		vec3 rock = mix(vec3(.14, .078, .119), vec3(.46, .109, .093), roll * crust * 2.);
		ALBEDO = mix(vec3(1.27, .17 + .47 * roll, .03), rock, heat);
		ALPHA = 1.;
	} else if (kind == 8) {
		ALBEDO = vec3(.34, .72, 1.21) + vec3(.71, .39, .14) * exp(-d * 11.);
		ALPHA = life * exp(-d * 3.4) * .68;
	} else if (kind == 4) {
		float core = exp(-abs(p.x) * 10.);
		ALBEDO = mix(vec3(.39, .2, 1.), vec3(1., 1.4, 2.), core * 1.8);
		ALPHA = (core + .65 * exp(-d * .93)) * (.4 + .6 * life);
	} else if (kind == 3 || kind == 5) {
		float wisp = noise_at(p * 2.8 + vec2(TIME * .49, TIME * .83));
		ALBEDO = kind == 5 ? vec3(.88, .91, 1.) : mix(vec3(.19, .11, .17), vec3(.56, .37, .32), wisp);
		ALPHA = .53 * life * (1. - smoothstep(.0, .95, d + .4 * wisp));
	} else {
		ALBEDO = kind == 2 ? vec3(1.8, .41 + .67 * life, .04) : vec3(.65, 1.18, 1.28);
		ALPHA = life * (exp(-4.3 * d) * .42 + 1. - smoothstep(.01, .085, d));
	}
}
