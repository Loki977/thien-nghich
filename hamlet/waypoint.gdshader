shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha;
uniform float phase = 0.0;
uniform float veil = 1.0;
uniform float charge = 0.0;

float temple(vec2 p) {
	float row=floor(p.y/4.);
	float width=max(1.,5.-row);
	float roof=step(abs(p.x),width)*step(2.,mod(p.y,4.)+pow(abs(p.x)/width,3.));
	return step(0.,p.y)*step(p.y,11.)*max(roof,step(abs(p.x),1.5));
}

void fragment(){
	vec2 pixel=floor((UV-.5)*100.)+.5;
	vec2 p=pixel/vec2(26.,42.);
	float t=phase*6.283185;
	float r=length(p);
	float a=atan(p.y,p.x);
	float edge=max(abs(p.x),abs(p.y));
	float wave=a-4.7*r+t+.15*sin(a*4.+t*2.-r*8.);
	wave+=.08*sin(14.*r-3.*t+2.*a)+.05*cos(6.*a+2.*t);
	float band=sin(wave*3.)+.42*sin(wave*6.+r*21.)+.23*cos(a*12.+r*29.+t*3.);
	float clouds=floor(band*3.)/3.;
	float sun=1.-smoothstep(.04,.65,r+.09*clouds);
	vec3 gold=vec3(1.,.60,.20);
	vec3 cream=vec3(1.,.96,.68);
	vec3 sky=mix(vec3(.11,.28,.48),vec3(.10,.78,1.),.5+.34*clouds);
	vec3 col=mix(sky,gold,smoothstep(.68,1.,r+.12*clouds));
	col=mix(col,gold,sun);
	col=mix(col,cream,clamp(.16+.39*clouds+sun*sun,0.,1.));
	col+=vec3(1.,.75,.25)*(1.-smoothstep(.09,.42,r))*(.8+.2*sin(t*3.));
	col+=vec3(.37,.29,.16)*step(.89,sin(7.*wave+sin(3.*wave)+r*13.));
	// Distant rooftops and cloud islands drift at different depths.
	for(int i=0;i<3;i++){
		float f=float(i);
		vec2 q=pixel-vec2(i==1?14.:-13.,-24.+f*23.)-floor(vec2(2.*sin(t+f*2.),2.*cos(t+f)));
		float isle=step(abs(q.x)+abs(q.y*2.-2.)+2.*sin(q.x*2.),8.);
		float silhouette=max(temple(vec2(q.x,-q.y)),isle);
		col=mix(col,vec3(.18,.26,.39),.78*silhouette);
		if(abs(q.y-3.+sin(q.x*.6))<1.5 && abs(q.x)<9.) col=mix(col,cream,.8);
	}
	float rim=edge+.025*sin(a*11.+t*2.)+.016*sin(a*23.-t);
	col=mix(col,gold,smoothstep(.81,1.,rim));
	col+=cream*(smoothstep(.88,1.,rim)+.42*step(.91,sin(r*33.-t*3.+a*3.))*smoothstep(.65,1.,r));
	float halo=exp(-7.*abs(edge-1.));
	float opacity=edge<1.?1.:halo*.68;
	if(edge>=1.) col=vec3(1.,.72,.24);
	for(int i=0;i<14;i++){
		float f=float(i);
		float u=fract(phase+f*.421);
		vec2 point=vec2((i%2==0?1.:-1.)*(32.+10.*sin(f*7.+u*4.)),39.-82.*u);
		vec2 d=abs(pixel-point);
		if(d.x+d.y*.6<1.7*sin(u*3.14159)){col=cream*1.7;opacity=1.;}
	}
	ALBEDO=col*(1.+charge*.65);
	ALPHA=opacity*veil;
}
