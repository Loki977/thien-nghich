shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D letters : filter_linear_mipmap, repeat_disable;
uniform vec2 tile;
uniform vec3 rider;
varying vec3 local_p;
void vertex(){
	local_p=VERTEX;
}

float grain(vec2 p){
	vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float mineral(vec2 p){
	vec2 a=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(grain(a),grain(a+vec2(1.,0.)),f.x),mix(grain(a+vec2(0.,1.)),grain(a+1.),f.x),f.y);
}
void fragment(){
	if(rider.z<-.1 && VERTEX.z>rider.z+.1){
		vec2 delta=VERTEX.xy-rider.xy*(VERTEX.z/rider.z);
		float cover=1.-smoothstep(.66,1.44,length(delta*vec2(1.,.75)));
		if(cover>0. && grain(floor(FRAGCOORD.xy))<cover) discard;
	}
	vec2 p=local_p.xy+local_p.z*vec2(.81,-.56);
	p.x-=.34*p.y;
	float n=mineral(p*.15);
	float speck=grain(floor(p*2.1));
	float warp=mineral(p*vec2(.47,.19)+n*3.3);
	float vein=1.-smoothstep(0.,.064,abs(warp+.45*n-.76));
	float l=UV2.y*(.62+.42*n+.26*warp)+.095*(speck-.5);
	vec3 body=mix(vec3(.024,.078,.092),vec3(.54,.73,.64),l*l);
	body+=vec3(.048,.087,.068)*vein;
	body*=.67+.33*smoothstep(-1.,14.,local_p.y);
	// Moss collects in the chipped shoulders and climbs up from the plinth.
	float edge=smoothstep(11.,23.,abs(local_p.x));
	float patches=mineral(p*.38+vec2(warp*2.,n))+speck*.27;
	float damp=(12.+edge*14.+9.*n-local_p.y)*.04;
	float moss=smoothstep(.79,1.05,patches+damp-.22);
	vec3 tufts=mix(vec3(.055,.16,.055),vec3(.54,.65,.19),clamp(.66*speck+.43*warp,0.,1.));
	body=mix(body,tufts*(.58+.6*UV2.y),moss);
	if(UV2.x>.5){
		vec2 at=(tile+UV)/vec2(3.,2.);
		vec2 step_uv=vec2(.0017,.0022);
		vec4 cut=texture(letters,at);
		float upper=texture(letters,at-step_uv).r;
		float lower=texture(letters,at+step_uv).r;
		// The lower lip catches sky light. The upper lip casts a dark red shadow.
		float bevel=upper-lower;
		body=mix(body,vec3(.027,.014,.018),cut.g*.93);
		body+=vec3(.36,.39,.3)*max(bevel,0.)*(1.-cut.a);
		vec3 lacquer=mix(vec3(.55,.013,.03),vec3(1.,.165,.088),.36+.48*cut.r+.19*speck);
		lacquer+=vec3(.47,.15,.07)*bevel;
		body=mix(body,lacquer,smoothstep(.12,.67,cut.a));
	}
	ALBEDO=body;
}
