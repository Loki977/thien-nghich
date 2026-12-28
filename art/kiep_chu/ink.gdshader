shader_type canvas_item;
// The same limited-value palette is used by the puppet and its skill sprites.
varying vec4 tone;
void vertex() { tone = COLOR; }
void fragment() {
	// Average a pixel footprint before reducing the palette. This keeps
	// engraved details from crawling when the head of the hammer rotates.
	vec2 x = dFdx(UV)*.30;
	vec2 y = dFdy(UV)*.30;
	vec4 c = (texture(TEXTURE,UV+x+y)+texture(TEXTURE,UV-x+y)+
		texture(TEXTURE,UV+x-y)+texture(TEXTURE,UV-x-y))*.25;
	// The joint atlas has a translucent paper matte between the inked pieces.
	if (textureSize(TEXTURE, 0).x == 1448) c.a = smoothstep(.796, .91, c.a);
	if (c.a < .12) discard;
	vec3 ink = clamp((c.rgb - .25) * 1.22 + .26, 0., 1.);
	ink = floor(ink * vec3(16., 14., 13.) + .5) / vec3(16., 14., 13.);
	COLOR = vec4(ink, smoothstep(.14, .83, c.a)) * tone;
}
