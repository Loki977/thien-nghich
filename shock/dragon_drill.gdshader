shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float seconds;
uniform float strength;

void vertex(){
	float t=UV.y;
	float helix=UV.x*TAU*4.0-t*29.0;
	float ridge=pow(0.5+0.5*cos(helix),3.3);
	float serration=pow(.5+.5*cos(UV.x*TAU*16.0+5.0*t),4.0);
	VERTEX.xz*=1.+.21*ridge+.11*ridge*serration;
	VERTEX.y+=t*t*t*(.14*serration+.06*ridge);
}

void fragment(){
	float y=UV.y;
	float t=seconds;
	float x=UV.x*TAU;
	float ash=texture(field,vec2(UV.x*3.,y*.76+t*.36)).r;
	float flow=texture(field,vec2(UV.x*6.-t*.48,y*1.45+t*.77)).r;
	float helix=x*4.-y*29.;
	float blade=0.5+0.5*cos(helix);
	float vein=abs(sin(.5*helix+.27*ash));
	float lava=exp(-vein*10.)+.12*blade+pow(flow,5.)*1.4;
	vec3 metal=mix(vec3(.085,.024,.066),vec3(.42,.25,.29),blade*ash);
	vec3 fire=mix(vec3(1.,.105,.006),vec3(1.,.86,.27),smoothstep(.08,.96,lava));
	float fault=exp(-abs(ash-.53)*68.)*smoothstep(.39,.58,flow);
	vec3 col=metal+fire*(lava*1.5+fault*.86);
	col+=vec3(1.,.35,.012)*pow(1.-y,3.);
	col+=vec3(1.,.96,.42)*exp(-abs(sin(.5*helix))*47.);
	ALBEDO=col;
	ALPHA=strength*(1.-smoothstep(.85,1.,y));
}
