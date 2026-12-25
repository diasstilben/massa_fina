shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Uma pessoa esculpida por formula (campos de distancia). Quem escolhe as cores e o tipo de
// cada parte e arte_gente_3d.gd. No modo folha, desenha os 16 quadros de uma vez.

uniform vec3 pele; uniform vec3 cabelo; uniform vec3 blusa; uniform vec3 calca;
uniform vec3 sapato; uniform vec3 chapeu; uniform vec3 extra;
uniform int tipo_cabelo; // 0 curto, 1 longo, 2 coque, 3 careca, 4 nenhum, 5 rabo, 6 alto, 7 crespo
uniform int tipo_chapeu; // 0 nada, 1 bone, 2 bone para tras, 3 quepe, 4 capuz, 5 touca e lenco, 6 chef, 7 palha, 8 panama, 9 bobes, 10 faixa, 11 macacao
uniform int acessorio; // 0 nada, 1 avental, 2 corrente, 3 perolas, 4 gravata, 5 camera, 6 paleto, 7 suspensorio, 8 policia, 9 listra
uniform int barba; // 0 nada, 1 bigode, 2 barba, 3 barba por fazer
uniform int oculos; // 0 nada, 1 armacao, 2 escuros
uniform float mulher; uniform float gordo; uniform float idade; uniform float batom;
uniform bool manga; uniform bool shorts;
uniform bool retrato; uniform bool costas;
uniform float cabeca = 1.0; // quanto a cabeca e maior do que a de verdade
uniform float semente = 0.0;

