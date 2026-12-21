shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float phase;
uniform float age;
varying float opacity;
void vertex() {
	float t = age*.84+phase;
	opacity = smoothstep(-.62,.79,sin(t*.84+.24*sin(t*1.7)));
	VERTEX.x += UV.y*UV.y*.45*sin(t*2.1+UV.y*6.);
	VERTEX.y += .38*sin(t*1.7);
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
float oval(vec2 p,vec2 r){
	return 1.-smoothstep(.82,1.,length(p/r));
}
void fragment(){
	vec2 q=floor(UV*vec2(52.,88.))/vec2(52.,88.);
	float t=age+phase;
	float y=q.y;
	float x=q.x-.5+.034*sin(6.*y+t);
	float hem=sin(81.*x+4.*y+t*2.)*.06+.04*sin(140.*x-y*8.);
	float veil=oval(vec2(x,y-.28),vec2(.151,.19));
	float face=oval(vec2(x,y-.269),vec2(.096,.096));
	float hair=oval(vec2(abs(x)-.116,y-.38),vec2(.053,.22));
	float arms=oval(vec2(abs(x)-.205+.054*cos(y*8.),y-.49),vec2(.098,.21+hem));
	float gown=oval(vec2(x,y-.6),vec2(.204+.043*sin(11.*y),.275+hem));
	float body=max(arms,gown);
	float silk=.64+.22*cos(72.*x+6.*y+sin(t+y*7.));
	vec3 light=vec3(.42,.95,.94);
	vec3 shade=mix(vec3(.14,.22,.43),light,silk);
	shade=mix(shade,vec3(.075,.038,.16),max(hair,veil));
	shade=mix(shade,vec3(.82,.96,.97),face);
	float eyes=oval(vec2(abs(x)-.04,y-.266),vec2(.023,.019));
	shade=mix(shade,vec3(.18,.016,.21),eyes);
	float aura=exp(-length(vec2(x,y-.42))*5.);
	ALBEDO=shade+light*aura*.46;
	ALPHA=opacity*min(.86,max(max(veil,hair),body)*(.94-smoothstep(.39,.93,y)*.87)+aura*.36);
}
