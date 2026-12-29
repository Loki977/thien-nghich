// Offline orthographic rendering. All surfaces, legs and the tail are evaluated
// in the same depth field so the near paw can occlude the chest as it swings.
shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform vec3 hip;
uniform vec3 neck;
uniform vec3 head;
uniform vec3 limb[16];
uniform vec3 spine[13];
uniform vec3 forward_view;
uniform vec3 right_view;
uniform vec3 up_view;
uniform vec3 pivot;
uniform vec2 head_yaw;
uniform vec2 head_pitch;
uniform float extent;
uniform float eyelid;
uniform float alert;
uniform float fluff;

float smooth_union(float a,float b,float k){
	float h=clamp(.5+.5*(b-a)/k,0.,1.);
	return mix(b,a,h)-k*h*(1.-h);
}
float egg(vec3 p,vec3 r){
	return (length(p/r)-1.)*min(r.x,min(r.y,r.z));
}
float bone(vec3 p,vec3 a,vec3 b,float r0,float r1){
	vec3 ab=b-a;
	float u=clamp(dot(p-a,ab)/max(dot(ab,ab),.00001),0.,1.);
	return length(p-(a+ab*u))-mix(r0,r1,u);
}
vec3 skull(vec3 p){
	vec3 q=p-head;
	q.xz=vec2(dot(q.xz,head_yaw),dot(q.xz,vec2(-head_yaw.y,head_yaw.x)));
	q.xy=vec2(dot(q.xy,head_pitch),dot(q.xy,vec2(-head_pitch.y,head_pitch.x)));
	return q;
}
// Move the tip sideways and taper its footprint to form a cupped ear.
float ear(vec3 q){
	float v=clamp((q.y-.32)/.58,0.,1.);
	vec2 center=vec2(-.025+.105*v,.405+.189*v);
	return length(vec3((q.xz-center)*vec2(1.65,1.),q.y-clamp(q.y,.32,.90)))-mix(.274,.045,v);
}
vec3 eye_shape(vec3 q){
	vec2 a=q.xz-vec2(.529,.302);
	return vec3(.85*a.x+.527*a.y,q.y+.04,-.527*a.x+.85*a.y);
}
float geometry(vec3 p){
	vec3 q=skull(p);
	q.z=abs(q.z);
	float d=egg(q,vec3(.64,.59,.705));
	d=smooth_union(d,egg(q-vec3(.21,-.206,.27),vec3(.438,.327,.423)),.095);
	d=smooth_union(d,ear(q),.072);
	float tuft=bone(q,vec3(.18,-.14,.57),vec3(.16,-.11,.79),.13,.012);
	tuft=min(tuft,bone(q,vec3(.18,-.24,.52),vec3(.17,-.29,.754),.105,.012));
	d=smooth_union(d,tuft,.045);
	d=smooth_union(d,egg(q-vec3(.589,-.22,.089),vec3(.115,.112,.143)),.046);
	d=min(d,egg(q-vec3(.685,-.167,0.),vec3(.046,.035,.063)));
	if(eyelid>.12){
		vec3 e=eye_shape(q);
		d=min(d,egg(e,vec3(.078,.201*eyelid,.166)));
	}
	float torso=bone(p,hip,neck,.403,.43);
	torso=smooth_union(torso,bone(p,neck,head,.435,.304),.16);
	vec3 bib=p-neck;
	bib.z=abs(bib.z);
	torso=smooth_union(torso,bone(bib,vec3(.21,.0,.16),vec3(.46,-.24,.265),.184,.021),.06);
	torso=smooth_union(torso,bone(bib,vec3(.18,-.07,.03),vec3(.382,-.463,.065),.21,.017),.08);
	for(int i=0;i<16;i+=4){
		float leg=bone(p,limb[i],limb[i+1],i<8?.169:.221,i<8?.126:.176);
		leg=smooth_union(leg,bone(p,limb[i+1],limb[i+2],i<8?.131:.16,.097),.056);
		leg=smooth_union(leg,bone(p,limb[i+2],limb[i+3],.103,.12),.028);
		leg=smooth_union(leg,egg(p-limb[i+3],vec3(.171,.12,.131)),.033);
		torso=smooth_union(torso,leg,.085);
	}
	float fur=3.;
	for(int i=0;i<12;i++){
		float u=float(i)/12.;
		float radius=.098+sin(u*2.9)*.05;
		fur=min(fur,bone(p,spine[i],spine[i+1],radius,radius+.012*cos(u*2.9)));
	}
	torso=smooth_union(torso,fur,.044);
	return smooth_union(d,torso,.052);
}
float shape2(vec2 p,vec2 a,vec2 b,float r){
	vec2 ab=b-a;
	return 1.-smoothstep(r-.006,r+.007,length(p-a-ab*clamp(dot(p-a,ab)/dot(ab,ab),0.,1.)));
}
float star(vec2 a){
	return pow(abs(a.x),.64)+pow(abs(a.y),.64);
}
float brush(vec3 p,vec3 n){
	vec3 q=skull(p);
	float side=sign(q.z);
	q.z=abs(q.z);
	vec3 sun=normalize(.68*forward_view-.62*right_view+.93*up_view);
	float lit=dot(n,sun);
	float rim=pow(1.-max(dot(n,forward_view),0.),2.);
	float key=.13+.13*smoothstep(.18,.28,lit)+.054*max(lit,0.);
	float pearl=.63+.245*smoothstep(-.22,-.13,lit)+.117*max(lit,0.);
	float color=key;
	float along=clamp(dot(p-hip,neck-hip)/dot(neck-hip,neck-hip),0.,1.);
	vec3 body=p-mix(hip,neck,along);
	float milk=1.-smoothstep(-.17,-.137,body.y+.055*sin(p.x*9.));
	milk=max(milk,smoothstep(.27,.30,p.x-neck.x+.27*abs(p.z)));
	float near_leg=2.;
	for(int i=0;i<16;i+=4){
		near_leg=min(near_leg,length(p-limb[i+3]));
	}
	milk=max(milk,1.-smoothstep(.216,.238,near_leg));
	float tip=length(p-spine[12]);
	milk=max(milk,1.-smoothstep(.325,.34,tip));
	milk=max(milk,1.-smoothstep(.016,.03,abs(tip-.465)));
	color=mix(key,pearl,milk);
	// A snowy pointed bib under the chin.
	if(p.y>neck.y-.42 && p.x>neck.x-.16 && p.y<head.y-.27){
		color=mix(color,pearl,smoothstep(.06,.09,p.x-neck.x-.38*abs(p.z)));
	}
	if(p.z<-.08 && p.y<hip.y-.25){color*=.76;}
	float radius=length(q/vec3(.64,.59,.705));
	if((radius<1.16 && q.y>-.55) || (q.y>.24 && abs(q.x)<.42) || (q.x>.48 && q.y>-.41 && q.y<.32)){
		color=key;
		float cheek=-.276+.18*pow(q.z/.73,2.)+.37*exp(-q.z*q.z*48.);
		float white=1.-smoothstep(cheek-.012,cheek+.012,q.y);
		if(q.x<-.11){white*=smoothstep(-.20,-.11,q.x);}
		color=mix(key,pearl,white);
		if(q.y>.387){
			float v=clamp((q.y-.383)/.475,0.,1.);
			float inner=abs(q.z-.414-.178*v)-.166*(1.-v);
			if(q.x>.087 && q.y>.409 && q.y<.862){
				color=mix(color,.68+.26*v,1.-smoothstep(-.012,.01,inner));
				if(inner<-.04){color=mix(color,.38,.8);}
			}
		}
		if(q.x>.28){
			float mark=star((q.zy-vec2(0.,.314))*vec2(1.25,1.));
			if(mark<.32){color=mix(.92,1.,lit);}
			if(abs(length((q.zy-vec2(.318,.227))*vec2(.57,1.))-.064)<.013 && q.y>.23){color=.88;}
			if(q.y<-.04 && q.y>-.19 && q.z>.49){
				float lines=abs(sin((q.z+.28*q.y)*68.));
				if(lines>.78){color=mix(color,.87,.7);}
			}
			vec3 e=eye_shape(q);
			vec2 uv=e.zy/vec2(.171,.21*max(.12,eyelid));
			float border=length(uv);
			if(eyelid<.16){
				if(abs(e.z)<.17 && abs(e.y-.035+.9*e.z*e.z)<.021){color=.96;}
			}else if(border<1.08){
				color=border>.968?.83:.045;
				if(border<.905){
					float iris=length(uv-vec2(-.02,.12));
					color=.028+.37*smoothstep(.41,.83,iris)*(1.-smoothstep(-.8,.43,uv.y));
					color+=.11*smoothstep(.1,.84,uv.y);
					if(length(uv-vec2(-.32*side,.38))<.253 || length(uv-vec2(.355*side,-.37))<.13){color=1.;}
					if(abs(iris-.832)<.031 && uv.y<-.43){color=.93;}
				}
			}
			vec2 m=q.zy;
			if(q.x>.605 && q.y<-.12){
				if(length((m-vec2(0.,-.17))*vec2(.68,1.))<.039){color=.074;}
				float smile=shape2(m,vec2(0.,-.19),vec2(0.,-.24),.012);
				smile=max(smile,shape2(m,vec2(0.,-.24),vec2(.054,-.282),.012));
				smile=max(smile,shape2(m,vec2(.054,-.282),vec2(.104,-.249),.011));
				color=mix(color,.085,smile);
				if(alert>.36 && length((m-vec2(0.,-.295))*vec2(.93,1.))<.072*alert){color=.06;}
			}
		}
	}
	if(dot(n,forward_view)<.085){return .075;}
	return clamp(color+rim*.48,0.,1.);
}

void fragment(){
	vec2 uv=(UV-.5)*vec2(1.,-1.)*extent;
	vec3 from=pivot+right_view*uv.x+up_view*uv.y+forward_view*3.;
	float depth=.25;
	vec3 pos=from;
	bool hit=false;
	for(int i=0;i<83;i++){
		pos=from-forward_view*depth;
		float dst=geometry(pos);
		if(dst<.002){hit=true;break;}
		depth+=dst*.88;
		if(depth>5.9){break;}
	}
	vec4 pixel=vec4(0.);
	if(hit){
		vec2 a=vec2(.003,0.);
		vec3 n=normalize(vec3(geometry(pos+a.xyy)-geometry(pos-a.xyy),geometry(pos+a.yxy)-geometry(pos-a.yxy),geometry(pos+a.yyx)-geometry(pos-a.yyx)));
		float tone=brush(pos,n);
		pixel=vec4(vec3(tone),1.);
	}
	COLOR=pixel;
}
