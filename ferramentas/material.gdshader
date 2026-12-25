shader_type spatial;
// Os materiais de tudo que e desenhado em 3D: tijolo, reboco, asfalto, madeira, terra,
// telha, casas do morro e calcada. Tudo sai de conta, sem foto nenhuma.
uniform int tipo = 1;
uniform vec3 cor : source_color = vec3(0.5);
uniform vec3 cor2 : source_color = vec3(0.3);
uniform float molhado = 0.0;
uniform float sujeira = 0.5;
varying vec3 p;
varying vec3 nm;

float h1(vec2 v) { v = fract(v * vec2(123.34, 456.21)); v += dot(v, v + 45.32); return fract(v.x * v.y); }
float ruido(vec2 v) {
	vec2 i = floor(v); vec2 f = fract(v); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 v) { float s = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { s += a * ruido(v); v = v * 2.03 + 17.1; a *= 0.5; } return s; }
vec2 peca(vec2 u, vec2 t, float desloca, out vec2 qual) {
	float l = floor(u.y / t.y); u.x += desloca * t.x * mod(l, 2.0);
	qual = floor(u / t); return (fract(u / t) - 0.5) * t;
}
float borda(vec2 d, vec2 t, float junta, float mole) {
	vec2 q = t * 0.5 - junta - abs(d); return smoothstep(0.0, mole, min(q.x, q.y));
}
float altura(vec2 u) {
	vec2 q;
	if (tipo == 0) { vec2 t = vec2(0.25, 0.085); vec2 d = peca(u + (fbm(u * 9.0) - 0.5) * 0.008, t, 0.5, q);
		return borda(d, t, 0.006, 0.012) * (0.010 + 0.004 * h1(q)) + fbm(u * 45.0) * 0.004; }
	if (tipo == 2) return fbm(u * 38.0) * 0.007 + fbm(u * 3.0) * 0.012;
	if (tipo == 3) { vec2 t = vec2(0.16, 6.0); vec2 d = peca(u, t, 0.0, q); return borda(d, t, 0.002, 0.008) * 0.008 + fbm(vec2(u.x * 60.0, u.y * 4.0)) * 0.003; }
	if (tipo == 4) return fbm(u * 5.0) * 0.12 + fbm(u * 26.0) * 0.03;
	if (tipo == 5) { float x = abs(fract(u.x / 0.2) - 0.5); return sqrt(max(0.0, 0.25 - x * x)) * 0.10 + fract(u.y / 0.3) * 0.03; }
	if (tipo == 7) { vec2 t = vec2(0.75, 0.75); vec2 d = peca(u, t, 0.0, q); return borda(d, t, 0.008, 0.014) * 0.010 + fbm(u * 24.0) * 0.004; }
	return fbm(u * 5.0) * 0.012 + fbm(u * 40.0) * 0.003;
}
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 a = abs(nm); vec2 u; vec3 tx; vec3 ty;
	if (a.z >= a.x && a.z >= a.y) { u = p.xy; tx = vec3(1, 0, 0); ty = vec3(0, 1, 0); }
	else if (a.x >= a.y) { u = p.zy; tx = vec3(0, 0, 1); ty = vec3(0, 1, 0); }
	else { u = p.xz; tx = vec3(1, 0, 0); ty = vec3(0, 0, 1); }
	float e = 0.003; float h = altura(u);
	vec3 n = normalize(nm - tx * (altura(u + vec2(e, 0)) - h) / e * 0.8 - ty * (altura(u + vec2(0, e)) - h) / e * 0.8);
	vec3 c = cor; float aspero = 0.9; vec2 q; vec3 luz = vec3(0.0);
	float mancha = fbm(u * 1.3 + 7.0);
	if (tipo == 0) {
		vec2 t = vec2(0.25, 0.085); vec2 d = peca(u + (fbm(u * 9.0) - 0.5) * 0.008, t, 0.5, q);
		float k = borda(d, t, 0.006, 0.006); float v = h1(q + 3.0);
		c = mix(cor, cor2, v * v) * (0.75 + 0.5 * fbm(u * 30.0));
		if (h1(q + 9.0) > 0.93) c *= 0.55;
		c = mix(vec3(0.42, 0.38, 0.34) * (0.6 + 0.6 * fbm(u * 60.0)), c, k);
	} else if (tipo == 2) {
		c = cor * (0.55 + 0.9 * fbm(u * 60.0)) * (0.8 + 0.4 * mancha);
		float rach = smoothstep(0.012, 0.0, abs(fbm(u * 1.7) - 0.47)); c *= 1.0 - 0.6 * rach;
	} else if (tipo == 3) {
		peca(u, vec2(0.16, 6.0), 0.0, q);
		c = mix(cor, cor2, 0.6 * fbm(vec2(u.x * 50.0, u.y * 3.0)) + 0.4 * h1(q)); aspero = 0.6;
	} else if (tipo == 4) {
		c = mix(cor, cor2, fbm(u * 4.0)) * (0.6 + 0.8 * fbm(u * 30.0));
		float pedra = step(0.1, sujeira) * smoothstep(0.80, 0.84, ruido(u * 6.5) * 0.75 + 0.35 * ruido(u * 2.1)); c = mix(c, cor * 1.5 * (0.7 + 0.6 * fbm(u * 25.0)), pedra);
	} else if (tipo == 5) {
		peca(u, vec2(0.2, 0.3), 0.0, q); c = mix(cor, cor2, h1(q)) * (0.6 + 0.8 * fbm(u * 14.0)); aspero = 0.8;
	} else if (tipo == 6) {
		vec2 t = vec2(0.92, 1.05); vec2 d = peca(u, t, 0.0, q); float s = h1(q + floor(p.z));
		c = cor * (0.7 + 0.6 * mancha);
		if (a.y < 0.5 && s > 0.58 && abs(d.x) < 0.17 && abs(d.y) < 0.21) {
			vec3 l = mix(vec3(1.0, 0.46, 0.13), vec3(1.0, 0.70, 0.36), h1(q + 5.0)); if (s > 0.965) l = vec3(0.45, 0.65, 1.0);
			luz = l * (0.25 + 1.0 * h1(q + 2.0)) * (abs(d.x) < 0.02 ? 0.4 : 1.0);
		}
	} else if (tipo == 7) {
		peca(u, vec2(0.75), 0.0, q); c = mix(cor, cor2, h1(q) * 0.6 + 0.4 * mancha) * (0.75 + 0.5 * fbm(u * 45.0));
		c *= 0.5 + 0.5 * smoothstep(0.004, 0.012, altura(u));
	} else c = mix(cor, cor2, mancha * sujeira) * (0.85 + 0.3 * fbm(u * 22.0));
	// Escorrido de chuva nas paredes
	if (a.y < 0.5 && tipo != 6) c *= 1.0 - sujeira * 0.55 * smoothstep(0.45, 0.8, fbm(vec2(u.x * 5.0, u.y * 0.5)));
	float poca = molhado * smoothstep(0.44, 0.56, fbm(u * vec2(0.55, 0.9) + 3.3));
	float agua = max(poca, molhado * 0.35);
	ALBEDO = c * (1.0 - 0.45 * agua); ROUGHNESS = mix(aspero, 0.04, agua); SPECULAR = 0.5;
	EMISSION = luz;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(mix(n, nm, poca * 0.96)), 0.0)).xyz);
}
