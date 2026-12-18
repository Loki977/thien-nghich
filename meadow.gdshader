shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float now;
uniform vec2 player;
varying float light;
void vertex(){
	vec2 at=VERTEX.xz*32.*vec2(1.,.76604444);
	vec2 wind=at*vec2(.009,.017);
	float wave=sin(now*2.1+wind.x+wind.y)+.42*sin(now*4.1+wind.y*2.2)+.18*sin(now*5.5+wind.x*3.);
	float height=UV.y/32.;
	float near_hero=1.0-smoothstep(6.0,52.0,distance(player,at));
	VERTEX.x+=height*(.34*wave+near_hero*sign(at.x-player.x)*.78);
	VERTEX.y-=height*(near_hero*.72+.078*abs(wave));
	VERTEX.z+=height*wave*.12;
	light=1.+.10*sin(wind.y*3.+now+wind.x)+.07*wave;
}
void fragment(){ALBEDO=COLOR.rgb*light*(.9+.10*cos(now*.028));}
