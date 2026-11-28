// Chão provisório dos blocos cinza: grade de 1 m com linha mais forte a cada 10 m (sem textura).
shader_type spatial;
render_mode cull_back;

uniform vec3 cor_base : source_color = vec3(0.42, 0.42, 0.40);
uniform vec3 cor_linha : source_color = vec3(0.30, 0.30, 0.29);
uniform vec3 cor_linha_10 : source_color = vec3(0.20, 0.20, 0.20);

varying vec3 pos_mundo;

void vertex() {
	pos_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float linha(vec2 p, float largura) {
	vec2 g = abs(fract(p - 0.5) - 0.5) / fwidth(p);
	return 1.0 - clamp(min(g.x, g.y) - largura, 0.0, 1.0);
}

void fragment() {
	vec2 p = pos_mundo.xz;
	vec3 cor = mix(cor_base, cor_linha, linha(p, 0.5));
	cor = mix(cor, cor_linha_10, linha(p / 10.0, 1.0));
	ALBEDO = cor;
	ROUGHNESS = 0.95;
}
