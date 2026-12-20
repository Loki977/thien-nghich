shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform float clock;
varying float seed;
void vertex(){
	seed = MODEL_MATRIX[3].x;
	// Camera-facing sheet with its foot locked to the pot rim.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	VERTEX *= 0.125;
	VERTEX.y += 1.7;
}
void fragment(){
	vec2 p=vec2((UV.x-.5)*.86,1.-UV.y);
	float steam=0.;
	for(int i=0;i<7;i++){
		float k=float(i);
		float t=fract(clock*.47+seed+k*.142857);
		float x=.043*sin(seed+17.*k)+.05*sin(5.*t+clock*1.5+seed)-.21*t;
		vec2 q=(p-vec2(x,t))/vec2(.066+.111*t,.14+t*.084);
		q.x+=.27*sin(21.*p.y-clock*3.7+k*2.);
		steam+=max(0.,1.-dot(q,q))*(1.-t);
	}
	float veil=smoothstep(.0,.06,p.y)*(1.-smoothstep(.71,.98,p.y));
	ALBEDO=mix(vec3(1.,.83,.56),vec3(.92,.98,1.),smoothstep(.0,.27,p.y));
	ALPHA=clamp(steam*.61,0.,.8)*veil;
}
