shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float age;
uniform float strength;
uniform bool scorched;
varying float opacity;
varying vec3 life;

void vertex(){
	vec4 seed=INSTANCE_CUSTOM;
	float time = scorched ? seed.w : age;
	opacity = scorched ? 1.-smoothstep(2.,4.,time) : strength;
	float phase=scorched ? time*(.55+.23*seed.y) : age*(.32+.18*seed.y)-seed.w*.73;
	float u=fract(max(0.,phase));
	float angle=seed.x*6.283185;
	vec3 center=vec3(cos(angle),0.,sin(angle))*seed.z*25.;
	center.y=2.+u*(41.+48.*seed.y);
	center.x+=u*u*26.+6.*sin(age*1.8+angle)*u;
	if (scorched) {
		center.y *= 1.55;
		center.x += sin(time*3.+angle)*u*14.;
	}
	float size=(14.+22.*seed.z+41.*u)*opacity;
	if (scorched) { size *= 1.45; }
	vec4 eye=MODELVIEW_MATRIX*vec4(center,1.);
	eye.xy+=VERTEX.xy*vec2(1.,1.24)*size*.125;
	POSITION=PROJECTION_MATRIX*eye;
	life=vec3(u,angle,step(0.,phase));
}

void fragment(){
	vec2 q=UV-.5;
	vec2 p=q*vec2(.19,.17)+life.y*.15+vec2(-.012*age,life.x*.136);
	float density=texture(field,p).r*.69+texture(field,p*2.53).r*.31;
	float cloud=1.-smoothstep(.06,.53,length(q)+.38*(density-.53));
	vec3 ash=mix(vec3(.065,.052,.09),vec3(.56,.56,.63),density);
	float hot=(1.-smoothstep(.0,.6,life.x))*(1.-smoothstep(.0,3.8,age));
	ALBEDO=mix(ash,vec3(.95,.38,.09),hot*.68);
	if (scorched) { ALBEDO=mix(vec3(.09,.08,.10),vec3(.66,.65,.68),density); }
	ALPHA=cloud*life.z*opacity*smoothstep(.0,.13,life.x)*(1.-smoothstep(.25,1.,life.x))*.61;
}

