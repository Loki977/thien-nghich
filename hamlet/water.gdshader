shader_type spatial;
uniform vec3 daylight=vec3(1.);
render_mode unshaded,cull_disabled,depth_draw_always;

uniform float clock;
uniform vec4 wake;
uniform vec3 pulse;
uniform vec3 element_light;
uniform vec3 element_at;
uniform vec3 pulse_at;

float crest(vec2 p){
	if(wake.w<=0.)return 0.;
	float d=length(p-wake.xy);
	float phase=(d-(1.-wake.w)*wake.z*1.25);
	float waves=sin(phase*9.)*exp(-abs(phase)*2.4);
	return waves*wake.w;
}
uniform vec4 pit;
uniform float field_scale;
uniform vec2 sanctuary = vec2(0.);
uniform vec2 jade_pond;
uniform bool village_stream=false;
uniform vec2 cascade_base;
uniform int falls;
uniform vec2 extent;
uniform float focus_depth;
uniform sampler2D depth_map : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 plunge;
varying vec3 wp;
varying float drop;

float rand(vec2 p){
	vec3 q=fract(p.xyx*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
	vec2 a=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(rand(a),rand(a+vec2(1.,0.)),f.x),mix(rand(a+vec2(0.,1.)),rand(a+1.),f.x),f.y);
}

// Soft facets of submerged cobbles. Only the refraction moves, never the bed.
vec2 cobbles(vec2 p){
	vec2 tile=floor(p);
	float d1=4.,d2=4.,id=0.;
	for(int y=-1;y<=1;y++){
		for(int x=-1;x<=1;x++){
			vec2 n=vec2(float(x),float(y));
			vec2 h=tile+n;
			float r=rand(h);
			vec2 offset=n+.16+.68*vec2(r,rand(h+22.3))-fract(p);
			float d=dot(offset,offset);
			if(d<d1){ d2=d1; d1=d; id=r; }
			else { d2=min(d2,d); }
		}
	}
	return vec2(id,smoothstep(.0,.21,d2-d1));
}

float stream_axis(float z){
	return (553.+10.*sin((z-224.)*.027)+4.*sin((z-224.)*.075))*.125;
}

vec3 water_detail(vec2 flow,float t){
	float swell=noise(flow*vec2(1.43,.82)+vec2(0.,-.13*t));
	float chop=noise(flow*vec2(3.6,2.4)+swell+.19*t);
	float ripple=noise(flow*vec2(4.7,10.)+chop-.34*t);
	return vec3(swell,chop,ripple);
}

// Small schools orbit the shrine. The fins and tail follow each turn.
vec3 koi(vec3 water, vec2 q, float t, float phase){
	float angle=t*.43+phase;
	vec2 tangent=vec2(cos(angle),sin(angle));
	vec2 normal=vec2(-tangent.y,tangent.x);
	vec2 v=q+normal*(3.2+sin(phase)*1.28);
	vec2 f=vec2(dot(v,tangent),dot(v,normal));
	f.y+=.16*max(-f.x,0.)*sin(6.*t+phase+f.x*3.);
	float body=length(f*vec2(1.55,4.3));
	float tail=length(vec2(f.x+.69,abs(f.y)-.11)*vec2(4.7,9.));
	float fins=length(vec2(f.x-.16,abs(f.y)-.21)*vec2(6.,8.));
	float fish=1.-smoothstep(.85,1.1,min(body,min(tail,fins)));
	vec3 scales=mix(vec3(1.,.23,.032),vec3(1.,.84,.53),step(.37,sin(f.x*11.+phase+f.y*5.)));
	return mix(water,scales,fish*(.53+.22*sin(angle+phase)));
}

