// All water brushes use premultiplied alpha. Coordinates run from tail to nose.
// Ripples, foam and streaks share the same flow field across the whole surface.
vec4 liquid_surface(vec2 p, float width, float t, float fade, float gloss) {
	float x=p.x;
	float y=p.y;
	float wave=sin(4.6*x+5.*t+1.4*y)+.45*sin(8.3*x+9.*t-2.3*y);
	float flow=x+.1*wave+1.65*t;
	float ripple=.058*wave+.04*sin(12.*flow+3.*y);
	float edge=abs(y)-width*(1.+ripple);
	float aa=clamp(fwidth(edge)*.58,.025,.19);
	float mask=1.-smoothstep(-aa,aa,edge);
	float h=y/max(.13,width);
	float bend=h+.23*sin(2.7*flow+2.3*h)+.11*wave;
	float line=sin(bend*6.+1.3*sin(3.1*flow+h*4.)+.62*wave);
	float current=smoothstep(.25,.93,line);
	float glint=smoothstep(.65,.96,line)*smoothstep(-.35,.82,sin(4.*flow+2.*h));
	float lip=smoothstep(-.24,-.04,edge);
	float crest=lip*smoothstep(-.74,.52,sin(flow*3.+h*2.5)+.42*wave);
	float reflection=clamp(.35+.29*h+.28*current+.12*wave,0.,1.);
	vec3 col=mix(vec3(.016,.21,.68),vec3(.035,.88,1.),reflection);
	col=mix(col,vec3(.34,.97,1.),max(lip,.54*current));
	float white=clamp(.78*crest+.68*glint+gloss,0.,1.);
	col=mix(col,vec3(.93,1.,1.),white);
	float alpha=mask*clamp(.62+.27*lip+.14*current+.36*white,0.,1.)*fade;
	return vec4(col*alpha+vec3(.08,.23,.26)*white*alpha,alpha);
}

vec4 water_drop(vec2 p,float t,float travel) {
	// One continuous profile. Stretch only the back of the droplet.
	float x=p.x;
	float y=p.y;
	float wake=travel*5.;
	float back=max(-x,0.);
	float neck=smoothstep(0.,.98,wake);
	float side=back/(wake+1.08);
	y-=neck*side*(.14*sin(3.7*x+t*9.)+.13*sin(1.9*x+t*6.));
	float nose=sqrt(max(0.,1.-x*x));
	float spread=smoothstep(0.,.82,back);
	float jet=(1.-smoothstep(.05,1.,side))*(.76+.11*sin(x*4.+6.*t));
	float w=mix(nose,jet,spread*neck);
	float fade=(1.-smoothstep(.88,1.,side))*(1.-smoothstep(.96,1.06,x));
	float spec=1.-smoothstep(.12,.24,length((vec2(x,y)-vec2(.37,-.54))*vec2(.66,1.)));
	spec+=1.-smoothstep(.055,.135,length(vec2(x-.69,y+.15)));
	spec+=.6*hair(length(vec2(x+.13,y+.12))-.81,.043)*smoothstep(.1,.5,y);
	return liquid_surface(vec2(x,y),w,t,fade,spec);
}

vec4 water_spine(vec2 uv,float t) {
	float u=uv.x;
	float h=uv.y;
	float profile=.06+.88*smoothstep(.0,.62,u)-.34*smoothstep(.65,.87,u);
	profile+=.14*sin(17.*u+5.*t)+.055*sin(29.*u+8.*t);
	float width=mix(profile,.72,smoothstep(.83,1.,u));
	return liquid_surface(vec2(9.*u,h),max(.05,width),t,smoothstep(.0,.23,u),0.);
}

// Cross-section of the collapsing crown. Water bridges neighboring splash
// tips until the thin parts tear, then only the ballistic beads remain.
vec4 water_crown(vec2 p,float u,float t) {
	float x=p.x;
	float h=.56-p.y*.5;
	float s=x*(1.26-.52*h);
	float lobes=.5+.5*sin(15.*s+sin(10.*s+1.4*t)*1.8);
	float peak=.48+.27*lobes*lobes+.17*sin(8.*s+2.*t);
	float dist=h-peak;
	float wall=1.-smoothstep(-.04,.035,dist);
	float roll=1.-smoothstep(.0,.089,abs(dist+.026));
	float sparkle=hair(dist+.15+.08*sin(7.*s+u*9.),.026);
	float a=wall*smoothstep(.22,.45,h)*(1.-smoothstep(.68,.91,abs(x)));
	vec3 blue=mix(vec3(.024,.31,.91),vec3(.08,.9,1.),smoothstep(.19,.65,h));
	return vec4(mix(blue,vec3(.87,1.,1.),clamp(roll+.45*sparkle,0.,1.)),1.)*a;
}

// A shallow spreading sheet with lobes that split into smaller wavelets.
vec4 water_ripple(vec2 p,float u,float t) {
	float r=length(p);
	float angle=atan(p.y,p.x+.0001);
	float chop=sin(7.*angle+t*6.)+.42*cos(13.*angle-t*9.);
	float rim=.88+.049*chop*(1.-u);
	float foam=hair(r-rim,.013+.024*(1.-u))*smoothstep(-.93,.1,chop);
	float echo=hair(r-rim+.16+.061*sin(4.*angle+t*7.),.011)*smoothstep(-.5,.5,cos(angle*6.-t*7.));
	float pool=(1.-smoothstep(.28,rim,r))*(1.-u);
	return vec4(vec3(.04,.53,.96)*pool*.45+vec3(.51,.98,1.)*(foam+.64*echo),pool*.44+foam+.6*echo);
}
