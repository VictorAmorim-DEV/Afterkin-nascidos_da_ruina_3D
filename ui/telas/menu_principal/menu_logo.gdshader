shader_type canvas_item;
// Logo AFTERKIN (M3D-02.5C1, refinamento): letras de osso que escurecem para ferrugem embaixo, desgaste nas bordas,
// um corte vermelho que atravessa o nome (a ruína) e um brilho frio que passa de tempos em tempos. Só leitura do
// glifo da fonte: nenhuma textura nova.

uniform vec2 tamanho = vec2(480.0, 110.0);             // px do rótulo (o script atualiza)
uniform float animar = 1.0;
varying vec2 local;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 15731.743);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	local = VERTEX / tamanho;
}

void fragment() {
	vec4 g = COLOR * texture(TEXTURE, UV);
	if (g.a <= 0.0) {
		discard;
	}
	float y = clamp(local.y, 0.0, 1.0);
	vec3 osso = vec3(0.90, 0.86, 0.78);
	vec3 ferrugem = vec3(0.55, 0.30, 0.17);
	vec3 c = mix(osso, ferrugem, smoothstep(0.35, 0.95, y));
	// desgaste: furinhos e arranhões finos
	float r = ruido(local * tamanho / 3.0) * 0.6 + ruido(local * tamanho / 11.0) * 0.4;
	float gasto = smoothstep(0.70, 0.80, r);
	c *= 1.0 - gasto * 0.55;
	float alfa = g.a * (1.0 - smoothstep(0.80, 0.86, r) * 0.85);
	// corte: uma linha irregular que desce pelo nome
	float linha = 0.56 - 0.10 * local.x + (ruido(vec2(local.x * 24.0, 3.0)) - 0.5) * 0.035;
	float dist = abs(local.y - linha) * tamanho.y;
	alfa *= smoothstep(0.6, 2.2, dist);
	c = mix(vec3(0.62, 0.10, 0.08), c, smoothstep(2.0, 5.0, dist));
	// brilho frio que atravessa a cada ~8 s
	float ciclo = fract(TIME * animar / 8.0) * 2.2 - 0.6;
	float faixa = smoothstep(0.08, 0.0, abs(local.x - ciclo - (1.0 - y) * 0.15));
	c += vec3(0.55, 0.60, 0.65) * faixa * 0.28 * animar;
	COLOR = vec4(c, alfa);
}
