shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float phase;
uniform float night=0.;
uniform float charge;
void fragment(){
	vec2 p=floor((UV-.5)*vec2(168.,156.))+.5;
	float t=phase*6.283185;
	vec3 light=vec3(0.);
	// Each band has its own rising spark and a curved trail.
	for(int layer=0;layer<4;layer++){
		float k=float(layer);
		float y=p.y+phase*156.+k*31.;
		float seed=floor(y/39.)+k*4.;
		float u=mod(y,39.)-19.5;
		float phi=t*(1.+mod(k,2.))+seed*1.5707963+k*2.3;
		float x=(mod(k,2.)*2.-1.)*(44.+18.*sin(phi+p.y*.037));
		vec2 d=vec2(p.x-x,u);
		float fade=(1.-smoothstep(48.,76.,abs(p.y)))*(.62+.38*sin(phi*3.));
		float spark=exp(-length(d)*.34)+step(abs(d.x)+abs(d.y)*.48,1.45);
		float tail=exp(-abs(d.x)*1.1-abs(u)*.16)*step(0.,u);
		light+=mix(vec3(1.,.54,.11),vec3(.31,.89,1.),step(2.,k))*fade*(spark+.58*tail);
	}
	float rim=exp(-abs(abs(p.x)-28.)*.083)*(1.-smoothstep(27.,50.,abs(p.y-20.)));
	vec2 lamp=vec2(abs(p.x)-46.,p.y+20.);
	float fire=exp(-length(lamp)*.088)*night*(1.+.09*sin(t*7.));
	light+=vec3(1.,.46,.08)*fire*1.7;
	light+=vec3(.9,.48,.09)*night*.26*exp(-abs(p.y+36.)*.16)*(1.-smoothstep(28.,41.,abs(p.x)));
	ALBEDO=(light+vec3(1.,.55,.16)*rim*(.18+.055*sin(3.*t+p.y*.17)))*(1.+charge);
	float peak=max(ALBEDO.r,max(ALBEDO.g,ALBEDO.b));
	ALPHA=min(1.,peak);
	ALBEDO/=max(.001,ALPHA);
}
