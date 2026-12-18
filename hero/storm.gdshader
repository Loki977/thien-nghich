shader_type canvas_item;
render_mode unshaded;
uniform float age;
uniform float power;
uniform float fade;
uniform vec3 hue;
uniform sampler2D mist : repeat_enable,filter_linear;
float n(vec2 p){return texture(mist,p).r;}
float cloud(vec2 p){
	return .5*n(p)+.28*n(p*2.12)+.14*n(p*4.33)+.08*n(p*9.25);
}
uniform bool foreground=false;
void fragment(){
	vec2 p=(UV*vec2(1492.,862.)-26.)/vec2(1440.,810.);
	float t=age-2.5;
	float cover=smoothstep(.12,2.7,t);
	float lift=1.-smoothstep(-.12,1.12,t);
	vec2 a=(p-vec2(.5,.35))*vec2(1.78,1.);
	float r=length(a);
	vec2 flow=vec2(t*.066,-t*.047);
	vec2 b=p*vec2(1.45,2.8)+flow;
	float d=cloud(b+vec2(0.,.12*n(b*.64)));
	if(foreground){
		float fog=smoothstep(.32,.68,d+.12*sin(p.x*8.+t*1.9));
		float mask=(1.-smoothstep(.14,.43,p.y))*(.18+.78*fog)*cover;
		mask+=.84*smoothstep(.62,.91,p.y+.29*(d-.5))*(1.-smoothstep(.8,1.,p.y));
		vec3 ink=mix(vec3(.012,.017,.052),vec3(.23,.31,.45),fog*fog);
		COLOR=vec4(ink+hue*power*.26,mask*fade);
	}else{
		float theta=.18*t+1.7*r;
		vec2 q=mat2(vec2(cos(theta),sin(theta)),vec2(-sin(theta),cos(theta)))*a;
		q*=vec2(1.25,1.94)*(.7+.59*cover);
		float f=cloud(q+vec2(.23*d,-.12*t));
		float bank=cloud(p*vec2(1.65,3.9)+vec2(-.046*t,.15*f));
		float wall=smoothstep(.05,.42,.96*cover-.94+abs(a.x)*.74+.55-p.y+.66*(f-.5));
		float storm=clamp(.52*cover+.7*wall,0.,1.);
		float shape=smoothstep(.27,.7,.56*f+.44*d);
		float depth=cloud(q+vec2(.23*d,.065-.12*t));
		float silver=clamp((f-depth)*3.,0.,1.)*smoothstep(.37,.64,f);
		vec3 blue=mix(vec3(.035,.22,.48),vec3(.69,.89,.99),p.y);
		vec3 ink=mix(vec3(.009,.013,.039),vec3(.28,.38,.51),shape*shape)+silver*vec3(.18,.22,.29);
		vec3 col=mix(blue,ink,storm);
		float shelf=p.y+.205*(bank-.5)+.10*(d-.5)+.16*abs(a.x);
		float sea=smoothstep(.661,.721,shelf);
		float foam=cloud(p*vec2(2.9,5.1)-flow*.62);
		float rim=pow(max(0.,1.-abs(shelf-.715)*9.),2.);
		vec3 floor_col=mix(vec3(.03,.06,.15),vec3(.67,.82,.95),smoothstep(.22,.7,bank)*(.2+.5*d+.5*foam));
		col=mix(col,floor_col+rim*.22,sea);
		col+=hue*(.32+power*.73)*exp(-abs(a.x)*5.)*(.3+shape);
		col+=hue*(.26+power)*exp(-abs(p.y-.762)*18.-abs(a.x)*3.);
		col+=hue*power*.46*shape;
		col*=1.-.7*smoothstep(.28,1.,r);
		col=mix(col,vec3(.69,.8,.92)+.28*d,lift);
		float wipe=smoothstep(.0,.42,fade*1.5-p.y*.78+.52*(d-.5));
		COLOR=vec4(col,wipe*smoothstep(0.,.17,fade));
	}
}
