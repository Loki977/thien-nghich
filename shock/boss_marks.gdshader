shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

// Reuse the soil triangles and depth test. Map coordinates are compressed along Z.
uniform vec2 map_scale;
uniform vec2 plane;
uniform int count;
uniform int burn_count;
uniform int track_count;
uniform vec4 tracks[12];
uniform float ages[12];
uniform float wave_radii[12];
uniform float cut_time;
uniform vec4 marks[12]; // center, radius, windup progress
uniform vec2 ends[12];
uniform bool contracting;
uniform bool cone;
uniform bool crystal_rows;
uniform bool crystal_tracks;
uniform bool thunder_tracks;
uniform int gap_count;
uniform vec2 gaps[5];
uniform float gap_cos;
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
	vec4 prism = vec4(0.);
	float ash = 0.0;
	float heat = 0.0;
	float refuge = 0.0;
	vec2 ground = point / plane;
	float noise = sin(ground.x*.12 + sin(ground.y*.21)) + sin(ground.y*.17 + ground.x*.07);
	for (int i=0; i<track_count; i++) {
		vec2 q = (point-tracks[i].xy)/plane;
		vec2 path = (tracks[i].zw-tracks[i].xy)/plane;
		float u = clamp(dot(q,path)/max(dot(path,path),.001),0.,1.);
		float d = length(q-path*u) + noise*6.;
		if (thunder_tracks && wave_radii[i]<0.) {
			float lane = length(q-path*u);
			float radius = -wave_radii[i];
			float edge = abs(lane-radius);
			float arc = abs(lane-radius*(.5+.24*sin(41.*u+ages[i]*38.))+noise*4.);
			float line = 1.-smoothstep(1.,3.+aa,edge);
			float core = 1.-smoothstep(1.,5.+aa,arc);
			float inside = 1.-smoothstep(radius-aa,radius+aa,lane);
			prism=vec4(mix(vec3(.05,.35,.96),vec3(1.,.98,.64),core),
				max(line*.86,(.33+core*.62)*inside)*(1.-smoothstep(.93,1.,ages[i])));
			continue;
		}
		if (crystal_tracks || thunder_tracks) {
			if (wave_radii[i]>0.) {
				// The shock front travels across the sand and respects the scene depth.
				float band=(length(q)-ages[i]*wave_radii[i])/19.;
				float wave=(1.-smoothstep(.38,.52+aa/19.,abs(band-.5)))*(1.-ages[i]);
				if(wave>prism.a) {
					prism=vec4(vec3(.72)+.62*cos(5.35*band+vec3(.28,-1.81,-3.91)),wave);
				}
			}
			float radius=dot(path,path)<.01 ? 46.0 : 16.+9.*sin(u*3.14159);
			float depth=1.-smoothstep(.47,1.,ages[i]);
			ash=max(ash,(1.-smoothstep(.3*radius,1.48*radius,d))*depth);
			heat=max(heat,(1.-smoothstep(1.2,9.,abs(d-radius*.65)))*(1.-smoothstep(.04,.61,ages[i])));
			continue;
		}
		float age = ages[i]-u*min(ages[i],cut_time);
		ash = max(ash,(1.-smoothstep(30.,66.,d))*(1.-smoothstep(3.,5.,age)));
		heat = max(heat,(1.-smoothstep(1.,9.,abs(d-32.)))*(1.-smoothstep(.1,1.8,age)));
	}
	float nearest = 1e6;
	for (int i = 0; i < count; i++) {
		vec4 mark = marks[i];
		vec2 q = (point - mark.xy) / plane;
		vec2 axis = (ends[i] - mark.xy) / plane;
		float along = clamp(dot(q, axis) / max(dot(axis, axis), 0.001), 0.0, 1.0);
		float dist = length(q - along * axis);
		float edge = dist - mark.z;
		if (edge > 2.0 * aa + 5.0) { continue; }
		if (gap_count>0 && dist>=64. && edge<=0.) {
			float alignment = -1.;
			for (int j=0; j<gap_count; j++) {
				alignment=max(alignment,dot(q/dist,gaps[j]));
			}
			if (alignment>=gap_cos) {
				float w = min(dist-64.,(alignment-gap_cos)*dist*2.5);
				refuge = .32+.58*(1.-smoothstep(1.,4.+aa,w));
				continue;
			}
		}
		if (i >= count-burn_count) {
			ash = max(ash,(1.-smoothstep(-65.,0.,edge+noise*6.))*mark.w*.84);
			heat = max(heat,(1.-smoothstep(2.,9.,abs(edge)))*mark.w);
			continue;
		}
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
			float centerline = dist;
			if (crystal_rows) {
				float offset = dot(q, vec2(-axis.y,axis.x)/length(axis));
				float crack = sin(along*76.0)*11.0+sin(along*181.0)*5.0+noise*2.0;
				centerline = abs(offset-crack);
			}
			timer = max(timer, (1.0 - smoothstep(0.0, width + aa, centerline)) * step(along, mark.w));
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
	float warning = max(fill, max(rim, timer));
	if (refuge>0.) {
		ALBEDO=vec3(.06,1.,.66);
		warning=refuge;
	}
	if (crystal_rows) { ALBEDO = mix(ALBEDO,vec3(.42,1.,1.5),timer); }
	vec3 charred = mix(vec3(.025,.016,.024),vec3(1.,.32,.045),heat);
	if (crystal_tracks) { charred=mix(vec3(.038,.018,.085),vec3(.31,.88,1.4),heat); }
	charred=mix(charred,prism.rgb,prism.a);
	float opacity = max(prism.a,max(ash*.96,heat));
	ALPHA = warning + opacity*(1.-warning);
	ALBEDO = mix(charred,ALBEDO,warning/max(ALPHA,.001));
}
