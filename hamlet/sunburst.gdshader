shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float intensity;
uniform float spread;
uniform float phase;

float hash1(float x){
	return fract(sin(x*12.9898)*1758.31);
}
// Soft angular lobes diverge from a shared source. Vary length and width independently.
float rays(float a,float count,float r,float focus){
	float u=a*count;
	float n=floor(u);
	float k=mod(n,count);
	float v=hash1(k+count);
	float d=(fract(u)-.24-.52*v)*focus;
	float beam=exp(-d*d*(.45+hash1(k+7.)));
	float extent=.38+.62*hash1(k+count*3.);
	return beam*(1.-smoothstep(.03,extent,r))*(.55+.45*v);
}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=atan(p.y,p.x+.00001)/TAU+.5;
	float twist=.012*phase+.008*sin(phase*2.+r*2.);
	float reach=r/(.70+.47*spread);
	float broad=rays(a+twist,17.,reach,4.4);
	float narrow=rays(a-twist*.5,41.,reach,7.);
	float silk=rays(a+twist*.35,83.,reach,6.);
	float dust=exp(-r*5.);
	float shafts=(broad*.66+narrow*.77+silk*.28)*exp(-reach*1.85);
	float core=exp(-r*34.)*2.8;
	vec3 honey=vec3(1.,.64,.21);
	vec3 pearl=vec3(1.,.93,.65);
	vec3 light=mix(honey,pearl,dust)*(shafts+.34*dust)+vec3(1.,.97,.84)*core;
	COLOR=vec4(light,intensity*(1.-smoothstep(.78,1.,r)));
}
