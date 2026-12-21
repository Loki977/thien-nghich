shader_type canvas_item;
render_mode unshaded;
uniform vec4 coat:source_color;
uniform vec4 pants:source_color;
uniform vec4 crown:source_color;
uniform vec4 weapon:source_color;
uniform int silk;
uniform bool homespun;
uniform vec2 pivot;

void fragment(){
	// Leave the aura, mount and flight trails drawn by the same Node2D alone.
	if(TEXTURE_PIXEL_SIZE.x==1.0/2048.0 || TEXTURE_PIXEL_SIZE.x==1.0/4096.0){
		float density=1.0/(2048.0*TEXTURE_PIXEL_SIZE.x);
		vec4 raw=texture(TEXTURE,UV);
		int part=int(round((1.-raw.a)*255.));
		if(part>=1 && part<=4){
			vec4 dye=part==1?coat:(part==2?pants:(part==3?crown:weapon));
			float value=max(raw.r,max(raw.g,raw.b));
			float metal=step(raw.b,raw.r*.69);
			float amount=part==1?smoothstep(.01,.16,raw.g-raw.r):1.;
			if(part!=3)amount*=1.-metal;
			vec3 tint=mix(dye.rgb*value,vec3(1.),smoothstep(.76,1.,value)*.68);
			COLOR.rgb*=mix(vec3(1.),tint/max(raw.rgb,vec3(.012)),amount*dye.a*.81);
			if(homespun && part<=2){
				// Preserve the baked folds. Quantize to undyed wool and hemp.
				float linen=dot(raw.rgb,vec3(.26,.58,.16));
				vec2 thread=floor(UV/TEXTURE_PIXEL_SIZE)-pivot;
				float fiber=step(.75,fract((thread.x+thread.y*3.)*.2));
				float v=.105+floor((linen+.07)*7.)*.11;
				if(part==2)v*=.74;
				COLOR.rgb=mix(vec3(.08,.09,.14),vec3(.92,.89,.82),v+fiber*.029);
			}
			if(silk>0 && part==1 && amount>.12){
				vec2 q=(floor(UV/TEXTURE_PIXEL_SIZE)-pivot)/density;
				float x=abs(q.x);
				float y=-q.y;
				float z=abs(fract((x*.5+y)*.09)-.5);
				float brocade=0.;
				vec3 thread=vec3(1.,.79,.32);
				if(silk==2||silk==9){
					thread=vec3(.65,.89,1.);
					brocade=step(.43,z)*step(y,31.);
				}
				if(silk==4||silk==6||silk==11){
					float fan=cos(atan(y-22.,x-7.)*5.);
					brocade=(1.-smoothstep(.3,1.25,abs(length(vec2(x-7.,y-22.))-(4.+fan*1.6))))*step(y,32.);
				}
				if(silk==7||silk==8||silk==10){
					thread=silk==10?thread:vec3(.84,.79,1.);
					brocade=step(.956,fract((x*7.+y*13.)*.113))*(.68+.32*sin(TIME*3.+y));
				}
				if(silk==5||silk==1)brocade=step(.43,z)*step(39.,y);
				COLOR.rgb=mix(COLOR.rgb,thread,brocade*.84);
			}
			COLOR.a=min(1.,COLOR.a/raw.a);
		}
	}
}
