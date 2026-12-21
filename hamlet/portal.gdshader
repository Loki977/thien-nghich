shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform vec4 tint : source_color;
uniform bool floor_ring;
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=atan(p.y,p.x+.00001);
	float t=TIME*1.6;
	float width=max(.012,fwidth(r));
	float d=abs(r-.82);
	float halo=.38*exp(-d*15.)+.76*(1.-smoothstep(.005,.016+width,d));
	float inner=1.-smoothstep(.004,.011+width,abs(r-.70));
	halo+=inner*(.47+.44*cos(3.*a-t));
	halo+=smoothstep(.955,1.,cos(a*16.+t))*(1.-smoothstep(.001,.12,abs(r-.87)))*.86;
	halo+=.16*(1.-smoothstep(.1,.81,r));
	vec3 color=tint.rgb*1.4+vec3(.24)*smoothstep(.96,1.35,halo);
	float alpha=halo;
	if(floor_ring){
		float sigil=abs(fract(a*2.54648+.5)-.5);
		float glyph=1.-smoothstep(.025,.06,abs(sigil+abs(r-.92)*2.4-.16));
		alpha+=glyph*.86;
		color=mix(color,vec3(1.,.76,.43),glyph);
	}
	if(!floor_ring){
		float arm=a*3.+10.*sqrt(r+.02)-t*1.65+.36*sin(13.*r-2.*a+t);
		float wisp=pow(.5+.5*cos(arm),5.);
		float dust=.5+.5*sin(arm*4.+2.*sin(7.*a+t)+25.*r);
		float disk=smoothstep(.115,.32,r)*(1.-smoothstep(.59,.85,r));
		vec3 space=vec3(.014,.003,.034)+disk*(vec3(.15,.024,.43)+vec3(.44,.18,.72)*wisp*(.47+.53*dust));
		space+=vec3(.68,.43,1.)*exp(-abs(r-.16)*42.)*(.55+.4*cos(a-t));
		vec2 grid=p*23.;
		vec2 cell=floor(grid);
		float seed=fract(sin(dot(cell,vec2(31.3,72.7)))*5637.);
		space+=disk*step(.89,seed)*(.6+.4*sin(t*2.+seed*120.))*exp(-length(fract(grid)-.5)*6.)*vec3(2.,1.8,3.);
		float edge=smoothstep(.77,.83,r);
		color=mix(space,color,edge)+.42*halo*color*(1.-edge)*smoothstep(.5,.8,r);
		alpha=mix(1.,halo,edge);
	}
	ALBEDO=color;
	ALPHA=clamp(alpha,0.,1.)*(1.-smoothstep(.93,1.,r));
}