float h1(vec3 p) { p = fract(p * vec3(.1031, .1030, .0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float ruido(vec3 p) {
	vec3 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f);
	return mix(mix(mix(h1(i), h1(i + vec3(1,0,0)), f.x), mix(h1(i + vec3(0,1,0)), h1(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h1(i + vec3(0,0,1)), h1(i + vec3(1,0,1)), f.x), mix(h1(i + vec3(0,1,1)), h1(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { return ruido(p) * .55 + ruido(p * 2.1) * .3 + ruido(p * 4.3) * .15; }
float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25; }
float smax(float a, float b, float k) { return -smin(-a, -b, k); }
float elip(vec3 p, vec3 r) { float a = length(p / r), b = length(p / (r * r)); return a * (a - 1.) / max(b, 1e-4); }
float tubo(vec3 p, vec3 a, vec3 b, float r, float s) { vec3 q = p - a, d = b - a; float t = clamp(dot(q, d) / dot(d, d), 0., 1.); return length(q - d * t) - mix(r, s, t); }
float caixa(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.)) + min(max(q.x, max(q.y, q.z)), 0.) - r; }
float disco(vec3 p, float r, float h, float a) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h) + a; return min(max(d.x, d.y), 0.) + length(max(d, 0.)) - a; }
float toro(vec3 p, float R, float r) { return length(vec2(length(p.xz) - R, p.y)) - r; }
void junta(inout vec2 o, float d, float m) { if (d < o.x) { o = vec2(d, m); } }

// 1 pele, 2 cabelo, 3 blusa, 4 calca, 5 sapato, 6 olho, 7 chapeu, 8 lente, 9 ouro, 10 extra, 11 branco, 12 bobe, 13 metal, 14 couro, 15 preto fosco
float cranio(vec3 h) { return elip(h - vec3(0, .03, -.012), vec3(.078, .09, .098)); }

vec2 rosto(vec3 h) {
	vec2 o = vec2(1e3, 0.);
	vec3 s = vec3(abs(h.x), h.yz);
	// Ninguem tem o rosto igual
	float v1 = fract(semente * .371) - .5, v2 = fract(semente * .713 + .3) - .5;
	float larg = 1. + gordo * .12 - mulher * .06 + v1 * .09;
	vec3 g = vec3(s.x / larg, s.yz);
	float d = cranio(h);
	d = smin(d, elip(g - vec3(0, -.045, .02), vec3(.0625 - mulher * .009, .07 + v2 * .01, .072)), .045);
	d = smin(d, length(g - vec3(.037, -.022, .058)) - .026, .035);
	d = smin(d, length(h - vec3(0, -.092 + mulher * .004, .068)) - .024 + mulher * .005, .035);
	d = smin(d, tubo(s, vec3(.0, .024, .09), vec3(.038, .026, .074), .012, .01), .018);
	d = smax(d, -(length(s - vec3(.032, .006, .104)) - .0165), .018);
	d = smin(d, tubo(h, vec3(0, .016, .093), vec3(0, -.021 - v2 * .008, .113 - mulher * .004 + v1 * .008), .0075, .0115 - mulher * .002 + v2 * .004), .012);
	d = smin(d, length(s - vec3(.0105, -.026, .1)) - (.0088 - mulher * .0015), .008);
	d = smax(d, -(length(s - vec3(.006, -.0345, .107)) - .0035), .004);
	d = smin(d, elip(h - vec3(0, -.0525, .0885), vec3(.021, .0058, .01)), .006);
	d = smin(d, elip(h - vec3(0, -.0615, .0875), vec3(.018, .0068, .01)), .006);
	d = smax(d, -tubo(s, vec3(0, -.0567, .1), vec3(.021, -.0555, .09), .0016, .0012), .004);
	// Rugas de quem ja viveu
	d += idade * .0016 * smoothstep(.02, .0, abs(tubo(s, vec3(.022, -.026, .1), vec3(.034, -.056, .08), .0, .0)) - .001);
	d = smin(d, elip(s - vec3(.081, -.004, -.008), vec3(.011, .03, .018)), .01);
	d = smax(d, -elip(s - vec3(.093, .0, .0), vec3(.007, .017, .01)), .006);
	d = smin(d, tubo(h, vec3(0, -.19, -.03), vec3(0, -.07, -.018), .054 - mulher * .012, .047 - mulher * .01), .03);
	// Palpebras
	vec3 e = s - vec3(.032, .006, .0775);
	float palp = length(e) - .0165;
	float corte = max(palp, -(length(vec2(e.y * 2.15 + .0008, e.x * .86)) - .0128 + (e.z < 0. ? 1. : 0.)));
	d = smin(d, corte, .004);
	junta(o, d, 1.);
	junta(o, length(e) - .0146, 6.);
	return o;
}

float franja(vec3 h) { return .012 - (h.y * .8 - h.z * .6) + .012 * smoothstep(.03, .075, abs(h.x)) * step(0., h.z); }
float fios(vec3 h) { return (ruido(vec3(h.x * 330., h.y * 22., h.z * 200.) + semente) - .5) * .0045 + (ruido(vec3(h.x * 60., h.y * 14., h.z * 50.) + semente) - .5) * .009; }

void cabelos(inout vec2 o, vec3 h) {
	vec3 s = vec3(abs(h.x), h.yz);
	float f = fios(h);
	float base = elip(h - vec3(0, .036, -.016), vec3(.089, .096, .106)) + f;
	float d = smax(base, franja(h), .012);
	if (tipo_cabelo == 7) { d = smax(elip(h - vec3(0, .04, -.016), vec3(.093, .1, .108)) + (ruido(h * 130.) - .5) * .012, franja(h) + .002, .01); }
	if (tipo_cabelo == 3) { d = max(elip(h - vec3(0, .02, -.02), vec3(.086, .088, .102)) + f * .7, max(h.y - .035 + h.z * .15, h.z - .035)); d = max(d, -h.y - .055); }
	if (tipo_cabelo == 1 || tipo_cabelo == 2 || tipo_cabelo == 5 || tipo_cabelo == 6) {
		// Repartido, descendo pelos lados
		float r = elip(h - vec3(0, .036, -.016), vec3(.0885, .096, .1045)) + f;
		float testa = .014 - (h.y * .8 - h.z * .55) + .045 * smoothstep(.0, .07, abs(h.x + .012)) * smoothstep(-.02, .06, h.z) * .35;
		d = smax(r, testa, .012);
	}
	if (tipo_cabelo == 1) {
		float c = elip(h - vec3(0, -.07, -.035), vec3(.112, .19, .085)) + f * 1.6;
		c = max(c, -(elip(h - vec3(0, -.03, .09), vec3(.078, .14, .1))));
		c = smax(c, -caixa(h - vec3(0, -.2, .09), vec3(.066, .2, .1), .03), .01);
		c = max(c, -h.y - .215);
		d = smin(d, c, .025);
	}
	if (tipo_cabelo == 2) { d = smin(d, length(h - vec3(0, .125, -.055)) - .046 + f * 1.4, .01); }
	if (tipo_cabelo == 5) {
		d = smin(d, tubo(h, vec3(0, .05, -.12), vec3(0, -.17, -.135), .036, .018) + f * 1.6, .012);
		junta(o, toro((h - vec3(0, .055, -.115)).xzy, .02, .008), 10.);
	}
	if (tipo_cabelo == 6) { d = smin(d, elip(h - vec3(0, .1, -.035), vec3(.086, .062, .088)) + f * 2., .03); }
	if (tipo_cabelo != 4) { junta(o, d, 2.); }
	// Sobrancelhas
	float sob = tubo(s, vec3(.014, .0275, .1), vec3(.048, .0285, .079), .0034 - mulher * .0012, .0018) + (ruido(h * vec3(600., 200., 300.)) - .5) * .0015;
	junta(o, sob, 2.);
	if (barba == 1 || barba == 2) {
		float b = tubo(s, vec3(.003, -.04, .1), vec3(.03, -.049, .085), .0085, .003) + f * .8;
		junta(o, b, 2.);
	}
	if (barba == 2) {
		float b = elip(h - vec3(0, -.062, .022), vec3(.069, .068, .083)) + f;
		b = max(b, h.y + .03 - .045 * smoothstep(.035, .075, abs(h.x)));
		b = smax(b, -elip(h - vec3(0, -.056, .1), vec3(.027, .013, .03)), .008);
		junta(o, b, 2.);
	}
}

void chapeus(inout vec2 o, vec3 h) {
	vec3 s = vec3(abs(h.x), h.yz);
	if (tipo_chapeu == 1 || tipo_chapeu == 2) {
		float v = tipo_chapeu == 1 ? 1. : -1.;
		float d = max(elip(h - vec3(0, .04, -.012), vec3(.098, .103, .114)), .044 - h.y);
		d = max(d, -(elip(h - vec3(0, .04, -.012), vec3(.093, .098, .109))));
		vec3 b = h - vec3(0, .05 - (h.x * h.x) * 3., .125 * v);
		d = min(d, max(elip(b, vec3(.074, .013, .078)), -b.y - .004));
		junta(o, d * .8, 7.);
		junta(o, length(h - vec3(0, .143, -.012)) - .008, 7.);
	}
	if (tipo_chapeu == 3) {
		junta(o, disco(h - vec3(0, .066, -.01), .1, .02, .004), 14.);
		vec3 t = h - vec3(0, .108, -.006); t.y -= t.z * .22;
		junta(o, disco(t, .128, .024, .022), 7.);
		vec3 b = h - vec3(0, .047 - h.x * h.x * 3., .1);
		junta(o, max(elip(b, vec3(.075, .009, .062)), -b.y - .004) * .8, 8.);
		junta(o, elip(h - vec3(0, .1, .118), vec3(.013, .016, .008)), 9.);
	}
	if (tipo_chapeu == 4) {
		float dob = (ruido(h * 22. + semente) - .5) * .01;
		float d = elip(h - vec3(0, .02, -.022), vec3(.122, .142, .128)) + dob;
		d = smin(d, elip(h - vec3(0, -.13, -.01), vec3(.13, .07, .11)) + dob, .05);
		d = smax(d, -elip(h - vec3(0, -.012, .1), vec3(.078, .112, .115)), .02);
		junta(o, d, 3.);
		junta(o, tubo(s, vec3(.03, -.15, .1), vec3(.036, -.28, .135), .0045, .0045), 11.);
	}
	if (tipo_chapeu == 5) {
		float can = sin(atan(h.x, h.z) * 46.) * .0016;
		float d = max(elip(h - vec3(0, .042, -.014), vec3(.095, .112, .111)) + can, .036 - h.y);
		d = min(d, max(elip(h - vec3(0, .04, -.014), vec3(.101, .11, .117)) + can, abs(h.y - .044) - .015));
		junta(o, d, 7.);
		float l = elip(h - vec3(0, -.045, .024), vec3(.085, .103, .101)) + (ruido(h * 40.) - .5) * .007;
		l = smin(l, tubo(h, vec3(0, -.02, .1), vec3(0, -.13, .085), .02, .012), .03);
		junta(o, max(l, h.y + .012 - s.x * .25), 10.);
	}
	if (tipo_chapeu == 6) {
		junta(o, disco(h - vec3(0, .085, -.012), .097 , .03, .006), 7.);
		float a = atan(h.x, h.z + .012);
		float d = elip(h - vec3(0, .16, -.016), vec3(.138, .072, .134)) + sin(a * 11.) * .005 + (ruido(h * 26.) - .5) * .014;
		junta(o, d * .8, 7.);
	}
	if (tipo_chapeu == 7 || tipo_chapeu == 8) {
		vec3 q = h - vec3(0, .064, -.012);
		float larg = tipo_chapeu == 7 ? .21 : .165;
		q.y += q.z * q.z * .9 - q.x * q.x * 1.1 * (tipo_chapeu == 8 ? 1. : .3);
		float tr = sin(length(q.xz) * 420.) * .0008;
		float d = disco(q, larg, .0045, .004) + tr;
		vec3 c = h - vec3(0, .1, -.012);
		float copa = smax(elip(c, vec3(.1, .085, .112)), -elip(c - vec3(0, .1, 0), vec3(.03, .045, .09)), .02);
		d = smin(d, max(copa, .058 - h.y), .012);
		junta(o, d * .8, 7.);
		junta(o, max(elip(c, vec3(.1035, .088, .1155)), abs(h.y - .08) - .013), 10.);
	}
	if (tipo_chapeu == 9) {
		for (int i = 0; i < 5; i++) {
			float a = .72 - float(i) * .54;
			vec3 c = vec3(0, .036 + cos(a) * .106, -.014 + sin(a) * .114);
			vec3 q = h - c;
			for (int l = -1; l <= 1; l++) {
				vec3 w = q - vec3(float(l) * .056, -abs(float(l)) * .024, 0.);
				junta(o, tubo(w, vec3(-.021, 0, 0), vec3(.021, 0, 0), .0195, .0195) + sin(atan(w.y, w.z) * 9.) * .0014, 12.);
			}
		}
	}
	if (tipo_chapeu == 10) { junta(o, max(elip(h - vec3(0, .036, -.016), vec3(.0945, .1025, .111)), abs(h.y * .85 - h.z * .5 - .038) - .011), 10.); }
	if (tipo_chapeu == 11) {
		float dob = (fbm(h * 18.) - .5) * .012;
		float d = elip(h - vec3(0, .01, -.012), vec3(.13, .155, .135)) + dob;
		d = smin(d, elip(h - vec3(0, -.14, -.01), vec3(.12, .07, .105)), .05);
		d = smax(d, -caixa(h - vec3(0, -.005, .13), vec3(.074, .085, .05), .03), .012);
		junta(o, d, 3.);
		junta(o, caixa(h - vec3(0, .022, .102 - h.x * h.x * 3.), vec3(.07, .042, .022), .018), 8.);
		junta(o, elip(h - vec3(0, -.05, .094), vec3(.052, .046, .05)), 14.);
		junta(o, disco((vec3(s.x, h.y, h.z) - vec3(.053, -.062, .118)).xzy * mat3(vec3(.92, 0, -.38), vec3(0, 1, 0), vec3(.38, 0, .92)), .031, .017, .005), 13.);
	}
	if (oculos == 1) {
		vec3 e = s - vec3(.032, .004, .1 );
		float ar = abs(caixa(vec3(e.xy, 0.), vec3(.0215, .0165, 1.), .009)) - .0018;
		float d = max(ar, abs(e.z + s.x * .12) - .0025);
		d = min(d, tubo(s, vec3(.0, .008, .104), vec3(.012, .007, .1), .0016, .0016));
		d = min(d, tubo(s, vec3(.053, .008, .093), vec3(.086, .006, -.01), .0018, .0018));
		junta(o, d, 15.);
	}
	if (oculos == 2) {
		vec3 e = s - vec3(.031, .004, .1 - s.x * .18);
		float d = max(caixa(e, vec3(.0265, .0195, .0045), .0045), -1.);
		d = min(d, tubo(s, vec3(.0, .012, .102), vec3(.012, .011, .1), .003, .003));
		d = min(d, tubo(s, vec3(.054, .01, .09), vec3(.088, .008, -.01), .0028, .0028));
		junta(o, d, 8.);
	}
}

// passo: -1 a 1, a perna da direita na frente
vec2 mapa(vec3 p, float passo) {
	vec2 o = vec2(1e3, 0.);
	vec3 hc = vec3(0, 1.5 + .125 * cabeca, .015);
	vec3 h = (p - hc) / cabeca;
	float longe = length(h - vec3(0, -.02, 0)) - .3;
	if (longe > .06) { o = vec2(longe * cabeca, 0.); }
	else {
		vec2 r = rosto(h);
		if (tipo_chapeu == 11) { r.x = max(r.x, h.y - .4); }
		cabelos(r, h);
		// O chapeu achata o cabelo
		chapeus(r, h);
		r.x *= cabeca;
		o = r;
	}
	vec3 s = vec3(abs(p.x), p.yz);
	float mac = tipo_chapeu == 11 ? 1. : 0.;
	float g = gordo * .035 + mac * .02;
	float dob = (fbm(p * vec3(11., 7., 11.) + semente) - .5) * .022;
	// Tronco
	float omb = .165 - mulher * .025;
	float t = elip(p - vec3(0, 1.27, -.005), vec3(.165 - mulher * .02 + g * .6, .2, .112 + g * .6));
	t = smin(t, elip(p - vec3(0, 1.06, .0 + g * .6), vec3(.145 - mulher * .018 + g * 1.3, .17, .103 + g * 1.4)), .09);
	t = smin(t, tubo(s, vec3(.0, 1.44, -.02), vec3(omb, 1.39, -.012), .05, .058), .06);
	if (mulher > .5) { t = smin(t, length(s - vec3(.066, 1.265, .066)) - .055, .07); }
	t = smin(t, elip(p - vec3(0, .955, 0), vec3(.158 + g, .09, .11 + g)), .05);
	// Bracos, um de cada vez, porque balancam em sentidos opostos
	for (float l = -1.; l < 2.; l += 2.) {
		vec3 q = vec3(p.x * l, p.yz);
		float sw = -passo * .3 * l;
		vec3 om = vec3(omb + .02, 1.38, -.012);
		vec3 co = vec3(omb + .058 + g * .6, 1.13, -.02 + sw * .16);
		vec3 ma = vec3(omb + .05 + g * .8, .9 + abs(sw) * .03, .035 + sw * .42);
		float b1 = tubo(q, om, co, .056 - mulher * .01 + mac * .012, .044 - mulher * .008 + mac * .014);
		float b2 = tubo(q, co, ma, .042 - mulher * .007, .03 - mulher * .005);
		float mao = smin(elip(q - ma - vec3(-.003, -.045, .008), vec3(.021, .048, .034)), tubo(q, ma + vec3(-.01, -.02, .02), ma + vec3(-.016, -.06, .045), .011, .009), .015);
		if (manga) {
			t = smin(t, min(b1, b2 - .01 - mac * .012), .035);
			if (mac > .5) { junta(o, mao - .006, 10.); } else { junta(o, mao, 1.); }
		} else {
			t = smin(t, max(b1 - .009, 1.2 - p.y), .035);
			junta(o, smin(smin(b1, b2, .02), mao, .02), 1.);
		}
	}
	vec3 gq = p - vec3(0, 1.452, -.014); gq.y += gq.z * .42;
	float gola = length(vec2(length(gq.xz) - .064 + mulher * .008, gq.y)) - .0085;
	t = t + dob;
	float barra = .93;
	float blu = max(t, barra - p.y - .012 * mac);
	if (tipo_chapeu != 4 && mac < .5) {
		blu = max(blu, -(length(p - vec3(0, 1.5, .03)) - .069));
		blu = min(blu, gola);
	}
	junta(o, blu, 3.);
	// Pernas
	float quadril = elip(p - vec3(0, .93, 0), vec3(.15 + g, .085, .105 + g));
	float per = quadril;
	for (float l = -1.; l < 2.; l += 2.) {
		vec3 q = vec3(p.x * l, p.yz);
		float an = passo * l * .68;
		vec3 jo = vec3(.092, .5, .02 + an * .2 + max(-an, 0.) * .05);
		vec3 pe = vec3(.096, .085 + max(-an, 0.) * .08, an * .34);
		float u = tubo(q, vec3(.082, .92, 0), jo, .083 + g * .5, .06 + g * .3);
		u = smin(u, tubo(q, jo, pe, .058 + g * .3, .044 + g * .2), .03);
		per = smin(per, u, .035);
		float sap = smin(elip(q - pe - vec3(.004, -.04, .055), vec3(.045, .042, .115)), length(q - pe) - .05, .03);
		junta(o, max(sap, max(-an, 0.) * .08 - p.y), 5.);
	}
	if (shorts) {
		junta(o, max(per - .014 + dob, .52 - p.y), 4.);
		junta(o, per + .012, 1.);
	} else { junta(o, per + dob * .7, 4.); }
	// Acessorios
	if (acessorio == 1) {
		float a = max(abs(t) - .009, max(-p.z + .01, max(p.y - 1.33, .62 - p.y)));
		a = min(a, max(abs(min(t, per) - .014) - .006, max(-p.z + .02, max(p.y - 1.0, .6 - p.y))));
		a = max(a, s.x - (p.y > 1.08 ? .1 + smoothstep(1.2, 1.08, p.y) * .05 : .17));
		junta(o, a, 10.);
		junta(o, max(max(abs(t) - .011, s.x - .15 - g), abs(p.y - 1.05) - .014), 10.);
		junta(o, max(abs(t) - .01, max(max(abs(s.x - .078) - .011, 1.3 - p.y), -p.z)), 10.);
	}
	if (acessorio == 2) {
		junta(o, max(abs(t) - .009, max(abs(p.y - 1.325 - p.x * p.x * 13.) - .007, max(s.x - .1, -p.z))) * .6, 9.);
		junta(o, disco((p - vec3(0, 1.305, .125)).xzy, .022, .006, .003), 9.);
	}
	if (acessorio == 3) {
		vec3 q = p - vec3(0, 1.474, -.004); q.y += q.z * .5;
		float a = atan(q.x, q.z); a = (fract(a * 26. / 6.2832) - .5) * 6.2832 / 26.;
		junta(o, length(vec3(sin(a) * length(q.xz), q.y, cos(a) * length(q.xz) - .082)) - .009, 11.);
	}
	if (acessorio == 4) {
		float lg = mix(.034, .016, smoothstep(1.05, 1.42, p.y));
		junta(o, max(abs(t) - .012, max(max(s.x - lg, 1.06 + s.x * .6 - p.y), max(p.y - 1.44, -p.z))), 10.);
		junta(o, caixa(p - vec3(0, 1.432, .072), vec3(.018, .016, .014), .006), 10.);
	}
	if (acessorio == 5) {
		junta(o, caixa(p - vec3(0, 1.16, .15 + g), vec3(.062, .042, .026), .01), 15.);
		junta(o, disco((p - vec3(0, 1.16, .185 + g)).xzy, .032, .022, .005), 14.);
		junta(o, disco((p - vec3(0, 1.16, .205 + g)).xzy, .024, .006, .003), 8.);
		junta(o, tubo(s, vec3(.06, 1.19, .14), vec3(.085, 1.45, .02), .006, .006), 15.);
	}
	if (acessorio == 6) { junta(o, caixa(p - vec3(-.095, 1.29, .118), vec3(.02, .026, .012), .006), 9.); }
	if (acessorio == 7) {
		float a = max(abs(t) - .012, max(abs(s.x - .085) - .018, .95 - p.y));
		a = min(a, max(abs(t) - .013, max(max(s.x - .105, abs(p.y - 1.07) - .11), -p.z)));
		junta(o, a, 4.);
		junta(o, length(s - vec3(.085, 1.175, .125 )) - .012, 9.);
	}
	if (acessorio == 8) {
		junta(o, elip(p - vec3(-.082, 1.31, .108), vec3(.016, .021, .012)), 9.);
		junta(o, max(abs(t) - .016, abs(p.y - .955) - .024), 14.);
		junta(o, caixa(p - vec3(0, .955, .12 + g), vec3(.026, .022, .012), .004), 9.);
		junta(o, caixa(p - vec3(.175, .9, .0), vec3(.028, .075, .042), .012), 14.);
	}
	return o;
}

vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }

float sombra(vec3 p, vec3 l, float passo) {
	float r = 1., t = .02;
	for (int i = 0; i < 22; i++) { float d = mapa(p + l * t, passo).x; r = min(r, 9. * d / t); t += clamp(d, .012, .07); if (r < .02 || t > .8) { break; } }
	return clamp(r, 0., 1.);
}

vec4 desenhar(vec2 uv, float giro, float passo) {
	// uv: centro 0, y para cima, na medida do corpo
	float incl = retrato ? .06 : .42;
	vec3 frente = vec3(0, -sin(incl), -cos(incl)), cima = vec3(0, cos(incl), -sin(incl));
	vec3 alvo = retrato ? vec3(0, 1.555, 0) : vec3(0, .93, 0);
	vec3 ro = alvo + vec3(1, 0, 0) * uv.x + cima * uv.y - frente * 2.;
	vec3 rd = frente;
	if (retrato) { vec3 olho = alvo - frente * 2.; rd = normalize(alvo + vec3(1, 0, 0) * uv.x + cima * uv.y - olho); ro = olho; }
	float c = cos(giro), s = sin(giro);
	mat3 R = mat3(vec3(c, 0, s), vec3(0, 1, 0), vec3(-s, 0, c));
	ro = R * ro; rd = R * rd;
	float t = 1.0; vec2 m; bool bateu = false;
	for (int i = 0; i < 130; i++) {
		m = mapa(ro + rd * t, passo);
		if (m.x < .0006) { bateu = true; break; }
		t += m.x * .72;
		if (t > 3.2) { break; }
	}
	if (!bateu && m.x > .003) { return vec4(0.); }
	vec3 p = ro + rd * t;
	vec2 e = vec2(retrato ? .0007 : .0025, 0);
	vec3 n = normalize(vec3(mapa(p + e.xyy, passo).x - mapa(p - e.xyy, passo).x, mapa(p + e.yxy, passo).x - mapa(p - e.yxy, passo).x, mapa(p + e.yyx, passo).x - mapa(p - e.yyx, passo).x));
	vec3 h = (p - vec3(0, 1.5 + .125 * cabeca, .015)) / cabeca;
	vec3 hs = vec3(abs(h.x), h.yz);
	int k = int(m.y + .5);
	vec3 cor = vec3(.5); float asp = .7, espec = .25, pel = 0.;
	if (k == 1) {
		cor = lin(pele); pel = 1.; asp = .45; espec = .35;
		cor *= .93 + .14 * fbm(h * 60.);
		if (p.y > 1.4) {
			float bochecha = smoothstep(.035, .0, length(hs - vec3(.04, -.02, .07)));
			cor = mix(cor, cor * vec3(1.18, .74, .7), bochecha * (.35 + mulher * .25));
			cor = mix(cor, cor * vec3(1.15, .75, .7), smoothstep(.02, .0, length(h - vec3(0, -.025, .112))) * .4);
			float labio = smoothstep(1.15, .85, length((h - vec3(0, -.057, .095)) / vec3(.0245, .0125, .03)));
			cor = mix(cor, mix(cor * vec3(.95, .55, .52), lin(vec3(.72, .1, .14)), batom), labio * .85);
			if (barba == 3) { cor = mix(cor, lin(cabelo) * .6 + cor * .3, .5 * smoothstep(-.02, -.045, h.y) * smoothstep(-.12, -.09, h.y) * (1. - labio) * (.7 + .5 * h1(floor(h * 700.)))); }
			if (tipo_cabelo == 3) { espec = .5; asp = .3; }
			cor *= 1. - .22 * smoothstep(.024, .014, length((hs - vec3(.032, .004, .09)) * vec3(.8, 1.3, .7)));
			if (mulher > .5) { cor *= 1. - .75 * smoothstep(.0035, .001, abs(length(vec2((hs.y - .006) * 2.15, (hs.x - .032) * .86)) - .0135)) * step(.004, hs.y) * step(.06, h.z); }
		}
	} else if (k == 2) {
		cor = lin(cabelo) * (.65 + .7 * ruido(vec3(h.x * 260., h.y * 22., h.z * 160.))); asp = .38; espec = .45;
	} else if (k == 3) {
		cor = lin(blusa) * .74 * (.88 + .2 * fbm(p * 90.)); asp = .9; espec = .1;
		if (acessorio == 9) { cor = mix(cor, lin(extra), step(abs(p.y - 1.27), .026)); }
		if (acessorio == 8 && p.y > 1.405 && abs(p.x) > .1 && abs(p.z + .012) < .03) { cor = vec3(.02, .025, .04); }
		if (acessorio == 6) {
			float v = abs(p.x) - (p.y - 1.16) * .3;
			if (p.z > 0. && p.y > 1.16) { cor = v < .0 ? lin(vec3(.93, .92, .88)) : v < .035 ? cor * 1.5 : cor; }
			if (p.z > 0. && abs(p.x) < .003 && p.y < 1.16) { cor *= .3; }
		}
		if (tipo_chapeu == 11) { asp = .5; espec = .35; if (p.z > 0. && abs(p.x) < .007 && p.y < 1.42) { cor *= .45; } }
		if ((acessorio == 4 || acessorio == 8 || tipo_chapeu == 6 && acessorio != 1) && p.z > 0. && abs(p.x) < .0025) { cor *= .6; }
		if (acessorio == 0 && tipo_chapeu == 4 && p.z > 0. && abs(p.x) < .004) { cor *= .4; }
	} else if (k == 4) { cor = lin(calca) * .8 * (.85 + .25 * fbm(p * vec3(140., 50., 140.))); asp = .85; espec = .12;
	} else if (k == 5) { cor = lin(sapato); asp = .4; espec = .4; if (p.y < .022) { cor = mix(cor, vec3(.5), .35); }
	} else if (k == 6) {
		vec3 q = hs - vec3(.032, .006, .0775);
		q.x = h.x > 0. ? q.x : -q.x;
		float r = length(q.xy - vec2(.0, .0004));
		cor = vec3(.78, .74, .7) * (1. - .35 * smoothstep(.007, .014, abs(q.x)));
		vec3 iris = mix(lin(vec3(.28, .16, .08)), lin(vec3(.36, .5, .55)), step(.8, pele.r) * step(.6, cabelo.r));
		cor = mix(cor, iris * (.5 + .9 * smoothstep(.0068, .003, r)), smoothstep(.0072, .0064, r));
		cor = mix(cor, vec3(.004), smoothstep(.0034, .0028, r));
		asp = .06; espec = 1.;
	} else if (k == 7) { cor = lin(chapeu) * .8 * (.88 + .2 * fbm(h * 90.)); asp = .85; espec = .1;
		if (tipo_chapeu == 7) { cor *= .75 + .4 * step(.5, fract(atan(h.x, h.z) * 28. + floor(length(h.xz) * 90.) * .5)); }
	} else if (k == 8) { cor = vec3(.012, .014, .02); asp = .08; espec = 1.1;
	} else if (k == 9) { cor = lin(vec3(.95, .72, .25)); asp = .25; espec = 1.4;
	} else if (k == 10) { cor = lin(extra) * .8 * (.9 + .18 * fbm(p * 80.)); asp = .85; espec = .12;
		if (tipo_chapeu == 5) { vec2 g2 = fract(vec2(atan(h.x, h.z) * 9., h.y * 55.)) - .5; cor = mix(cor, vec3(.75), smoothstep(.17, .12, length(g2))); }
	} else if (k == 11) { cor = vec3(.8, .78, .74); asp = .25; espec = .6;
	} else if (k == 12) { cor = mix(lin(vec3(.91, .5, .69)), lin(vec3(.8, .72, .9)), step(.028, abs(h.x))); asp = .45; espec = .3;
	} else if (k == 13) { cor = vec3(.32, .35, .4); asp = .35; espec = .8;
	} else if (k == 14) { cor = vec3(.022, .02, .022); asp = .35; espec = .5;
	} else { cor = vec3(.015); asp = .5; espec = .3; }

	vec3 L = R * normalize(vec3(-.55, .8, .75)), F = R * normalize(vec3(.9, .15, .55)), T = R * normalize(vec3(.5, .6, -.9));
	float som = sombra(p + n * .006, L, passo);
	float ao = 1.;
	for (int i = 1; i <= 4; i++) { float d = float(i) * (retrato ? .016 : .028); ao -= (d - mapa(p + n * d, passo).x) * (retrato ? 9. : 5.) / float(i * i + 1); }
	ao = clamp(ao, .25, 1.);
	float dl = dot(n, L);
	float dif = max(dl, 0.);
	vec3 luz = vec3(2.35, 2.15, 1.9) * dif * mix(.12, 1., som);
	if (pel > .5) { luz = mix(luz, vec3(2.35, 2.15, 1.9) * vec3(max(dl * .75 + .25, 0.), max(dl * .87 + .13, 0.), max(dl * .92 + .08, 0.)) * mix(.16, 1., som), .7); }
	luz += vec3(.42, .5, .68) * max(dot(n, F), 0.) * ao;
	luz += (vec3(.5, .54, .62) * (.5 + .5 * n.y) + vec3(.3, .22, .17) * (.5 - .5 * n.y)) * ao;
	vec3 V = -rd, H = normalize(L + V);
	float br = pow(max(dot(n, H), 0.), 2. / (asp * asp * asp + .002)) * espec * .5 * (1. - asp * .5) * som * step(0., dl);
	if (k == 2) { br = pow(max(1. - abs(n.y * .7 - .35 + .06 * ruido(vec3(h.x * 200., 1., h.z * 200.))), 0.), 14.) * som; }
	float fr = pow(1. - max(dot(n, V), 0.), 4.);
	vec3 r = cor * luz + (k == 2 ? cor * 2.2 + .035 : vec3(1., .95, .88) * 2.) * br + vec3(.5, .62, .85) * fr * max(dot(n, T), 0.) * ao * (k == 6 ? 0. : 1.1);
	if (k == 8) { vec3 rf = reflect(rd, n); r += vec3(.35, .5, .7) * smoothstep(.1, .7, rf.y) * .5 + vec3(.5) * smoothstep(.985, .995, dot(rf, F)); }
	if (k == 6) { r += vec3(1.) * smoothstep(.0028, .0018, length((hs - vec3(.032, .006, .0775)).xy * vec2(h.x > 0. ? 1. : -1., 1.) - vec2(-.004, .0045))) * .9; }
	if (k == 9) { vec3 rf = reflect(rd, n); r += cor * (.6 + .8 * rf.y); }
	r = mix(vec3(dot(r, vec3(.3, .55, .15))), r, .84);
	r *= retrato ? .66 : .82;
	r = r * (2.51 * r + .03) / (r * (2.43 * r + .59) + .14);
	r = pow(clamp(r, 0., 1.), vec3(1. / 2.2));
	return vec4(r, 1.);
}

void fragment() {
	if (retrato) {
		vec2 uv = vec2(UV.x - .5, .5 - UV.y) * vec2(.8889, 1.) * .655;
		COLOR = desenhar(uv, costas ? 3.5 : .22, 0.);
	} else {
		// 4 passos por 4 lados: baixo, cima, esquerda, direita. Quadro de 32 x 44, 22 por unidade
		vec2 q = UV * 4.; vec2 cel = floor(q); vec2 f = fract(q);
		vec2 uv = vec2(f.x * 32. - 16., 21.2 - f.y * 44.) / vec2(24., 21.);
		float giro = cel.y < .5 ? 0. : cel.y < 1.5 ? PI : cel.y < 2.5 ? -PI * .5 : PI * .5;
		float ps = cel.x < .5 ? 0. : cel.x < 1.5 ? 1. : cel.x < 2.5 ? 0. : -1.;
		COLOR = desenhar(uv, giro, ps);
	}
}
