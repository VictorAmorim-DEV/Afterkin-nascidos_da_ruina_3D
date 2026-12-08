shader_type canvas_item;
// Fundo do menu principal (M3D-02.5C1, rev. 4, playtest de 07/12/2026): a vila costeira como CENÁRIO VIVO, sem
// presenças improvisadas (olhos, lanternas, vultos foram retirados: sem arte própria, liam como truque). Um vento só,
// a brisa do mar (de cima à direita para baixo à esquerda), move tudo de forma coerente:
//   folhagem, palmeiras e mato balançando com rajadas que atravessam a cena, e as folhas tremulando;
//   o pano vermelho da torre e a lona da barraca ondulando presos pela borda de cima;
//   papéis soltos rolando pela rua nas rajadas, com sombra no chão;
//   chama de verdade no tambor, luz que pulsa no entorno, fumaça que sobe e deita com o vento;
//   mar ondulando com brilhos correndo para a praia; neblina baixa em duas camadas; sombras de nuvens passando;
//   câmera lenta (o script) e parallax leve com o mouse.
// Coordenadas em UV da arte-chave (1672×941). PROVISÓRIO: o cenário 3D troca este nó.

uniform sampler2D cidade : filter_linear, repeat_disable;
uniform vec2 tamanho = vec2(1920.0, 1080.0);          // px do retângulo (o script atualiza)
uniform vec2 tam_cidade = vec2(1672.0, 941.0);
uniform vec2 parallax = vec2(0.0);                     // -1..1, segue o mouse devagar
uniform vec3 camera = vec3(0.0, 0.0, 1.075);           // deriva (UV) e aproximação, calculadas pelo script
uniform float animar = 1.0;                            // 0 = parado (capturas, testes e opção do jogador)
uniform float tempo = 0.0;                             // relógio do menu (o script; para quando a animação para)
uniform vec2 fogo = vec2(0.80, 0.435);                 // boca do tambor com fogo

const vec2 VENTO = vec2(-0.82, 0.57);                  // brisa do mar: para a esquerda e para baixo na imagem

// hash sem seno (estável em precisão: o de seno fazia blocos retangulares na neblina)
float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) {
		s += a * ruido(p);
		p *= 2.03;
		a *= 0.5;
	}
	return s;
}

vec3 cor_de_fim(vec3 c) {
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 0.62);                                    // dessatura
	vec3 sombra = vec3(0.10, 0.13, 0.16);
	vec3 luz = vec3(1.05, 0.88, 0.72);
	c *= mix(sombra * 4.0, luz, smoothstep(0.05, 0.75, l));       // sombras frias, luzes de ferrugem
	return c * 0.78;
}

float verde_de(vec3 b) {
	return smoothstep(0.0, 0.045, b.g - max(b.r * 0.86, b.b));
}

// força do vento num ponto: rajadas que atravessam a cena no sentido da brisa
float rajada(vec2 uv, float t) {
	float frente = dot(uv * vec2(1.78, 1.0), -VENTO) * 3.2 + t * 0.55;
	return 0.35 + 0.65 * smoothstep(-0.3, 1.0, sin(frente) + 0.6 * sin(frente * 0.37 + 1.3)) * (0.7 + 0.3 * ruido(vec2(t * 0.15, 3.0)));
}

// tecido preso pela borda de cima: ondula mais quanto mais longe do ponto de fixação
vec2 pano(vec2 uv, vec3 b, vec4 ret, float t, float forca) {
	float dentro = step(ret.x, uv.x) * step(uv.x, ret.z) * step(ret.y, uv.y) * step(uv.y, ret.w);
	float vermelho = smoothstep(0.03, 0.10, b.r - max(b.g, b.b) * 1.05);
	float solto = clamp((uv.y - ret.y) / (ret.w - ret.y), 0.0, 1.0);
	float onda = sin(t * 2.1 + solto * 7.0 + uv.x * 60.0) + 0.5 * sin(t * 3.4 - solto * 11.0);
	return vec2(onda * 2.2 * forca, onda * 0.6) * solto * solto * dentro * vermelho;
}

