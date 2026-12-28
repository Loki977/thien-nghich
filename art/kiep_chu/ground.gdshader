shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D atlas: source_color, filter_nearest, repeat_disable;
uniform sampler2D altar: source_color, filter_linear, repeat_disable;
uniform vec2 home;
uniform float arena_diameter;
uniform vec2 map_scale;
uniform vec2 plane;
uniform vec2 center;
uniform float t;
uniform float life;
uniform float strength;
uniform bool player_ring=false;
uniform float walk;
uniform vec4 crater;
uniform vec4 fissure;
uniform sampler2D blood: source_color, filter_linear, repeat_disable;
uniform vec4 pit;
uniform float opening;
uniform int cut_count=0;
uniform vec4 cuts[12];
uniform float cut_age[12];
varying vec2 point;

void vertex() {
	point=VERTEX.xz*map_scale;
	VERTEX.y+=.045;
}

vec2 spin(vec2 v,float a){
	return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*v;
}

vec4 tile(vec2 loc,vec2 cell) {
	if(max(abs(loc.x),abs(loc.y))>=1.)return vec4(0.);
	vec4 c=texture(atlas,(cell+loc*.488+.5)/vec2(3.,2.));
	c.a=smoothstep(.11,.69,c.a);
	return c;
}

void fragment(){
	vec2 p=floor(point/plane/2.)*2.;
	vec2 d=p-center/plane;
	vec2 stone=(p-home/plane)/arena_diameter+.5;
	vec4 result=vec4(0.);
	if(max(abs(stone.x-.5),abs(stone.y-.5))<.5){
		result=texture(altar,stone);
		result.a=smoothstep(.12,.84,result.a);
	}
	if(crater.z>0.){
		vec2 start=crater.xy/plane;
		vec2 dir=fissure.xy/plane-start;
		vec2 axis=dir/max(length(dir),1.);
		vec2 delta=p-start;
		float r=length(delta);
		float heat=1.-smoothstep(.48,1.,crater.w);
		float span=length(dir)*smoothstep(0.,.19,fissure.z);
		vec4 lava=vec4(0.);
		if(fissure.w>0.){
			vec2 lane=vec2(dot(delta,axis)/max(1.,span)*2.-1.,dot(delta,vec2(-axis.y,axis.x))/(fissure.w*2.22));
			lava=tile(lane,vec2(0.,1.));
		}
		vec4 rock=tile(delta/(crater.z*(.45+.65*smoothstep(0.,.15,fissure.z))),vec2(2.,0.));
		vec4 impact=mix(lava,rock,rock.a);
		impact.rgb*=.43+heat*(1.4+.25*sin(t*11.));
		impact.a*=1.-smoothstep(.77,1.,crater.w);
		result=mix(result,vec4(impact.rgb,1.),impact.a);
	}
	if(length(d)<224. && life>0.){
		vec4 ring=tile(spin(d,t*.55)/185.,vec2(1.,0.));
		vec4 counter=tile(spin(d,-t*.89)/116.,vec2(1.,0.));
		vec4 design=mix(ring,counter,counter.a);
		design.rgb*=vec3(1.7,.97,1.)*(.95+.22*sin(atan(d.y,d.x+.01)*6.-t*3.))*strength;
		if(player_ring)design.rgb=vec3(1.,.65,.22)*max(design.r,design.g);
		float ink=(1.-smoothstep(.32,1.,length(d/vec2(110.,77.))))*.67;
		result=mix(result,vec4(.032,.015,.028,1.),life*ink);
		result=mix(result,vec4(design.rgb,1.),design.a*life*.76);
		float ripple=abs(length(d)-walk*130.);
		result=mix(result,vec4(.046,.024,.04,1.),(1.-smoothstep(1.,7.,ripple))*step(.01,walk)*(1.-walk)*life);
	}
	if(pit.z>0.){
		vec2 q=(p-pit.xy/plane)/pit.z;
		float r=length(q);
		if(r*pit.z<opening*.93)discard;
		if(r<1.){
			vec4 rock=texture(blood,(vec2(1.5)+q*.489)/vec2(3.,2.));
			float hot=(1.-smoothstep(.0,.94,pit.w))*(.95+.17*sin(7.*t-15.*r));
			rock.rgb*=.6+hot*2.1;
			rock.rgb+=vec3(.47,.04,.006)*hot*pow(max(0.,1.-r*2.),3.);
			result=mix(result,vec4(rock.rgb,1.),rock.a*(1.-smoothstep(.77,1.,pit.w)));
		}
	}
	if(cut_count>0){
		float charcoal=0.;
		float fire=0.;
		float grain=fract(sin(dot(floor(p*.21),vec2(13.1,43.7)))*133.51);
		for(int i=0;i<cut_count;i++){
			vec2 offset=p-cuts[i].xy;
			vec2 axis=cuts[i].zw;
			float u=clamp(dot(offset,axis)/max(dot(axis,axis),.01),0.,1.);
			float dist=length(offset-u*axis);
			if(dist>37.)continue;
			float age=cut_age[i];
			float ragged=dist+grain*6.+sin(dot(p,vec2(.17,.09)))*2.;
			float fade=1.-smoothstep(2.35,3.55,age);
			charcoal=max(charcoal,(1.-smoothstep(10.,34.,ragged))*fade);
			float ember=(1.-smoothstep(2.,11.,ragged))*(.45+.55*grain);
			float edge=(1.-smoothstep(0.,4.,abs(ragged-13.)))*grain*.66;
			fire=max(fire,(ember+edge)*exp(-max(0.,age-.78*u)*1.6));
		}
		vec3 scar=vec3(.028,.009,.023)+vec3(2.45,.16,.032)*fire;
		scar+=vec3(.53,.32,.77)*smoothstep(.44,.94,fire);
		result=mix(result,vec4(scar,1.),charcoal);
	}
	if(result.a<.012)discard;
	ALBEDO=result.rgb;
	ALPHA=result.a;
}
