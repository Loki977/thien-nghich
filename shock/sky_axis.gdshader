shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float seconds;
uniform float charge;
uniform float collapse;
void fragment(){
	vec2 p=floor(UV*vec2(96.,176.))/vec2(96.,176.);
	float y=p.y;
	float x=abs(p.x-.5)*2.;
	float edge=smoothstep(0.,.19,y)*(1.-smoothstep(.83,1.,y));
	float core=exp(-x*(34.-16.*collapse));
	float phase=y*17.+seconds*7.;
	float thread=exp(-abs(x-.08-.072*sin(phase))*99.);
	float halo=exp(-x*5.)*(.69+.13*cos(phase*2.));
	float streak=step(.86,fract(sin(floor(p.x*96.)*231.4)*732.))*exp(-x*3.);
	float power=(core+.41*thread+halo*.62+streak*.4)*edge;
	vec3 tint=mix(vec3(.33,.64,1.),vec3(1.,.48,.16),collapse);
	COLOR=vec4(mix(tint,vec3(1.),core),power*charge);
}
