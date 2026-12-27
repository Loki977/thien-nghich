shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float opacity = 0.0;
uniform vec3 haze : source_color = vec3(.81,.88,.90);
varying vec2 ground;
void vertex(){
	ground=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float grain(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
	q+=dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
float billow(vec2 p){
	vec2 b=floor(p);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(grain(b),grain(b+vec2(1,0)),f.x),mix(grain(b+vec2(0,1)),grain(b+1.),f.x),f.y);
}
void fragment(){
	vec2 q=ground*vec2(.047,.102)+vec2(TIME*.042,0.);
	float cloud=.6*billow(q)+.29*billow(q*2.36-vec2(0.,TIME*.064))+.11*billow(q*5.1);
	ALBEDO=haze;
	ALPHA=opacity*(.035+.32*smoothstep(.26,.85,cloud))*(1.-smoothstep(.27,.49,length(UV-.5)));
}
