shader_type canvas_item;
uniform float clock;
uniform vec3 daylight;
uniform vec3 leaf_tint;
varying vec3 layout_data;
// Draw commands pack plant type, local wind phase and visibility in vertex color.
void vertex(){
	layout_data = COLOR.rgb;
}
void fragment(){
	int k = int(round(layout_data.r*32.0));
	float phase = layout_data.g*6.283;
	float t = clock*1.55;
	float gust = sin(t+phase)*0.72 + sin(t*2.17-phase)*0.23;
	vec2 p = UV;
	float tip = clamp(1.0-p.y,0.0,1.0);
	float power = tip*tip;
	float opacity = layout_data.b;
	vec3 light = daylight;
	if(k==23){
		light=vec3(.045,.037,.087);
	}else if(k==22){
		light *= leaf_tint;
	}else if(k<=3){
		float branches = sin(p.x*15.0 + phase + t*1.9);
		float crown = smoothstep(0.17,0.56,tip);
		if(k==0){
			p.x += gust*power*0.013;
			p.y += branches*crown*abs(p.x-0.5)*0.013;
		}else if(k==1){
			p.x += power*(gust*0.054+branches*0.008);
			p.y += crown*branches*0.005;
		}else if(k==2){
			float fringe = smoothstep(0.03,0.22,abs(p.x-0.5))*smoothstep(0.05,0.38,tip)*p.y;
			p.x += gust*power*0.017+fringe*(gust*0.065+branches*0.026);
			p.y += fringe*branches*0.014;
		}else{
			p.x += crown*(gust*0.023+branches*0.005);
			p.y += crown*sin(phase+t+p.x*10.0)*0.009;
		}
	}else if(k==4){
		p.y += 0.021*sin(t+phase)+sin(t*1.7+p.x*9.0)*0.009;
		p.x += gust*0.012;
	}else if(k==8){
		p.x += p.y*p.y*(gust*0.052+sin(phase+t+p.x*12.0)*0.02);
	}else if(k<=11){
		float bend = k>=9 ? 0.055+float(k-9)*0.028 : (k==6 ? 0.043 : 0.012);
		p.x += power*bend*(gust+sin(t*2.6+phase+p.x*14.0)*0.26);
		if(k==6){light = max(light,vec3(0.83,1.0,0.91))*(1.17+0.16*sin(t*2.0+phase));}
	}else{
		vec2 edge = min(UV,1.0-UV);
		opacity *= smoothstep(0.0,0.09,edge.x)*smoothstep(0.0,0.07,edge.y);
		if(k<=15){opacity *= smoothstep(0.0,0.33,edge.y+tip*0.3);}
		else if(k<=17){p.x += sin(phase+t*0.32+p.y*4.0)*0.038;}
		else if(k==20){
			p.y = fract(p.y-clock*0.18-phase);
			p.x += sin(t+p.y*4.0)*0.07;
		}else if(k==21){
			p += vec2(sin(t+p.y*8.0),cos(t*0.64+p.x*7.0))*0.034;
			light = vec3(1.3);
			opacity *= 0.68+0.32*sin(phase+t+p.x*15.0);
		}
	}
	vec4 texel = texture(TEXTURE,p);
	if(k==22){
		texel.a=smoothstep(.29,.95,texel.a);
		texel.rgb=vec3(texel.r);
	}
	COLOR = vec4(texel.rgb*light,texel.a*opacity);
}
