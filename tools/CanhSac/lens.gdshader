shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_view:hint_screen_texture,repeat_disable,filter_linear;
uniform vec2 center;
uniform vec2 dimensions;
uniform float stage;
uniform float strength;
void fragment(){
	vec2 delta=(SCREEN_UV-center)*dimensions;
	delta.y*=1.5;
	float r=length(delta);
	float edge=r-stage;
	float mask=1.-smoothstep(.015,.16,abs(edge));
	vec2 travel=normalize(delta+vec2(.0001))*mask*sin(edge*36.)*strength;
	COLOR=textureLod(screen_view,SCREEN_UV+travel,0.);
}
