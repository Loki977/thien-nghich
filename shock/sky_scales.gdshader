shader_type canvas_item;
render_mode unshaded;
uniform float rise;
uniform float heat;
uniform float seconds;

void fragment(){
	// Atlas plates and crown only. Keep the eyes and ink strokes intact.
	if (abs(TEXTURE_PIXEL_SIZE.x - 1.0/86.0)<.00001 || abs(TEXTURE_PIXEL_SIZE.x - 1.0/42.0)<.00001) {
		vec3 pigment=COLOR.rgb;
		float light=dot(pigment,vec3(.54,.32,.14));
		float band=floor(light*8.)/8.;
		float gleam=smoothstep(.18,.57,light);
		float wave=.5+.5*cos(floor(FRAGCOORD.y*.33)*.061+seconds*6.);
		vec3 frost=vec3(.05,.12,.23)+vec3(.51,.84,1.)*band*1.65;
		frost+=vec3(.38,.64,.94)*gleam*(.45+.55*wave);
		vec3 ember=pigment+vec3(1.,.47,.07)*(band+.75*gleam);
		COLOR.rgb=mix(pigment,mix(frost,ember,heat),rise*.8);
	}
}
