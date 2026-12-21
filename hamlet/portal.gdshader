shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec4 tint : source_color;
uniform float charge;
float noise2(vec2 p){
	vec2 f=fract(p);
	vec2 j=floor(p);
	f=f*f*(3.-2.*f);
	vec4 h=fract(sin(dot(j,vec2(17.7,61.1))+vec4(0.,17.7,61.1,78.8))*4213.41);
	return mix(mix(h.x,h.y,f.x),mix(h.z,h.w,f.x),f.y);
}
uniform sampler2D glyphs : filter_linear_mipmap, repeat_disable;
void fragment(){
	vec2 p=UV;
	float r=length(p);
	float a=atan(p.x,-p.y+.00001);
	float grain=.53*noise2(p*10.)+.27*noise2(p*29.)+.2*noise2(p*99.);
	vec3 rock=COLOR.rgb*(.60+grain*.72);
	rock*=1.-.19*smoothstep(-.4,.9,p.y);
	rock*=1.-.20*exp(-abs(r-.671)*83.)-.14*exp(-abs(r-.902)*97.);
	rock*=.97+.075*sin(32.*grain+6.*p.x);
	rock=mix(rock,vec3(.12,.23,.19),.52*smoothstep(.63,.78,grain)*smoothstep(.38,.92,r));
	float angle=a*1.9098593;
	float lane=fract(angle+.5)-.5;
	float sector=mod(floor(angle+.5),12.);
	vec2 uv=vec2(lane*1.38,(r-.771)*3.8)+.5;
	uv.x+=(grain-.5)*.058;
	vec2 cell=vec2(sector,0.)+clamp(uv,.003,.997);
	float mark=textureLod(glyphs,cell/vec2(12.,1.),1.12).r;
	float lip=textureLod(glyphs,(cell-vec2(.024,.05))/vec2(12.,1.),1.18).r;
	rock+=vec3(.29,.21,.13)*max(0.,lip-mark);
	float circles=min(min(abs(r-.166),abs(r-.417)),min(abs(r-.651),abs(r-.90)));
	float spokes=abs(lane)*r*.523599;
	float groove=min(circles,max(spokes, r-.65));
	float star=abs(r-.116-.025*cos(6.*a));
	groove=min(groove,star);
	groove=min(groove,max(abs(r-.947)-.006,spokes-.009));
	float aa=max(.002,fwidth(r)*.58);
	float cut=1.-smoothstep(.004,.009+aa,groove);
	float lit=1.-smoothstep(charge*1.19-.19,charge*1.19+.01,r);
	float pulse=.5+.5*sin(TIME*2.2-r*9.);
	vec3 shine=mix(tint.rgb,vec3(1.,.69,.18),.65);
	vec3 channel=mix(vec3(.058,.103,.127),shine*(1.4+pulse*.36)+vec3(.37),lit);
	channel+=shine*(.18+.16*pulse)*(1.-lit);
	vec3 etch=mix(vec3(.18,.105,.048),vec3(1.65,1.3,.72),lit);
	ALBEDO=mix(mix(rock,channel,cut),etch,smoothstep(.06,.69,mark))+shine*lit*.38*exp(-groove*66.);
}
