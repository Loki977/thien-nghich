shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;

// The seam and the five spires follow the sword posts, even if the camera turns.
uniform float age;
uniform float surge;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;

float crest(float arc) {
	return pow(0.5+0.5*cos(arc*5.0),8.0);
}
void vertex() {
	float arc=UV.x*TAU;
	float peak=crest(arc);
	float rise=smoothstep(0.0,0.32,age);
	float wave=sin(arc*10.0-age*3.6)*0.21+sin(arc*15.0+age*3.0)*0.08;
	VERTEX.y+=UV.y*((4.6+peak*1.26+wave)*(0.09+0.91*rise)-5.0);
}
float thread(float distance_to_line, float width) {
	float aa=max(0.002, fwidth(distance_to_line)*0.70);
	return 1.0-smoothstep(width, width+aa,abs(distance_to_line));
}
void fragment() {
	float x=UV.x;
	float y=UV.y;
	float arc=x*TAU;
	float t=age;
	float peak=crest(arc);
	float lift=texture(field,vec2(x*7.0-t*0.05,y*0.28-t*0.38)).r;
	float mist=texture(field,vec2(x*13.0+0.03*t,y*0.48-t*0.56+lift*0.24)).r;
	float current=0.5+0.5*sin(arc*5.0-3.1*t+lift);
	float edge=exp(-y*6.0)+0.54*exp(-abs(y-0.94)*9.0);
	float strut=exp(-abs(sin(2.5*arc))*26.0);
	float silk=pow(0.5+0.5*cos(arc*85.0+mist*6.0-y*1.8),5.0);
	float power=0.89+0.34*current+0.32*surge+0.36*exp(-t*3.0);
	vec3 azure=mix(vec3(0.045,0.18,0.89),vec3(0.085,0.98,0.90),mist);
	vec3 col=azure*(0.115+0.41*edge+0.16*silk+0.27*peak+0.45*strut);
	col+=vec3(0.26,0.96,1.0)*pow(lift,3.0)*(0.44+0.34*sin(arc*5.0+t));
	// Paired filaments and a row of open gold lozenges along the rim.
	float rim=thread(y-0.948,0.011)+0.47*thread(y-0.865,0.004);
	float braid=thread(y-0.765-0.075*cos(arc*15.0-t*1.6),0.002);
	float mark=abs(fract(x*25.0+0.5)-0.5);
	float diamond=thread(mark*0.83+abs(y-0.54)-0.134,0.005);
	float knot=thread(mark*1.05+abs(y-0.54)-0.058,0.006);
	float moon=thread(y-0.16-0.1*cos(arc*10.0+2.8*t),0.004);
	col+=vec3(0.35,0.99,1.0)*(rim*1.2+moon*0.44+strut*0.68);
	col+=vec3(1.0,0.68,0.28)*(braid*0.78+diamond*(0.42+0.46*peak)+knot*(peak+0.14));
	col+=vec3(0.9,0.97,1.0)*exp(-abs(y-0.95)*43.0)*peak;
	float sweep=pow(0.5+0.5*cos(arc*5.0-t*3.6),9.0);
	col+=vec3(1.0,0.85,0.44)*sweep*(0.34+0.75*exp(-abs(y-0.94)*11.0));
	ALBEDO=col*power;
	ALPHA=(1.0-smoothstep(0.96,1.0,y))*(0.77+0.22*surge);
}
