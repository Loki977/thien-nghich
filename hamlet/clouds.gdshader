shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float clock;
varying vec2 world;
float hash(vec2 p){
	vec3 b=fract(p.xyx*vec3(.11369,.13787,.10747));
	b+=dot(b,b.yzx+19.19);
	return fract((b.x+b.y)*b.z);
}
float cloud(vec2 v){
	vec2 i=floor(v);
	vec2 f=fract(v);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);
}
void vertex(){ world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz; }
void fragment(){
	vec2 a=world*vec2(.14,.204)+vec2(clock*.034,0.);
	float f=cloud(a)*.61+cloud(a*2.76)*.29+cloud(6.1*a)*.1;
	ALBEDO=mix(vec3(.493,.445,.648),vec3(1.,.86,.692),smoothstep(.16,.72,f));
}
