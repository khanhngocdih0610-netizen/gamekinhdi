shader_type canvas_item;
uniform sampler2D scr:hint_screen_texture,filter_linear;
uniform float grain=0.5; uniform float crt=0.4; uniform float vhs=0.4;
float h(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
	vec2 uv=SCREEN_UV;
	uv.x+=(h(vec2(floor(uv.y*180.0),floor(TIME*12.0)))-0.5)*0.004*vhs;
	float ab=0.003*vhs; // chromatic aberration
	vec3 c=vec3(texture(scr,uv+vec2(ab,0)).r,texture(scr,uv).g,texture(scr,uv-vec2(ab,0)).b);
	c=mix(c,vec3(dot(c,vec3(.3,.59,.11)))*vec3(1.08,1.02,0.78),0.55*vhs); // am vang-xam
	c=mix(c,c*0.8+0.08,vhs); // tuong phan thap
	c*=1.0-crt*0.18*step(0.5,fract(FRAGCOORD.y/4.0));
	c*=1.0-crt*dot(SCREEN_UV-0.5,SCREEN_UV-0.5)*1.6; // vignette
	c+=(h(SCREEN_UV+fract(TIME))-0.5)*0.22*grain;
	COLOR=vec4(c,1.0);
}
