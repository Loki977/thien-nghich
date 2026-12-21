uniform vec3 caldera = vec3(0.0);

// Broken basalt plates. The banks stay fixed while hot material streams below.
void lava_bed(vec2 p, inout vec3 base, inout vec3 glow) {
	float radial = length(p) / caldera.z;
	float grain = brush(p*3.8);
	float stone = brush(p*.82);
	float weight = 1.0-smoothstep(.79,1.13,radial+.12*stone);
	vec2 q = p*.16 + .17*stone + .042*grain;
	vec2 cell = floor(q);
	vec2 closest = vec2(8.0);
	for(int j=-1;j<=1;j++) {
		for(int i=-1;i<=1;i++) {
			vec2 tile = cell+vec2(float(i),float(j));
			vec2 seed_xy = vec2(hash(vec3(tile,1.)),hash(vec3(tile,2.)));
			float d = length(q-tile-.16-.68*seed_xy);
			closest = d < closest.x ? vec2(d,closest.x) : vec2(closest.x,min(closest.y,d));
		}
	}
	float gap = closest.y-closest.x;
	float spread = smoothstep(.25,.87,radial);
	float width = .014+spread*(.032+.139*brush(p*.27));
	float seam = 1.-smoothstep(width*.66,width+.016,gap);
	float lip = 1.-smoothstep(width,width+.046,gap);
	vec2 current = p*vec2(1.4,.57)-vec2(.22,.72)*clock+stone;
	float flow = brush(current);
	float foam = smoothstep(.63,.88,brush(current*3.+.41*flow));
	float heat = smoothstep(.16,.87,flow*.85+.15*grain);
	vec3 rock = vec3(.092,.057,.107)*(.74+stone+.26*grain);
	vec3 molten = mix(vec3(.46,.058,.004),vec3(1.52,.82,.089),heat);
	vec3 fire = (molten+foam*vec3(.64,.39,.08))*seam*(.63+.56*smoothstep(.07,.44,flow)) + vec3(.36,.043,.004)*exp(-gap*9.);
	float crust = weight*(.45+.46*spread);
	base = mix(base,rock,crust)*(1.-lip*weight);
	glow = mix(glow,rock*.6,crust)+fire*weight*(.24+.76*spread);
}