void fragment() {
	float t = tempo;
	float an = animar;
	vec2 px = UV * tamanho;
	// --- câmera: cobre a tela, aproxima e deriva devagar (script), parallax com o mouse ---
	float escala = max(tamanho.x / tam_cidade.x, tamanho.y / tam_cidade.y);
	vec2 uv = (px - tamanho * 0.5) / (tam_cidade * escala * camera.z) + 0.5 + parallax * 0.006 + camera.xy;
	vec2 e = 4.0 / tam_cidade;
	vec3 bruto = texture(cidade, uv).rgb;
	// --- vento na vegetação: máscara suavizada (5 amostras) para o campo de deslocamento não rasgar as bordas ---
	float verde = (verde_de(bruto) * 2.0 + verde_de(texture(cidade, uv + vec2(e.x, 0.0)).rgb) + verde_de(texture(cidade, uv - vec2(e.x, 0.0)).rgb)
		+ verde_de(texture(cidade, uv + vec2(0.0, e.y)).rgb) + verde_de(texture(cidade, uv - vec2(0.0, e.y)).rgb)) / 6.0;
	float forca = rajada(uv, t);
	float altura = 0.95 + 0.75 * (1.0 - uv.y);                            // copas balançam mais, mas o mato do chão também
	float vai_vem = sin(t * 1.15 + dot(uv, vec2(9.0, 5.0))) * 0.55 + 0.45;
	vec2 desloc = VENTO * (forca * vai_vem) * 5.6 * altura;               // balanço de corpo
	desloc += vec2(sin(t * 6.3 + uv.y * 410.0 + uv.x * 230.0), cos(t * 5.1 + uv.x * 380.0)) * 0.95 * forca;  // folhas
	float chao = smoothstep(0.55, 0.85, uv.y);                            // capim e mato rasteiro: onda curta e rápida
	desloc += VENTO * chao * forca * (sin(t * 3.4 - dot(uv, VENTO) * 140.0) * 0.5 + 0.5) * 2.2;
	desloc *= verde;
	// --- tecidos: pano da torre e lona da barraca ---
	desloc += pano(uv, bruto, vec4(0.905, 0.385, 0.965, 0.535), t, forca);
	desloc += pano(uv, bruto, vec4(0.235, 0.385, 0.345, 0.485), t * 0.8, forca * 0.7);
	// --- mar: ondulação que corre para a praia ---
	float mar = smoothstep(0.70, 0.78, uv.x) * smoothstep(0.235, 0.15, uv.y) * smoothstep(0.0, 0.05, bruto.b - bruto.r);
	desloc += vec2(sin(uv.y * 520.0 + uv.x * 90.0 - t * 1.6) * 1.4, sin(uv.x * 210.0 + uv.y * 300.0 - t * 1.1) * 0.9) * mar;
	vec3 base = texture(cidade, uv + desloc * an / tam_cidade).rgb;
	vec3 c = cor_de_fim(base);
	// brilhos do sol baixo no mar, correndo em faixas para a praia
	float crista = ruido(vec2(uv.x * 260.0 + t * 0.8, uv.y * 900.0 - t * 2.4));
	c += vec3(0.60, 0.48, 0.32) * mar * smoothstep(0.55, 0.9, dot(base, vec3(0.33))) * smoothstep(0.62, 0.92, crista) * 0.7;
	// --- sombras de nuvens passando devagar sobre a vila ---
	float nuvem = fbm(uv * vec2(2.4, 1.6) - VENTO * t * 0.012);
	c *= 1.0 - 0.20 * smoothstep(0.42, 0.68, nuvem) * an;
	// --- papéis soltos rolando pela rua nas rajadas (com sombra no chão; somem quando param) ---
	for (int k = 0; k < 3; k++) {
		float fk = float(k);
		float ciclo = 17.0 + fk * 6.0;
		float u = mod(t + fk * 7.3, ciclo) / 9.0;                         // 9 s rolando, o resto parado fora de cena
		if (u < 1.0 && an > 0.5) {
			vec2 ini = vec2(0.66 - fk * 0.035, 0.50 + fk * 0.05);
			vec2 cur = ini + vec2(-0.20, 0.26) * (u + 0.08 * sin(u * 9.0 + fk));
			float pulo = abs(sin(u * 3.14159 * (3.0 + fk))) * 7.0 * (1.0 - u * 0.6);
			vec2 q = (uv - cur) * tam_cidade;
			vec2 qs = q - vec2(-2.5, 1.5) * (pulo / 7.0 + 0.3);               // sombra no chão
			q.y += pulo;
			float ang = u * (14.0 + fk * 3.0);
			vec2 r = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * q;
			float vira = 0.35 + 0.65 * abs(cos(ang * 0.7));                   // o papel gira e mostra a borda
			float some = smoothstep(0.0, 0.06, u) * smoothstep(1.0, 0.85, u);
			float folha = smoothstep(1.2, -0.4, max(abs(r.x) - 2.8, abs(r.y) - 2.0 * vira)) * some * 0.85;
			float sombra = smoothstep(1.5, 0.0, max(abs(qs.x) - 3.0, abs(qs.y) - 1.6)) * some * 0.35;
			c *= 1.0 - sombra;
			vec3 papel = mix(c * 1.7 + 0.02, cor_de_fim(vec3(0.70, 0.67, 0.58)), 0.45);   // herda a luz do chão (nuvem, neblina)
			c = mix(c, papel * (0.8 + 0.2 * vira), folha);
		}
	}
	// --- fogo do tambor: chama de verdade, luz pulsando no entorno ---
	float tremor = 0.7 + 0.3 * ruido(vec2(t * 8.0, 0.0)) + 0.12 * sin(t * 17.0);
	float df = length((uv - fogo) * tam_cidade);
	c += vec3(1.0, 0.45, 0.15) * (exp(-pow(df / 45.0, 2.0)) * 0.30 + exp(-pow(df / 170.0, 2.0)) * 0.10) * tremor;
	vec2 qf = (uv - fogo) * tam_cidade;                                    // px; y negativo = para cima
	if (qf.y < 3.0 && qf.y > -34.0 && abs(qf.x) < 16.0) {
		float h = clamp(-qf.y / 30.0, 0.0, 1.0);
		float curva = qf.x - VENTO.x * h * h * 6.0 + sin(t * 5.0 + h * 6.0) * 1.6 * h;
		float lingua = fbm(vec2(qf.x * 0.28, qf.y * 0.16 + t * 5.5));
		float largura = mix(8.5, 0.8, pow(h, 0.8)) * (0.75 + 0.5 * lingua);
		float chama = smoothstep(largura, largura * 0.35, abs(curva)) * smoothstep(1.0, 0.55, h + (1.0 - lingua) * 0.35) * smoothstep(3.0, 0.0, qf.y);
		vec3 cor_chama = mix(vec3(1.0, 0.30, 0.05), vec3(1.0, 0.82, 0.45), smoothstep(0.55, 0.0, h) * lingua);
		c = mix(c, c + cor_chama * 1.25, chama * an + chama * (1.0 - an) * 0.6);
	}
	// --- fumaça: sobe do fogo, abre e deita com a brisa ---
	float sobe = fogo.y - uv.y;
	if (sobe > 0.015 && sobe < 0.42) {
		float deita = sobe * sobe * 1.6;
		vec2 eixo = vec2(fogo.x + VENTO.x * deita * 0.55 + sin(t * 0.5 + sobe * 14.0) * 0.006 * sobe * 8.0, 0.0);
		float largura = 0.010 + sobe * 0.13;
		float coluna = smoothstep(largura, largura * 0.2, abs(uv.x - eixo.x));
		float fumo = fbm(vec2((uv.x - eixo.x) * 22.0 + t * 0.15, uv.y * 13.0 + t * 0.9));
		float some = smoothstep(0.42, 0.10, sobe) * smoothstep(0.015, 0.05, sobe);
		c = mix(c, vec3(0.34, 0.32, 0.30), coluna * smoothstep(0.30, 0.70, fumo) * some * 0.55);
	}
	// --- neblina baixa: duas camadas em velocidades diferentes, levadas pela brisa ---
	vec2 np = px / tamanho.y * vec2(1.8, 3.0);
	float n1 = fbm(np + vec2(fbm(np * 0.7 + t * 0.03), 0.0) * 0.8 - VENTO * t * vec2(0.06, 0.012));
	float n2 = fbm(np * 1.9 - VENTO * t * vec2(0.11, 0.02) + 5.0);
	float baixo = smoothstep(0.32, 0.95, UV.y);
	c = mix(c, vec3(0.43, 0.46, 0.47), smoothstep(0.45, 0.85, n1) * baixo * 0.42);
	c = mix(c, vec3(0.50, 0.52, 0.52), smoothstep(0.55, 0.9, n2) * baixo * 0.22);
	c = mix(c, vec3(0.45, 0.46, 0.46), smoothstep(0.5, 0.8, n2) * smoothstep(0.30, 0.02, UV.y) * smoothstep(0.55, 0.9, UV.x) * 0.25);   // névoa sobre o mar
	// --- leitura: escurece a esquerda (textos), vinheta e base ---
	float esquerda = 1.0 - smoothstep(0.0, 0.62, UV.x);
	c *= 1.0 - 0.86 * pow(esquerda, 1.3);
	vec2 v = UV - 0.5;
	c *= 1.0 - smoothstep(0.35, 0.85, length(v * vec2(1.0, 1.25))) * 0.65;
	c *= 1.0 - smoothstep(0.75, 1.0, UV.y) * 0.4;
	COLOR = vec4(c, 1.0);
}
