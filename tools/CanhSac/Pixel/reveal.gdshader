shader_type canvas_item;
render_mode unshaded;
uniform vec2 hero;
varying vec2 local;
void vertex(){ local=VERTEX; }
void fragment(){
	if (TEXTURE_PIXEL_SIZE.x < .001){
		float d=length((local-hero)/vec2(77.,123.));
		COLOR.a*=mix(.17,1.,smoothstep(.59,1.15,d));
	}
}
