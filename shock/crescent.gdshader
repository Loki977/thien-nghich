shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform float phase;
uniform bool armed;
uniform bool thrust;

float grain(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float noise_band(vec2 p) {
	vec2 cell=floor(p);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(grain(cell),grain(cell+vec2(1.,0.)),f.x),
		mix(grain(cell+vec2(0.,1.)),grain(cell+1.),f.x),f.y);
}

void fragment() {
	float x=UV.x;
	float y=(UV.y-.5)*3.2;
	float fade=smoothstep(0.,.13,phase)*(1.-smoothstep(.63,1.,phase));
	float flow=x*6.-phase*3.;
	float mist=noise_band(vec2(flow,y*12.+x*1.8));
	float hair=noise_band(vec2(flow*1.65,y*36.+x*4.));
	float profile=pow(max(0.,sin(pow(x,1.64)*3.14159)),.62);
	float distance_to_edge=abs(y+(mist-.5)*.22*(1.-x));
	// The front of the mesh already spans the blade. Only taper the wake.
	float blade=armed ? smoothstep(.56,.98,x) : 0.;
	float width=mix(profile*(.33+.23*mist),1.6,blade);
	float cut=distance_to_edge/(width+.012);
	float erosion=mix(smoothstep(.44,.7,mist*.39+hair*.46+x*.62-phase*.16),1.,blade);
	float core=(1.-smoothstep(.02,.27,cut))*smoothstep(.12,.62,x);
	float edge=(1.-smoothstep(.64,1.13,cut))*erosion;
	float wisps=(1.-smoothstep(.62,1.98,cut))*smoothstep(.49,.76,hair)*.9;
	float thread=abs(y+profile*(.74-.26*x)+.045*mist);
	wisps=max(wisps,(1.-smoothstep(.01,.055,thread))*smoothstep(.2,.62,mist)*profile);
	float bloom=exp(-distance_to_edge*3.7)*profile*.36;
	float slip=abs(y-profile*(.86+.12*mist));
	float filament=(1.-smoothstep(.008,.086,slip))*profile*smoothstep(.16,.47,x);
	float alpha=max(max(.73*edge,core),max(wisps,filament))+.63*bloom;
	vec3 ink=mix(pow(COLOR.rgb,vec3(2.1))*.61,COLOR.rgb*1.2,1.-smoothstep(.25,1.1,cut));
	ink=mix(ink,vec3(1.,1.,.99),max(core,.8*filament));
	if(armed){
		float ribbon=sin(x*13.-phase*9.+mist*.8)*profile;
		float ridge=thrust ? y-.27*ribbon : y+.46*profile+.13*ribbon;
		float silk=(1.-smoothstep(.025,.105,abs(ridge)))*smoothstep(.03,.54,x);
		float tip=exp(-12.*abs(1.-x)-2.*abs(y));
		ink=mix(ink,vec3(.96,1.,1.),min(1.,silk*.8+tip));
		alpha=max(alpha,silk*.87+tip*.8);
	}
	float cap=armed ? 1. : 1.-smoothstep(.987,1.,x);
	COLOR=vec4(ink,clamp(alpha,0.,1.)*fade*smoothstep(0.,.26,x)*cap);
}
