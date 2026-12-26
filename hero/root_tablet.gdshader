shader_type canvas_item;
render_mode unshaded;

uniform float fill = 0.;
uniform float reveal = 0.;
uniform float quality = 0.;
uniform vec4 hue : source_color = vec4(0.25,0.9,0.9,1.);

float band(float d,float w) {
	return 1.-smoothstep(w,w+.005,abs(d));
}
float grain(vec2 p){
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
// A continuous radial path with angular displacement. Branches fork from
// the same channel before diverging. The front never outruns its parent.
float cuts(float a,float r) {
	float drift=.046*sin(17.*r+3.*a)+.027*sin(45.*r-5.*a)+.009*sin(92.*r+9.*a);
	float b=a+drift;
	float stem=abs(sin(7.*b))*.144;
	float fork=abs(sin(7.*(b+.16*smoothstep(.31,.65,r))))*.144+max(0.,.31-r);
	float twig=abs(sin(7.*(b-.095*smoothstep(.52,.93,r))))*.144+max(0.,.52-r);
	return min(stem,min(fork,twig))*max(.22,r);
}
void fragment(){
	vec2 p=(UV-.5)*2.14;
	float r=length(p);
	float a=atan(p.y,p.x+.00001);
	float noise=grain(floor(p*245.))-.5;
	float light=.48+.35*cos(a+2.25)+.17*sin(3.*a+TIME*.31);
	float ring=sin(170.*r+2.*sin(4.*a));
	vec3 brass=mix(vec3(.18,.09,.035),vec3(1.,.846,.51),light);
	vec3 col=vec3(.036,.111,.149)+vec3(.025,.08,.087)*(light+.22*ring)+noise*.032;
	col+=.018*sin(61.*p.x+4.*sin(12.*p.y)+12.*p.y);
	float d=cuts(a,r);
	float shade=cuts(a+.008,r+.004);
	col+=vec3(.14,.275,.238)*band(shade,.009);
	col=mix(col,vec3(.006,.018,.027),band(d,.007));
	float path=r+.04*r*sin(a*3.+r*5.);
	float front=fill*1.13;
	float on=1.-smoothstep(front-.044,front,path);
	float flash=exp(-abs(path-front)*23.);
	float glow=exp(-d*65.)*.45+band(d,.0035)*.75;
	float power=1.-reveal*(.75-quality*.44);
	vec3 fire=hue.rgb*(1.1+.09*sin(TIME*4.-r*21.));
	col+=fire*(on*glow*power+flash*.42*glow);
	col+=vec3(.83,1.,.93)*band(d,.001)*flash*.87;
	col+=fire*(.65+flash)*exp(-r*8.)*(1.-reveal);
	float tracks=band(r-.438,.002)+band(r-.748,.001)+band(r-.818,.002);
	col+=brass*tracks*.63;
	if(r>.837){
		float ridge=.54+.43*sin((r-.835)*123.);
		vec3 metal=brass*ridge+noise*.08;
		if(r>.864 && r<.949){
			metal=vec3(.024,.072,.098)+noise*.032;
			float ticks=band(sin(a*60.)*.06,.002)*smoothstep(.892,.935,r);
			metal+=brass*(ticks+.56*band(sin(a*10.)*.128,.004));
		}
		metal+=vec3(.6,.44,.23)*(band(r-.852,.002)+band(r-.96,.003)+band(r-.993,.001));
		metal+=fire*on*(glow*(.83+flash)+.42*band(r-.978,.005))*power;
		col=metal;
	}
	float edge=1.-smoothstep(.997,1.002,r);
	float side=length(p-vec2(0.,.047));
	vec3 wall=brass*(.26+.08*sin(120.*p.x)+.32*band(side-.994,.004));
	col=mix(wall,col,edge);
	COLOR=vec4(col,max(edge,1.-smoothstep(.997,1.002,side)));
}
