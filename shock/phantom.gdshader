shader_type canvas_item;
render_mode unshaded, blend_add;

// Local coordinates along the sword. The ridge and edges hold the silhouette;
// mist drifts through the hollow facets and scatters as the blade strikes.
uniform float age;
uniform float strength;
uniform float dissolve;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;

float line_light(float d,float width) {
	float aa=max(0.004,fwidth(d)*0.77);
	return 1.0-smoothstep(width,width+aa,abs(d));
}

void fragment(){
	float t=age;
	float x=UV.x*1.08-0.04;
	float y=(UV.y-0.5)*5.0;
	float u=clamp(x,0.0,1.0);
	float blade=(1.0-0.35*u)*(1.0-smoothstep(0.68,1.0,u)*0.33);
	blade*=1.0-clamp((u-0.82)/0.18,0.0,1.0);
	blade*=0.7+0.3*smoothstep(0.0,0.055,u);
	float vapor=texture(field,vec2(0.77*x-0.74*t,0.22*y+t*0.2)).r;
	float haze=texture(field,vec2(x*1.64-2.6*t,y*0.48+0.06*sin(x*12.0-t*7.0)+0.28*vapor)).r;
	float grain=texture(field,vec2(x*0.47-t*1.3,y*0.92+haze*0.15)).r;
	float scatter=(vapor-0.5)*(0.042+dissolve*0.90);
	float sy=y+scatter;
	float sd=abs(sy)-blade;
	float body=1.0-smoothstep(-0.02,0.03,sd);
	float edge=line_light(sd,0.022);
	float core=line_light(sy,0.014);
	float rim=exp(-abs(sd)*6.4);
	float fiber=pow(0.5+0.5*sin(sy*24.0+haze*8.0-t*9.0),6.0);
	float vein=line_light(abs(sy)-blade*0.68-0.07*sin(12.0*x-8.0*t+haze*4.0),0.008);
	float flow=smoothstep(0.30,0.82,grain)*smoothstep(0.21,0.8,haze);
	float mist=exp(-max(0.0,sd)*2.7)*(0.07+0.38*flow+0.14*fiber*haze);
	float brilliance=1.0-smoothstep(0.0,0.09,abs(x-fract(t*2.25)));
	vec3 jade=mix(vec3(0.13,0.49,1.0),vec3(0.23,1.0,0.87),vapor);
	vec3 color=jade*(mist+rim*0.31+body*(0.075+0.14*fiber+0.12*flow)+vein*0.21);
	color+=vec3(0.72,1.0,1.0)*(edge*(0.66+0.27*brilliance)+core*0.62);
	color+=vec3(1.0,0.85,0.48)*exp(-abs(sy)*9.0)*(0.15+0.43*brilliance);
	color+=vec3(0.15,0.73,1.0)*exp(-abs(sd)*1.85)*flow;
	float fade=smoothstep(-0.023,0.025,x)*(1.0-smoothstep(0.994,1.026,x));
	float flecks=smoothstep(dissolve*1.14-0.22,dissolve*1.14+0.16,haze+0.08);
	COLOR=vec4(color,clamp(strength*fade*flecks,0.0,1.0));
}
