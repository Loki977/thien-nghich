shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D landscape : source_color, filter_linear, repeat_disable;
uniform vec2 extent;
uniform vec2 strike_pos;
uniform vec3 strike_glow;
uniform float light_power;
uniform int area;
uniform float now;
void fragment(){
	vec2 uv=UV;
	vec2 a=uv*vec2(640.,400.);
	vec3 col=texture(landscape,uv).rgb;
	float t=now;
	float ripple=sin(a.y*2.25+t*3.+sin(a.x*0.23+t))+0.55*sin(a.x*0.75+a.y*3.-t*2.);
	bool water=false;
	bool falls=false;
	if(area==0){
		water=a.y>296. && col.b>col.r*1.24 && col.g>col.r*1.22;
		falls=a.y<83. && a.x>402. && col.b>col.r*1.1 && col.r<.63;
	}
	if(area==1){
		water=a.x>221.&&a.x<380.&&col.g>col.r*1.7&&col.b>col.r*1.5;
		falls=water&&a.y>333.;
	}
	if(area==2){
		water=a.x<160.&&a.y<199.&&col.b>col.r*1.3&&col.g>col.r*1.5;
		falls=a.x>80.&&a.x<110.&&a.y>26.&&a.y<117.&&col.b>col.r*0.88;
	}
	float sway=sin(a.x*.037+t*1.65+sin(a.y*.11+t))*.7+sin(a.y*.063+t*3.)*.28;
	float gust=0.6+0.37*sin(t*.85+uv.x*6.);
	if(falls){
		uv.y+=.004*sin(a.y*1.4-t*9.+sin(a.x));
		col=mix(col,texture(landscape,uv).rgb,0.48)+vec3(.09,.097,.11)*sin(a.y*0.5-t*8.+a.x*2.);
	}else if(water){
		uv.y+=0.0017*ripple;
		col=mix(col,texture(landscape,uv).rgb,0.64);
		col+=vec3(.6,.96,1.)*smoothstep(1.23,1.55,ripple)*0.45;
	}else if((area<3&&col.g>col.r*1.07&&col.g>col.b*1.25) || (area==0 && col.r>col.g*1.45&&col.b>col.g)){
		uv.x+=.002*sway*gust;
		col=mix(col,texture(landscape,uv).rgb,0.54);
	}
	if(area<3){
		float shafts=sin(uv.x*31.+uv.y*13.+sin(t*.33))*0.5+0.5;
		col+=vec3(1.,.87,.46)*pow(shafts,7.)*(1.-uv.y)*.092;
		float dusk=.5-.5*cos(t*.028);
		col*=mix(vec3(1.),vec3(.84,.67,.75),dusk);
		col*=1.+.035*sin(uv.x*17.+uv.y*8.+t*.53);
	}
	vec2 diff=(UV*extent-strike_pos)*vec2(.8,1.25);
	col+=strike_glow*light_power*exp(-dot(diff,diff)*.000022);
	ALBEDO=col;
}
