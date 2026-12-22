shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform float strike=0.;

void fragment() {
	vec2 p=floor(UV*256.)/128.-1.;
	float r=length(p);
	float a=atan(p.y,p.x+.0001);
	float t=TIME*2.;
	float phase=a*4.+r*11.-3.*t+.4*sin(6.*a-t*2.);
	float arms=pow(.5+.5*cos(phase),7.);
	float wave=.53+.04*sin(t+5.*a);
	float mist=exp(-9.*abs(r-wave))*arms;
	float rim=exp(-130.*abs(r-.82))+.5*exp(-77.*abs(r-.88));
	float teeth=smoothstep(.92,1.,cos(a*20.+t))*exp(-16.*abs(r-.84));
	float foam=exp(-84.*abs(r-.68+.06*sin(4.*a-t*3.)));
	float intensity=arms*4.*r*(1.-r)+mist+rim+teeth+foam;
	vec3 ink=mix(vec3(.075,.015,.23),vec3(.37,.16,.94),smoothstep(.0,.76,intensity));
	vec3 fire=mix(vec3(.37,.95,1.),vec3(1.,.27,.12),strike);
	ALBEDO=mix(ink,fire,smoothstep(.6,1.25,intensity))+vec3(.51,.33,.14)*teeth;
	ALPHA=(1.-smoothstep(.86,1.,r))*clamp(.22+.74*intensity+.13*strike,.0,.96);
}
