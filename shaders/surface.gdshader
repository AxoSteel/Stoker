shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
uniform sampler2D dirt : repeat_enable, filter_linear_mipmap;
uniform int kind = 0;
varying vec3 pos;
varying vec3 axis;
varying vec4 tint;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	axis = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	tint = COLOR;
	if (kind == 5) {
		VERTEX.x += max(0.,VERTEX.y)*sin(TIME*1.6+pos.x*.89+pos.z*.45)*.13;
		tint.rgb *= 0.52+VERTEX.y*.58;
	}
}

void fragment() {
	vec3 base = tint.rgb;
	ROUGHNESS = .91;
	vec3 a = abs(axis);
	vec2 uv = a.y > .65 ? pos.xz : vec2(a.x>a.z ? pos.z : pos.x, pos.y);
	float d = texture(dirt,uv*.094).r;
	float f = texture(dirt,uv*1.16).r;
	float broad = texture(dirt,uv*.026).r;
	float patina = d*.55 + f*.29 + broad*.16;
	if(kind==1) {
		// Crumbling asphalt, overgrown shoulders and worn paint.
		float x = min(abs(uv.x),abs(uv.y));
		float edge = x + d*2.6 + f*.48 + broad*3.;
		float verge = smoothstep(5.1,7.3,edge);
		base = mix(vec3(.275,.27,.25),mix(vec3(.24,.22,.15),vec3(.45,.405,.265),broad),verge);
		float paint = step(abs(x-2.85),.055) + step(x,.075)*step(.46,fract(max(abs(uv.x),abs(uv.y))*.17));
		base += vec3(.33,.31,.23)*paint*smoothstep(.35,.68,f)*step(.33,d);
		base *= .22 + patina*1.45 + (f-.5)*.8;
		float wet = (1.-smoothstep(.28,.337,d*.7+broad*.3+f*.08))*(1.-verge);
		ROUGHNESS -= wet*.79;
		base *= 1.-wet*.35;
	} else if (kind==5) {
		base *= .76 + broad*.52;
	} else {
		float stains = texture(dirt,uv*vec2(.23,.022)).r;
		base *= clamp(.16+patina*1.28+stains*.31,.31,1.52);
		if(kind==2) {
			vec2 brick = uv*vec2(2.14,5.6);
			brick.x += mod(floor(brick.y),2.0)*.5;
			vec2 line = abs(fract(brick)-.5);
			float mortar = smoothstep(.448,.485,max(line.x,line.y));
			base = mix(base,vec3(.51,.48,.41),mortar*.54);
			base *= .68+.57*texture(dirt,floor(brick)*.147).r;
		} else if (kind==3) {
			base *= .84+.13*sin(uv.x*38.);
			base=mix(base,vec3(.305,.17,.092),smoothstep(.54,.77,d*.36+stains*.64));
			ROUGHNESS = .63;
		} else if (kind==4) {
			base += vec3(.024,.022,.021)*step(.84,f);
			ROUGHNESS=.57;
		}
		base *= .62 + .38 * smoothstep(.0,1.35,pos.y);
	}
	ALBEDO = max(base,vec3(.01));
}
