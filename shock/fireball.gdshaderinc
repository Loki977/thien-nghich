vec4 fire_blast(vec2 uv,float t,int mode){
	vec3 hue=mode==1?vec3(.03,.37,1.):(mode==2?vec3(.97,.027,.22):vec3(1.,.23,.018));
	vec3 glow=mode==1?vec3(.2,.99,1.):(mode==2?vec3(1.,.39,.88):vec3(1.,.81,.16));
	vec2 p=uv*2.-1.;
	float r=length(p);
	float wave=1.-pow(1.-t,4.);
	float a=atan(p.y,p.x+.0001);
	float f=fog(p*1.3/(.53+wave)+vec2(.12*t,.6*t));
	float d=fog(p*2.3+vec2(f,t*.7));
	float turbulence=(f-.5)*.32+(d-.5)*.22+sin(a*9.+d*8.)*.071;
	float front=.2+.52*wave+turbulence*wave;
	float flame=(1.-smoothstep(front-.23,front+.06,r))*(1.-smoothstep(.05,.85,t));
	float shell=exp(-abs(r-front)*19.)*(1.-t);
	float center=exp(-r*r*7.)*(1.-smoothstep(.0,.32,t));
	float burn=clamp(flame*1.27+shell,0.,1.);
	vec3 col=hue*burn+glow*(shell*.52+flame*(.52+.64*d))+vec3(1.)*center*1.5;
	return vec4(col,burn*.82)*(1.-smoothstep(.85,1.,r));
}

// Local +Y points into the projectile. The wake extends along -Y.
// Advect two noise scales through the flame instead of scrolling a sprite.
vec4 fire_orb(vec2 uv, float t, float moving, int kind) {
	int mode = (kind-19)%3;
	bool fused = kind>21;
	vec3 cinder = vec3(1.,.094,.009);
	vec3 hot = vec3(1.,.65,.028);
	vec3 inner = vec3(1.,.945,.37);
	if(mode==1){
		cinder=vec3(.055,.13,1.);
		hot=vec3(.0,.65,1.);
		inner=vec3(.12,1.,1.);
	} else if(mode==2){
		cinder=vec3(.58,.012,.34);
		hot=vec3(1.,.059,.255);
		inner=vec3(1.,.39,.91);
	}
	vec2 p=uv*vec2(6.,8.)-vec2(3.,5.45);
	float r=length(p);
	float up=max(0.,-p.y);
	float rise=up/(1.+moving*1.25);
	vec2 stream=vec2(p.x,p.y/(1.+moving*.9));
	float sw=fog(stream*.34+vec2(-t*.11,t*.89));
	float wisp=fog(stream*.69+vec2(.22*sw,t*1.13));
	float warp=(sw-.5)*.99+(wisp-.5)*.49+.12*sin(5.*rise-t*7.);
	float x=p.x+warp*min(1.,rise);
	float plume=length(vec2(x*(1.+rise*.26),rise*.42+max(0.,p.y)*1.1));
	float tongues=plume+(sw-.5)*.7+(wisp-.5)*.44;
	float body=1.-smoothstep(.76,1.04,tongues);
	float middle=1.-smoothstep(.45,.78,tongues);
	float shell=1.-smoothstep(.82,.99,r+.09*warp);
	float rim=exp(-abs(r-.83+.08*warp)*18.);
	float fade=smoothstep(.0,.11,uv.y);
	vec3 rgb=cinder*(exp(-r*1.43)*1.5+.45*exp(-plume*2.));
	rgb+=mix(cinder,hot,middle)*body*1.15+inner*middle*.45;
	rgb+=hot*shell*.12+inner*rim*.96;
	float alpha=clamp(max(shell,body)*.95,0.,1.);
	float lens=length(p+vec2(.12,-.17));
	rgb+=inner*exp(-lens*2.5)*1.54;
	rgb+=vec3(1.)*(.43*rim+.78*exp(-length(p-vec2(-.39,-.21))*11.));
	if(fused){
		float theta=atan(p.y,p.x+.0001);
		float coil=sin(3.*theta-r*6.+4.*t+.48*warp);
		float rim2=abs(r-1.27-.18*coil-.12*sin(theta*5.-t*3.));
		float cut=smoothstep(-.37,.2,cos(theta*3.+t*3.6-r));
		float filament=exp(-rim2*19.)*cut;
		vec3 violet=vec3(.54,.085,1.);
		vec3 ice=vec3(.26,.92,1.);
		float disk=1.-smoothstep(.54,.85,r);
		rgb=mix(rgb,ice*(1.38+.38*cos(r*9.+t*3.)),disk);
		vec2 curl=vec2(.91*p.x+.32*p.y,.91*p.y-.32*p.x);
		float slash=abs(curl.y-.46*sin(curl.x*3.+t*4.)-.26);
		float white_arc=exp(-slash*9.)*(1.-smoothstep(.45,1.29,r));
		rgb+=vec3(1.2,1.02,1.3)*white_arc;
		alpha=max(alpha,white_arc);
		rgb+=violet*(exp(-abs(r-1.)*3.)+filament*1.8);
		rgb+=vec3(1.)*(filament*.95+rim*1.1+disk*.3);
		rgb+=mix(cinder,inner,smoothstep(-.6,.6,coil))*exp(-rim2*8.)*(1.-cut)*1.2;
		rgb+=vec3(.24,.21,1.)*exp(-abs(p.y)*19.-abs(p.x)*.53);
		alpha=max(alpha,filament);
	}
	float border=fade*smoothstep(0.,.10,1.-uv.y)*smoothstep(0.,.14,min(uv.x,1.-uv.x));
	return vec4(rgb,alpha)*border;
}
