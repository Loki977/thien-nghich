shader_type canvas_item;
render_mode unshaded;
// Cover only the opaque texels of the actual animated actor. The floor line
// remains continuous through transparent gaps in cape, sleeve and ponytail.
uniform sampler2D silhouette : filter_nearest, repeat_disable;
uniform vec2 feet;
uniform vec4 actor_rect = vec4(128.,168.,256.,224.);
uniform float pixels;
void fragment(){
	vec2 p=(SCREEN_UV*vec2(1440.,810.)-feet)/max(pixels,.01);
	vec2 sample_at=(p+actor_rect.xy)/actor_rect.zw;
	if(all(greaterThanEqual(sample_at,vec2(0.))) && all(lessThanEqual(sample_at,vec2(1.)))){
		COLOR.a*=1.-texture(silhouette,sample_at).a;
	}
}

