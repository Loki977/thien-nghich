shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never;
uniform vec2 slope;
uniform float height;
uniform float strength;
uniform float clock;
uniform float wind;
varying float phase;
varying float altitude;
float hash(float i){
	return fract(sin(i*45.23+phase)*851.31);
}
float leaves(float x){
	float i=floor(x);
	return mix(hash(i),hash(i+1.),smoothstep(0.,1.,fract(x)));
}
void vertex(){
	phase=MODEL_MATRIX[3].x*.43;
	altitude=VERTEX.y+height*.5;
	VERTEX.xz+=altitude*slope;
}
void fragment(){
	float t=clock*.42+phase;
	float x=(UV.x-.5)/(.64+.36*UV.y);
	float d=x+.012*wind*sin(t+x*18.)+.006*wind*sin(2.7*t+x*25.);
	float canopy=.56*leaves(d*13.+t*.09)+.31*leaves(d*39.-t*.15)+.13*leaves(d*101.+t*.24);
	float shafts=smoothstep(.29,.82,canopy);
	float density=(1.-smoothstep(.04,.48,abs(x)))*smoothstep(0.,.24,UV.y)*smoothstep(0.,26.,altitude);
	float haze=(.022+.15*shafts+.074*pow(shafts,4.))*density;
	vec2 grid=UV*vec2(9.,31.);
	float seed=hash(dot(floor(grid),vec2(43.,59.)));
	vec2 drift=vec2(sin(t+seed*40.),cos(t*.72+seed*17.))*.34;
	float mote=(1.-smoothstep(.01,.069,length(fract(grid)-.5-drift)))*smoothstep(.62,.99,sin(t+seed*31.));
	ALBEDO=vec3(1.,.88,.62);
	vec2 p=MODEL_MATRIX[3].xz;
	float cloud=.5+.26*sin(p.x*.21+clock*.19)+.24*cos(p.y*.17+p.x*.11+clock*.14);
	ALPHA=strength*(haze+density*mote*.32)*(.18+.82*smoothstep(.18,.72,cloud));
}