void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	drop=0.;
	if(falls==0){
		if(village_stream){
			// Keep the lake and its floating plants at -6. The channel descends
			// continuously from the waterfall to the lake, including under the bridge.
			float z=wp.z*4.64;
			float channel=1.-smoothstep(3.5,6.,abs(wp.x-stream_axis(z)));
			VERTEX.y+=1.65*channel*(1.-smoothstep(60.,306.,z));
		}
		VERTEX.y+=.56*crest(wp.xz);
		VERTEX.y+=.13*sin(clock*2.2-wp.z*1.3+wp.x*.85)+.07*cos(1.83*wp.x-clock*1.5);
	}else{
		drop=clamp(.5+VERTEX.z/extent.y,0.,1.);
		float t=sqrt(drop);
		float rough=sin(wp.x*6.+clock)+.57*sin(wp.x*13.1+clock*2.);
		VERTEX.y+=min(extent.y*.13,14.)*(t-.42)+rough*(.55+t)+sin(5.*wp.y+clock*12.)*.34;
		VERTEX.x+=VERTEX.x*(.16*t+.036*rough)+.45*sin(wp.y+clock)*drop;
		VERTEX.z+=sin(wp.x*2.2)*1.63;
	}
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment(){
	float t=clock;
	vec2 p=wp.xz;
	if(falls==0 && pit.z>0. && distance(p,pit.xy)<pit.z) discard;
	vec3 foam_color=vec3(.91,.988,1.);
	vec3 col;
	if(falls==1){
		float x=wp.x*4.+.19*sin(wp.y*1.7+t);
		float y=wp.y+t*5.6;
		float stream=noise(vec2(x,y*.28))*.51+noise(vec2(x*3.1,y*.93))*.27+noise(vec2(x*.39,y*.17))*.22;
		float foam=max(1.-smoothstep(.0,.16,drop),smoothstep(.61,.96,drop));
		float edge=abs(UV.x-.5)*2.;
		if(edge>.83 && stream<.28+1.3*(edge-.83)) discard;
		vec3 base=mix(vec3(.17,.31,.43),vec3(.53,.78,.86),smoothstep(.19,.74,stream));
		col=mix(base,foam_color,smoothstep(.43,.76,stream+.35*foam+.09*edge));
	}else{
		float z=textureLod(depth_map,SCREEN_UV,0.).r;
		vec3 ndc=vec3(SCREEN_UV,z)*2.-1.; // Compatibility renderer
		vec4 bed=INV_PROJECTION_MATRIX*vec4(ndc,1.);
		float depth=max(0.,VERTEX.z-bed.z/bed.w)*abs(INV_VIEW_MATRIX[2].y);
		// Cross-stream coordinate follows layout.stream(), then opens into the lake.
		float zmap=p.y*4.64;
		float center=stream_axis(zmap);
		float width=3.2;
		float end_fade=1.-smoothstep(280.,328.,zmap);
		if(field_scale>0.){
			zmap/=field_scale;
			center=(310.-34.*clamp((zmap-121.)*.01,0.,1.)+max(0.,zmap-234.)*.28)*field_scale*.125;
			width=(41.+13.*sin(zmap*.055))*field_scale*.125;
			end_fade=smoothstep(55.,93.,zmap)*(1.-smoothstep(298.,344.,zmap));
		}
		float across=p.x-center;
		float river=(1.-smoothstep(width,width+2.2,abs(across)))*end_fade;
		vec2 q=vec2(p.x-center,p.y);
		vec2 velocity=mix(vec2(.12,.047),vec2(0.,1.25),river);
		vec2 flow=q-velocity*t;
		// Blend samples rather than speeds. A varying speed times elapsed
		// time compresses the transition into tighter stripes every minute.
		if(village_stream) flow=q-vec2(0.,1.25)*t;
		vec3 detail;
		if(village_stream && river<1.){
			vec2 pool_flow=p-vec2(.12,.047)*t;
			detail=water_detail(pool_flow,t);
			if(river>0.) detail=mix(detail,water_detail(flow,t),river);
			else flow=pool_flow;
		}else{
			detail=water_detail(flow,t);
		}
		float swell=detail.x;
		float chop=detail.y;
		float ripples=detail.z;
		float wave=.54*swell+.32*chop+.14*ripples;
		vec2 refract_p=p+.22*(vec2(chop,ripples)-.5);
		vec2 stone=cobbles(refract_p*vec2(2.1,2.45));
		float sun=smoothstep(.32,.72,noise(p*.119+vec2(.02*t,.011*t))+.14*sin(p.y*.53));
		float shallow=1.-smoothstep(.09,1.52,depth*.86+.43*noise(p*.59));
		vec3 bed_tone=mix(vec3(.20,.25,.31),vec3(.67,.62,.50),.20+.50*stone.x+.32*shallow);
		bed_tone*=.73+.27*stone.y;
		vec3 pool=mix(vec3(.15,.235,.328),vec3(.32,.472,.525),.23+.4*sun+.24*wave);
		col=mix(pool,bed_tone,.22+.31*shallow+.13*sun);
		col*=vec3(.94,.96,.99)+vec3(.16,.11,.06)*sun;
		// Broken crossing caustics and drifting patches of sky.
		vec2 light=refract_p*vec2(5.1,5.8)+vec2(swell,chop)*4.;
		float caustic=abs(sin(light.x+light.y+.92*t)+cos(light.x-light.y-.62*t));
		col+=vec3(.068,.101,.111)*(1.-smoothstep(.01,.21,caustic))*(.18+.82*sun);
		col+=vec3(.183,.208,.237)*smoothstep(.60,.80,wave+.09*chop);
		col+=vec3(.15,.18,.19)*(wave-.48);
		// Contact lines at the true depth discontinuities of rocks, banks and posts.
		float contact=1.-smoothstep(.035,.115+.19*wave,depth);
		float lace=(1.-smoothstep(.0,.037,abs(depth-.24-.14*sin(8.*swell+2.2*t))))*smoothstep(.43,.68,chop);
		vec2 impact=(p-plunge)*vec2(.63,1.);
		float radius=length(impact);
		if(field_scale>0.){
			vec2 under=p-cascade_base;
			radius=length(vec2(max(abs(under.x)-5.,0.),under.y));
		}
		float rings=sin(15.*radius-t*6.+4.*chop);
		float whitewater=1.-smoothstep(.51,1.7,radius+.32*chop);
		whitewater+=.36*smoothstep(.64,.98,rings)*(1.-smoothstep(1.15,2.7,radius));
		float flecks=smoothstep(.71,.87,.45*chop+.55*ripples)*river;
		vec2 petal=flow*vec2(1.2,.94);
		vec2 leaf=fract(petal)-.5;
		float color=rand(floor(petal));
		float angle=t*1.87+color*41.;
		leaf=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)))*leaf;
		float drifting=(1.-smoothstep(.045,.073,length(leaf*vec2(1.,2.1))))*step(.885,color)*river;
		col=mix(col,mix(vec3(.92,.46,.18),vec3(.88,.84,.24),rand(floor(petal)+4.)),drifting);
		float foam=contact*(.5+.56*chop)+.67*lace+whitewater*(.38+.78*wave)+.72*flecks;
		foam+=max(.0,crest(p))*(.72+.73*chop);
		if(sanctuary.x>0.){
			vec2 shrine=p-vec2(466.,196.)*sanctuary;
			float flicker=noise(vec2(p.x*.87,floor(p.y*9.)+t*1.7));
			float ripple=(flicker-.5)*1.23+(chop-.5)*.62;
			float band=abs(shrine.x+ripple);
			float reflections=exp(-abs(band-7.82)*1.45)+.54*exp(-abs(band-2.85)*1.9);
			float red=exp(-abs(band-10.3)*.87);
			float bloom=exp(-abs(shrine.y-11.)*.092);
			vec3 depths=mix(vec3(.033,.102,.183),vec3(.045,.38,.39),wave*.65+shallow*.36);
			col=mix(depths,vec3(.3,.5,.69),.38*sun*chop);
			col+=vec3(1.,.42,.08)*(reflections+red*.43)*bloom*(.18+1.84*smoothstep(.38,.86,flicker));
			float glade=exp(-abs(p.x-196.*sanctuary.x+ripple)*.32);
			col+=vec3(.73,.51,.32)*glade*smoothstep(.5,.94,flicker);
			float mirror=noise(p*vec2(.145,.055)+ripple*.17);
			float ribbon=noise(p*vec2(.53,8.1)+vec2(t*.17,-t*.7)+swell*.3);
			col+=vec3(.16,.26,.39)*smoothstep(.44,.91,mirror)*(.65+ribbon*.6);
			col+=vec3(.24,.36,.43)*smoothstep(.78,1.,ribbon)*sun;
			col*=.82+.18*ribbon;
			vec2 pool=vec2(abs(shrine.x)-11.6,shrine.y-9.);
			if(dot(pool,pool)<33.){
				pool.y+=ripple*.15;
				float turn=sign(shrine.x)*1.83;
				col=koi(col,pool,t,turn);
				col=koi(col,pool,t,turn+1.2);
				col=koi(col,pool,t,turn+1.87);
			}
			foam*=.24;
		}
		if(jade_pond.x>0.){
			// Sheltered water carries the silhouette of the pavilion and warm lanterns.
			vec2 local=p-jade_pond;
			float ripple=noise(vec2(p.x*.72,p.y*8.-t*.69));
			vec3 jade=mix(vec3(.046,.224,.241),vec3(.28,.57,.50),wave*.68+shallow*.39);
			jade+=vec3(.19,.17,.14)*sun*smoothstep(.34,.94,ripple);
			float distance_to_bank=abs(local.y-52.);
			float shade=1.-smoothstep(.6,3.5,distance_to_bank);
			float pavilion=1.-smoothstep(1.5,4.3,abs(local.x+.53*(ripple-.5))+abs(local.y-2.)*.32);
			jade*=1.-.36*pavilion-.16*shade;
			float gold=exp(-abs(abs(local.x+ripple*.48)-2.1)*4.)*exp(-abs(local.y-3.1)*.55);
			jade+=vec3(1.,.54,.18)*gold*smoothstep(.42,.79,ripple);
			if(length(local-vec2(3.,5.))<6.){
				jade=koi(jade,local-vec2(3.,5.),t,.3);
				jade=koi(jade,local-vec2(3.,5.),t,2.7);
			}
			col=mix(jade,col,.12);
			foam*=.14;
		}
		if(village_stream){
			vec3 jade=mix(vec3(.045,.29,.34),vec3(.38,.82,.73),clamp(.65*shallow+.34*wave,0.,1.));
			col=mix(col,jade,.58);
			foam*=.76;
		}
		col=mix(col,foam_color,clamp(foam,0.,1.));
		// Sparse pin lights fade in and out rather than sparkling every pixel.
		vec2 cell=(village_stream?p-vec2(.12,.047)*t:flow)*1.68;
		float glint=rand(floor(cell));
		vec2 ray=abs(fract(cell)-.5);
		float flash=smoothstep(.77,1.,sin(t*3.7+glint*131.))*step(.57,glint);
		float star=exp(-23.*length(ray))+.51*exp(-7.*(ray.x+ray.y)-76.*min(ray.x,ray.y));
		col+=star*flash*(.82+sun)*vec3(1.,.99,.86);
	}
	float mist=smoothstep(4.,49.,-VERTEX.z-focus_depth);
	vec2 off=wp.xz-pulse_at.xz;
	vec2 hit=wp.xz-element_at.xz;
	vec3 radiance=pulse*exp(-dot(off,off)*.029)+element_light*exp(-dot(hit,hit)*.033);
	ALBEDO=mix(col,sanctuary.x>0.?vec3(.12,.28,.34):vec3(.73,.79,.84),mist*.78);
	ALPHA=1.;
	ALBEDO*=daylight;
	ALBEDO+=(vec3(1.)-exp(-radiance*1.3))*(.57+col*.86);
}
