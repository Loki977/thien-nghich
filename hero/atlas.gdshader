shader_type canvas_item;
render_mode unshaded;
uniform sampler2D regions : filter_nearest, repeat_disable;
uniform sampler2D banks : source_color, filter_linear, repeat_disable;
uniform int unlocked;
uniform int reveals;
uniform int hovered;
uniform float lift;
uniform float elapsed;

int region(vec2 uv) {
	return int(texture(regions,uv).r*255.0+.5);
}

void fragment() {
	vec2 p=UV;
	vec2 px=vec2(1./1200.,1./675.);
	vec2 raised=p+vec2(0.,lift*11.)*px;
	bool front=hovered>=0 && region(raised)==hovered && raised.y<1.;
	vec2 uv=front ? raised : p;
	int id=region(uv);
	int bit=1<<id;
	float height=front ? lift : 0.;
	// Sample in fixed pixel clusters. The silhouette always uses the same
	// unshifted region mask as the mouse picker.
	vec2 grid=vec2(880.,495.);
	vec2 pixel=(floor(uv*grid)+.5)/grid;
	vec3 land=texture(TEXTURE,pixel).rgb;
	float fog=0.;
	vec3 cloud=vec3(0.);
	bool locked=(unlocked & bit)==0;
	bool opening=(reveals & bit)!=0 && elapsed<2.4;
	if (locked || opening) {
		float progress=opening ? smoothstep(.0,2.4,elapsed) : 0.;
		float wave=sin(TIME*.24+pixel.y*8.);
		vec2 wind=vec2(.016*wave,.004*sin(TIME*.29+pixel.x*7.));
		vec2 drift=vec2(progress*.043,-progress*.021);
		vec3 high=texture(banks,pixel*.89+.055+wind+drift).rgb;
		vec3 low=texture(banks,pixel*.86+.07-wind*.65-drift).rgb;
		float crest=smoothstep(.67,.9,high.g);
		cloud=mix(low*vec3(.91,.98,1.065),high*vec3(1.03,1.035,1.04),crest);
		float density=clamp((cloud.g-.51)*1.83,0.,1.);
		float opening_edge=mix(-.18,1.18,progress);
		fog=smoothstep(opening_edge-.16,opening_edge+.16,density);
		fog*=mix(.86,1.,density);
		land+=vec3(.17,.13,.07)*4.*fog*(1.-fog);
	}
	vec3 pigment=mix(land,cloud,fog);
	pigment=floor(pigment*34.+.5)/34.;
	float seam=0.;
	float halo=0.;
	for(int i=0;i<8;i++){
		float t=float(i)*.785398;
		vec2 step_uv=vec2(cos(t),sin(t))*px;
		if(region(uv+step_uv*1.55)!=id)seam+=.38;
		if(height>0. && region(uv+step_uv*8.)!=id)halo+=.22;
	}
	pigment*=1.-mix(.17,.015,fog)*min(seam,1.);
	if(!front && id==hovered)pigment=mix(pigment,vec3(.13,.105,.09),.39*lift);
	pigment+=height*(pigment*.085+vec3(.98,.70,.27)*(min(1.,seam)*.97+halo*.41));
	COLOR=vec4(pigment,1.);
}
