shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float clock;
uniform int falls;
uniform vec4 pit;
uniform vec2 extent;
varying vec3 wp;
varying float drop;
float rand(vec2 p){
	vec3 q=fract(vec3(p.xyx)*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
	vec2 a=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(rand(a),rand(a+vec2(1.,0.)),f.x),mix(rand(a+vec2(0.,1.)),rand(a+vec2(1.,1.)),f.x),f.y);
}
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	drop=0.;
	if(falls==0){
		VERTEX.y+=.24*sin(clock*2.4+wp.z*3.1+wp.x*.9)+.17*cos(1.83*wp.x-clock*2.);
	}else{
		// Plane rotated 90 degrees around X, so local Z runs downstream.
		drop=clamp(.5+VERTEX.z/extent.y,0.,1.);
		float t=sqrt(drop);
		float rough=sin(wp.x*6.+clock)+.57*sin(wp.x*13.1+clock*2.);
		VERTEX.y+=min(extent.y*.13,14.)*(t-.42)+rough*(.55+t)+sin(5.*wp.y+clock*12.)*.34;
		VERTEX.x+=VERTEX.x*(.18*t+.04*rough)+.55*sin(wp.y+clock)*drop;
		VERTEX.z+=sin(wp.x*2.2)*1.63;
		wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	}
}
void fragment(){
	vec2 p=wp.xz;
	if(falls==0 && pit.z>0. && distance(p,pit.xy)<pit.z) discard;
	if(falls==1){
		float x=wp.x*4.+wp.z*.9+.18*sin(wp.y*1.7+clock);
		float y=wp.y+clock*6.;
		float stream=noise(vec2(x,y*.28))*.54+noise(vec2(x*3.1,y*.93))*.25+noise(vec2(x*.39,y*.17))*.21;
		float foam=max(1.-smoothstep(.0,.16,drop),smoothstep(.71,1.,drop));
		float edge=abs(UV.x-.5)*2.;
		if(edge>.84 && stream<.26+1.2*(edge-.84)) discard;
		vec3 base=mix(vec3(.055,.37,.51),vec3(.32,.81,.88),smoothstep(.19,.74,stream));
		ALBEDO=mix(base,vec3(.89,1.,1.),smoothstep(.52,.78,stream+.29*foam+.09*edge));
	}else{
		float u=clock;
		float ripple=noise(vec2(p.x*1.23+.2*u,p.y*8.9-.85*u));
		float swell=noise(p*vec2(.37,.78)+vec2(.039*u,.17*u));
		float wave=sin(p.y*15.+u*2.4+5.3*swell+1.5*ripple)+sin(p.x*2.4+p.y*19.+u*1.8+2.*swell);
		float gleam=smoothstep(1.97,2.4,wave+.83*(ripple-.42));
		float sun=smoothstep(.4,.94,swell);
		vec3 deep=vec3(.027,.29,.36);
		vec3 teal=vec3(.105,.65,.62);
		float a=.37+.19*sin(.54*p.y+1.2*swell)+.23*noise(p*.57)+.23*ripple+wave*.03;
		ALBEDO=mix(deep,teal,a)+vec3(.19,.16,.12)*sun+vec3(.73,.84,.8)*gleam;
	}
}
