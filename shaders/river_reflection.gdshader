shader_type canvas_item;
// Rio com reflexo: cada pixel lógico do rio copia, de cabeça para baixo, o que está desenhado
// acima da linha do espelho (os pés do fazendeiro), com ondulação e cor de água.
// O espelho fica `mirror_gap` pixels lógicos acima do topo do rio: a faixa de grama entre os
// dois não é refletida, como água na frente do chão.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
// tamanho do rio em pixels lógicos
uniform vec2 river_size = vec2(160.0, 12.0);
// distância (pixels lógicos) da linha do espelho até o topo do rio
uniform float mirror_gap = 0.0;
// quantos pixels de cena cada linha do rio reflete (> 1 = reflexo achatado)
uniform float squash = 1.15;
// pixels de tela por pixel lógico (ajustado pelo script)
uniform float pixel_scale = 3.0;
uniform vec4 water_top : source_color = vec4(0.27, 0.62, 0.86, 1.0);
uniform vec4 water_deep : source_color = vec4(0.10, 0.30, 0.55, 1.0);
uniform vec4 foam : source_color = vec4(0.80, 0.93, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 lp = UV * river_size;          // posição lógica contínua dentro do rio
	vec2 cell = floor(lp);              // pixel lógico (x, linha)
	float depth = cell.y / max(river_size.y - 1.0, 1.0); // 0 no topo, 1 no fundo

	// cantos de baixo arredondados, como a grama
	float bx = min(cell.x, river_size.x - 1.0 - cell.x);
	float by = river_size.y - 1.0 - cell.y;
	if (bx + by < 2.0) {
		discard;
	}

	// ondulação em passos inteiros (mantém o visual pixelado); mais forte no fundo
	float t = floor(TIME * 8.0) / 8.0;
	float amp = 0.6 + depth * 1.4;
	float wave = round(sin(t * 2.2 + cell.y * 0.9) * amp + sin(t * 1.3 + cell.y * 2.3) * 0.5);

	// ponto da cena a refletir, relativo ao pixel atual, em pixels lógicos
	vec2 src = vec2(cell.x + 0.5 + wave, -mirror_gap - (cell.y + 0.5) * squash);
	vec2 delta = src - lp;
	vec2 suv = SCREEN_UV + delta * pixel_scale * SCREEN_PIXEL_SIZE;
	vec4 scene = texture(screen_tex, suv);

	vec3 water = mix(water_top.rgb, water_deep.rgb, depth);
	// reflexo forte perto da margem, sumindo no fundo
	float k = scene.a * mix(0.8, 0.45, depth);
	vec3 col = mix(water, scene.rgb * vec3(0.82, 0.9, 1.0), k);

	// margem clara na primeira linha
	if (cell.y < 1.0) {
		col = mix(col, foam.rgb, 0.45);
	}
	// brilhos curtos correndo na correnteza
	float flow = floor(TIME * 6.0);
	float lane = hash(vec2(cell.y, 3.0));
	float sx = mod(cell.x + flow * (1.0 + lane), river_size.x + 20.0);
	if (cell.y > 1.0 && hash(vec2(floor(sx / 3.0), cell.y)) > 0.965) {
		col = mix(col, foam.rgb, 0.7);
	}
	COLOR = vec4(col, 1.0);
}
