shader_type canvas_item;
uniform float phase;
uniform float lean;
uniform float alpha=1.0;
void fragment(){
	vec2 q=UV;
	float w=(1.-q.y)*(1.-q.y);
	q.x-=lean*w;
	q.x+=.0035*w*sin(TIME*3.+phase+q.y*34.+q.x*18.);
	q.y+=.003*sin(TIME*2.1+phase+q.x*53.)*w;
	q.x+=w*.02*sin(TIME*1.7+phase+q.x*3.)+.003*sin(19.*q.y+TIME*3.0)*w;
	q.y+=w*.007*sin(TIME*2.1+q.x*17.);
	COLOR=texture(TEXTURE,q);
	COLOR.a*=alpha;
}
