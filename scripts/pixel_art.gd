class_name PixelArt
extends RefCounted
## Sprites desenhados por código: cada string é uma linha, cada caractere um pixel.
## "." = transparente. Assim o protótipo não depende de arquivos de imagem.

const PALETTE := {
	"h": Color("e8c25a"), # chapéu de palha
	"H": Color("a0522d"), # fita do chapéu
	"s": Color("f1c27d"), # pele
	"e": Color("2b2b2b"), # olho
	"r": Color("c0392b"), # camisa
	"b": Color("2e5fa8"), # macacão
	"k": Color("4a3020"), # bota
	"y": Color("ffd54f"), # moeda
	"Y": Color("f9a825"), # moeda sombra
	"w": Color("ffffff"),
	"d": Color("37474f"),
	"W": Color("fafafa"), # penas / pelo claro
	"R": Color("e53935"), # crista
	"O": Color("ff9800"), # bico e pés
	"c": Color("ffe066"), # pintinho
	"L": Color("eceff1"), # lã
	"D": Color("455a64"), # cara e pernas da ovelha
	"M": Color("f5f5f5"), # vaca
	"K": Color("212121"), # manchas
	"P": Color("f8bbd0"), # focinho
	"G": Color("f48fb1"), # porco
	"g": Color("d86a93"), # porco sombra
	"n": Color("ad1457"), # narinas
	"t": Color("8d6e63"), # chifre / madeira
}

## Animais (virados para a direita). Filhotes são sprites menores.
const ANIMAL_SPRITES := {
	"galinha": [
		"....R..",
		"...WWW.",
		"...WeWO",
		"WWWWWW.",
		"WWWWWW.",
		".WWWW..",
		"..O.O..",
	],
	"galinha_baby": [
		"..cc.",
		"..ceO",
		"cccc.",
		".O.O.",
	],
	"ovelha": [
		".LLLLLL...",
		"LLLLLLLLDD",
		"LLLLLLLLDw",
		"LLLLLLLLDD",
		".LLLLLL...",
		".D.D..D.D.",
		".D.D..D.D.",
	],
	"ovelha_baby": [
		".LLLL..",
		"LLLLLDD",
		"LLLLLDw",
		".LLLL..",
		".D..D..",
	],
	"vaca": [
		".........t.t",
		".KKMMMKMMMMM",
		"MKKMMKKMMMeM",
		"MMMMMMMMMMMM",
		"MMMKMMMMMPPP",
		".MMMMMMMM...",
		".K.K..K.K...",
		".K.K..K.K...",
	],
	"vaca_baby": [
		"......t.",
		"MKMMMMMM",
		"MMKMMMeM",
		"MMMMMPPP",
		".MMMM...",
		".K..K...",
	],
	"porco": [
		".......g.g.",
		".GGGGGGGGG.",
		"gGGGGGGGGeG",
		".GGGGGGGGnn",
		".GGGGGGGGG.",
		"..g.g..g.g.",
	],
	"porco_baby": [
		".....g.",
		".GGGGG.",
		"gGGGGeG",
		".GGGGnn",
		"..g..g.",
	],
}


static func animal_rows(kind: String, adult: bool) -> Array[String]:
	var key := kind if adult else kind + "_baby"
	var raw: Array = ANIMAL_SPRITES[key]
	var out: Array[String] = []
	for r: Variant in raw:
		out.append(str(r))
	return out


## Ícone 3x4 do produto dentro do balão.
static func draw_product(ci: CanvasItem, top_left: Vector2, product: String) -> void:
	var x := top_left.x
	var y := top_left.y
	match product:
		"ovo":
			ci.draw_rect(Rect2(x + 1, y, 1, 1), Color("fff3e0"))
			ci.draw_rect(Rect2(x, y + 1, 3, 3), Color("fff3e0"))
			ci.draw_rect(Rect2(x + 2, y + 3, 1, 1), Color("d7ccc8"))
		"la":
			ci.draw_rect(Rect2(x, y + 1, 3, 2), Color("f5f5f5"))
			ci.draw_rect(Rect2(x + 1, y, 1, 4), Color("f5f5f5"))
			ci.draw_rect(Rect2(x + 1, y + 1, 1, 1), Color("b0bec5"))
		"leite":
			ci.draw_rect(Rect2(x + 1, y, 1, 1), Color("1e88e5"))
			ci.draw_rect(Rect2(x, y + 1, 3, 3), Color("ffffff"))
			ci.draw_rect(Rect2(x, y + 2, 3, 1), Color("1e88e5"))
		"trufa":
			ci.draw_rect(Rect2(x, y + 1, 3, 3), Color("5d4037"))
			ci.draw_rect(Rect2(x + 1, y, 1, 1), Color("5d4037"))
			ci.draw_rect(Rect2(x, y + 1, 1, 1), Color("8d6e63"))

const FARMER_A: Array[String] = [
	"..hhhhh..",
	".hhhhhhh.",
	"hhHHHHHhh",
	"..sssss..",
	"..sssese.",
	"..sssss..",
	".rrbrbrr.",
	"srrbbbrrs",
	"s.rbbbr.s",
	"..bbbbb..",
	"..bb.bb..",
	"..bb.bb..",
	"..kk.kk..",
]

const FARMER_B: Array[String] = [
	"..hhhhh..",
	".hhhhhhh.",
	"hhHHHHHhh",
	"..sssss..",
	"..sssese.",
	"..sssss..",
	".rrbrbrr.",
	"srrbbbrrs",
	"s.rbbbr.s",
	"..bbbbb..",
	".bb...bb.",
	".bb...bb.",
	".kk...kk.",
]

const COIN: Array[String] = [
	".yyy.",
	"yyYyy",
	"yyYyy",
	"yyYyy",
	".yyy.",
]

const BANG: Array[String] = [
	".www.",
	"wwdww",
	"wwdww",
	"wwdww",
	"wwwww",
	"wwdww",
	".www.",
]


## ---------------------------------------------------------------- plantas
## Paleta própria das plantas (não colide com a dos personagens).
const PLANT_PAL := {
	"1": Color("2e5e2a"), # folha sombra
	"2": Color("4a9a3c"), # folha
	"3": Color("86c34a"), # folha clara
	"4": Color("c5e17a"), # brilho na folha
	"o": Color("f08a24"), # cenoura
	"O": Color("b85c14"), # cenoura sombra
	"p": Color("ffb866"), # cenoura brilho
	"b": Color("d2aa6c"), # batata
	"B": Color("9c7444"), # batata sombra / olhos
	"v": Color("b39ddb"), # flor da batata
	"w": Color("fafafa"), # flor branca
	"y": Color("ffd54f"), # miolo da flor / sementinha do morango
	"r": Color("e53935"), # tomate
	"R": Color("9e1f1f"), # tomate sombra
	"q": Color("ff8a80"), # tomate brilho
	"x": Color("a5c94a"), # tomate verde
	"t": Color("c8a77a"), # estaca
	"m": Color("ff3d6e"), # morango
	"M": Color("b0153f"), # morango sombra
	"a": Color("ff9a1f"), # abóbora
	"A": Color("cf6a0a"), # abóbora gomos
	"h": Color("ffc56b"), # abóbora brilho
	"T": Color("6d4c2f"), # talo
	"g": Color("e6c35c"), # trigo
	"G": Color("b8902f"), # trigo sombra
	"j": Color("f5dd8a"), # trigo / pão brilho
	"k": Color("c5d86d"), # cana
	"K": Color("8a9a3a"), # cana nó
	"l": Color("c8dc3c"), # limão
	"L": Color("94a31c"), # limão sombra
	"u": Color("f06292"), # goiaba
	"U": Color("c2185b"), # goiaba sombra
	"c": Color("8d6e63"), # coco
	"C": Color("5d4037"), # coco sombra / terra
	"s": Color("e8dcc8"), # saco
	"S": Color("b9a88a"), # saco sombra
	"n": Color("1e88e5"), # rótulo azul
	"e": Color("fff3c4"), # manteiga clara
	"E": Color("ffd54f"), # manteiga
	"i": Color("eceff1"), # prato
	"I": Color("b0bec5"), # prato sombra
	"d": Color("c98b45"), # massa / casca
	"D": Color("8d5a2b"), # massa escura
	"z": Color("8d6e63"), # madeira
	"Z": Color("4e342e"), # madeira escura
	"f": Color("b0bec5"), # metal / vidro
	"F": Color("607d8b"), # metal sombra
	"H": Color("b87333"), # cobre
	"J": Color("e09a5a"), # cobre brilho
	"0": Color("212121"), # preto
	"5": Color("ff7043"), # fogo
	"6": Color("ffb300"), # chama
}

## Um pé de cada cultura por fase (de baixo para cima no canteiro).
## "sink" = quantas linhas do fim entram na terra (cenoura e batata aparecem no chão).
## "at" = colunas (dentro dos 12 px do canteiro) onde cada pé é desenhado.
const PLANT_SPRITES := {
	"cenoura": {
		"at": [1, 5, 9],
		"sprout": [
			"3.3",
			".2.",
		],
		"young": [
			"3.3",
			".3.",
			"323",
			".2.",
		],
		"grown": [
			"3.3",
			"343",
			"3.3",
			"232",
			"121",
			".1.",
		],
		"ready": [
			"3.3",
			"343",
			"3.3",
			"232",
			"121",
			"opO",
			".O.",
		],
		"sink": 2,
	},
	"batata": {
		"at": [1, 6],
		"sprout": [
			".3.3.",
			"..2..",
		],
		"young": [
			".3.3.",
			"32323",
			".212.",
		],
		"grown": [
			"..3..",
			".343.",
			"32323",
			"21212",
			".121.",
		],
		"ready": [
			".w.v.",
			"vyw3w",
			"32323",
			"21212",
			".121.",
			"bB.bb",
		],
		"sink": 1,
	},
	"tomate": {
		"at": [1, 6],
		"sprout": [
			"3.3",
			".2.",
		],
		"young": [
			"..t..",
			".3t3.",
			"32t2.",
			".2t23",
			"..t..",
		],
		"grown": [
			"..t..",
			".3t3.",
			"34t23",
			"21t12",
			"w2t2.",
			"x2t13",
			"12t21",
			"..t..",
		],
		"ready": [
			"..t..",
			".3t3.",
			"34tqr",
			"21trR",
			"qrt2.",
			"rRt13",
			"12t21",
			"..t..",
		],
	},
	"morango": {
		"at": [1, 7],
		"sprout": [
			"3.3",
			".2.",
		],
		"young": [
			".3.3.",
			"32323",
			".212.",
		],
		"grown": [
			"..w..",
			"3wyw3",
			"32w23",
			"21212",
			".121.",
		],
		"ready": [
			"3.3.3",
			"34323",
			"m212m",
			"ym1my",
			"M...M",
		],
	},
	"alface": {
		"at": [1, 6],
		"sprout": [
			"3.3",
			".2.",
		],
		"young": [
			".3.3.",
			"32323",
			".212.",
		],
		"grown": [
			"..3..",
			".343.",
			"33433",
			"23332",
		],
		"ready": [
			".343.",
			"34443",
			"34443",
			"23432",
			"12221",
		],
	},
	"trigo": {
		"at": [0],
		"sprout": [
			".3..3..3..3.",
			".2..2..2..2.",
		],
		"young": [
			".3..3..3..3.",
			"32.32.32.32.",
			".2..2..2..2.",
			".2..2..2..2.",
		],
		"grown": [
			".x..x..x..x.",
			".x..x..x..x.",
			"32.32.32.32.",
			".2..2..2..2.",
			".23.23.23.23",
			".2..2..2..2.",
			".1..1..1..1.",
		],
		"ready": [
			"j..j..j..j..",
			"gj.gj.gj.gj.",
			"gg.gg.gg.gg.",
			"Gg.Gg.Gg.Gg.",
			".G..G..G..G.",
			"gG.gG.gG.gG.",
			".G..G..G..G.",
			".G..G..G..G.",
		],
	},
	"milho": {
		"at": [1, 5, 9],
		"sprout": [
			"3.3",
			".2.",
		],
		"young": [
			".3.",
			"32.",
			".23",
			"32.",
			".2.",
		],
		"grown": [
			".x.",
			".2.",
			"32.",
			".23",
			"32.",
			".23",
			"32.",
			".2.",
			".1.",
		],
		"ready": [
			".t.",
			".2.",
			"32x",
			".2y",
			"32j",
			".2y",
			"32x",
			".23",
			".1.",
		],
	},
	"cana": {
		"at": [1, 7],
		"sprout": [
			"3..3",
			".22.",
		],
		"young": [
			"3..3",
			".33.",
			".kk.",
			".kK.",
		],
		"grown": [
			"3..3",
			"2332",
			".k3.",
			".kK.",
			".Kk.",
			".kk.",
			".Kk.",
		],
		"ready": [
			"3..3",
			"2342",
			"3kk2",
			".kK.",
			".Kk.",
			"3kk.",
			".kK.",
			".Kk.",
			".kK.",
		],
	},
	"abobora": {
		"at": [0],
		"sprout": [
			"..3.3...3.3.",
			"...2.....2..",
		],
		"young": [
			"..33....33..",
			".3443..3443.",
			"..12....21..",
			"1111111111..",
		],
		"grown": [
			"..33....33..",
			".3443..3443.",
			"32212yy21223",
			".1121yy1211.",
			"111.1xx1.111",
		],
		"ready": [
			".33..T3..33.",
			"3443.T..3443",
			"21aahaaAaa12",
			"1ahhaAaaAaa1",
			"1aaaaAaaAaA.",
			"11AAAAAAAA11",
		],
	},
}

## Ícones 5x4 das colheitas (mochila, prateleira e panela da cozinha).
const CROP_ICONS := {
	"cenoura": [
		"...32",
		"..o3.",
		".pO..",
		"o....",
	],
	"batata": [
		".bbb.",
		"bbBbb",
		"bBbbB",
		".BBB.",
	],
	"tomate": [
		".232.",
		"rqrrr",
		"rrrrR",
		".RRR.",
	],
	"morango": [
		".232.",
		"mymym",
		".mMm.",
		"..M..",
	],
	"abobora": [
		"..T..",
		"ahAaA",
		"aaAaA",
		".AAA.",
	],
	"alface": [
		".343.",
		"34443",
		"23432",
		".121.",
	],
	"trigo": [
		"j.j.j",
		"gGgGg",
		".GgG.",
		".g.g.",
	],
	"milho": [
		"...x.",
		"..yyx",
		".yjy.",
		"yyy..",
	],
	"cana": [
		"...32",
		"..kK.",
		".Kk..",
		"kk...",
	],
	"limao": [
		"..2..",
		".lll.",
		"llllL",
		".lLL.",
	],
	"laranja": [
		"..2..",
		".aha.",
		"aaaaA",
		".aAA.",
	],
	"goiaba": [
		".333.",
		"3uuu3",
		"3uUu3",
		".333.",
	],
	"maca": [
		"..T2.",
		".rqr.",
		"rrrrR",
		".rRR.",
	],
	"coco": [
		".cCc.",
		"cCccC",
		"cccCC",
		".CCC.",
	],
	"manteiga": [
		".EEe.",
		"EEEEe",
		"iiiii",
		".III.",
	],
	"farinha": [
		".S.S.",
		".sss.",
		"swwws",
		"SsssS",
	],
	"fuba": [
		".S.S.",
		".sss.",
		"syyys",
		"SsssS",
	],
	"acucar": [
		".S.S.",
		".sss.",
		"swnws",
		"SsssS",
	],
	"novelo": [
		".www.",
		"wfwfw",
		"wwfww",
		".www.",
	],
	"sueter": [
		"rr.rr",
		"rrrrr",
		".rrr.",
		".rRr.",
	],
	"pao": [
		".ddd.",
		"djdjd",
		"ddddD",
		".DDD.",
	],
}

## Pratos com formato próprio (7 de largura, apoiados embaixo). "*" = cor do prato,
## "+" = mais clara, "-" = mais escura; o resto usa PLANT_PAL.
const DISH_SPRITES := {
	"cake": [
		"....r..",
		".wwwww.",
		".*****.",
		".wwwww.",
		".*+***.",
		"iiiiiii",
		".IIIII.",
	],
	"pie": [
		"..dd...",
		".d+*d..",
		"d*+**dd",
		"ddddddd",
		"iiiiiii",
		".IIIII.",
	],
	"pudding": [
		"..---..",
		".-***-.",
		".*+***.",
		"*******",
		"iiiiiii",
		".IIIII.",
	],
	"jar": [
		".ZZZZZ.",
		".f+**f.",
		".f***f.",
		".f***f.",
		".f---f.",
		".fffff.",
	],
	"squares": [
		".**.**.",
		".+*.+*.",
		".**.**.",
		"iiiiiii",
		".IIIII.",
	],
	"apple": [
		"...z...",
		"...z...",
		"..***..",
		".*+***.",
		".*****.",
		"iiiiiii",
		".IIIII.",
	],
	"glass": [
		"....Z..",
		"..f*Zf.",
		"..f+*f.",
		"..f**f.",
		"..f**f.",
		"..ffff.",
	],
	"bread": [
		"..***..",
		".*+*+*.",
		"*******",
		"-------",
		"zzzzzzz",
	],
	"balls": [
		"...+*..",
		"...**..",
		".+*.+*.",
		".**.**.",
		"iiiiiii",
		".IIIII.",
	],
	"popcorn": [
		".w.w.w.",
		"wwwwwww",
		"rwrwrwr",
		".rwrwr.",
		"..rrr..",
	],
	"pamonha": [
		"...x...",
		".xxxx..",
		"x****x.",
		".x+**xx",
		"..xxx..",
		"iiiiiii",
		".IIIII.",
	],
	"sandwich": [
		".-----.",
		".*****.",
		"3333333",
		"yyyyyyy",
		".*****.",
		"iiiiiii",
		".IIIII.",
	],
}

## Ícones 10x8 da Loja (melhorias).
const UPGRADE_ICONS := {
	"vara": [
		"........z.",
		".......z.f",
		"......z..f",
		".....z...f",
		"....z....r",
		"...z......",
		"..Z.......",
		".Z........",
	],
	"regador": [
		"....FFF...",
		"...F...F..",
		"ffFfffffF.",
		".ffffffff.",
		"..fffffF..",
		"..fffffF..",
		"..fFffFF..",
		"..FFFFFF..",
	],
	"canteiro": [
		"....3.3...",
		".....2....",
		".....2....",
		"CCCCCCCCCC",
		"cCccCccCcc",
		"cccccccccc",
		"CCCCCCCCCC",
		"..........",
	],
	"cozinha": [
		"....RR....",
		"...RrrR...",
		"..RrrrrR..",
		".RrrrrrrR.",
		"..ssssss..",
		"..sDDsns..",
		"..sDDsss..",
		"..sDDsss..",
	],
	"cercado": [
		"..........",
		"z..z..z..z",
		"zzzzzzzzzz",
		"z..z..z..z",
		"zzzzzzzzzz",
		"z..z..z..z",
		"z..z..z..z",
		"3333333333",
	],
	"tacho": [
		"..........",
		"..........",
		"JJJJJJJ...",
		"HJJJJJHZZZ",
		"HHHHHHH...",
		".HHHHH....",
		"..........",
		"..........",
	],
	"forno": [
		"...RRRR...",
		"..RrrrrR..",
		".RrrrrrrR.",
		".Rr000rrR.",
		".Rr565rrR.",
		".Rr656rrR.",
		"RRRRRRRRRR",
		"zzzzzzzzzz",
	],
}


static func draw_rows(ci: CanvasItem, rows: Array, top_left: Vector2, pal: Dictionary) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch := row[x]
			if ch != ".":
				var c: Color = pal[ch]
				ci.draw_rect(Rect2(top_left.x + x, top_left.y + y, 1, 1), c)


## Fase da planta pelo progresso (0..1). Pronta tem sprite próprio.
static func plant_stage(prog: float, ready: bool) -> String:
	if ready:
		return "ready"
	if prog < 0.25:
		return "sprout"
	if prog < 0.6:
		return "young"
	return "grown"


## Desenha os pés de `id` em cima do canteiro `bed` (12 px de largura; topo = linha da terra).
## `t` é o tempo da animação: as folhas balançam de leve com o vento e a colheita pronta pula.
static func draw_crop(ci: CanvasItem, bed: Rect2, id: String, prog: float, ready: bool, t: float) -> void:
	var spec: Dictionary = PLANT_SPRITES[id]
	var stage := plant_stage(prog, ready)
	var rows: Array = spec[stage]
	var sink: int = int(spec.get("sink", 0)) if stage == "ready" else 0
	var top := bed.position.y - rows.size() + sink
	var cols: Array = spec["at"]
	for k in cols.size():
		var x: float = bed.position.x + int(cols[k])
		# o vento empurra só as duas linhas de cima, um pé de cada vez
		var sway := 1 if stage != "sprout" and fmod(t * 0.7 + k * 0.45, 3.0) < 0.35 else 0
		for y in rows.size():
			var row: String = rows[y]
			var dx := sway if y < 2 else 0
			for cx in row.length():
				var ch := row[cx]
				if ch != ".":
					var c: Color = PLANT_PAL[ch]
					ci.draw_rect(Rect2(x + cx + dx, top + y, 1, 1), c)


## Desenha um sprite com o canto inferior central em `foot`.
static func draw_sprite(ci: CanvasItem, rows: Array[String], foot: Vector2, flip: bool = false) -> void:
	var h := rows.size()
	var w := rows[0].length()
	var origin := Vector2(floorf(foot.x - w / 2.0), foot.y - h)
	for y in h:
		var row: String = rows[y]
		for x in w:
			var ch := row[x]
			if ch == ".":
				continue
			var c: Color = PALETTE[ch]
			var px: int = (w - 1 - x) if flip else x
			ci.draw_rect(Rect2(origin.x + px, origin.y + y, 1, 1), c)


static func draw_at(ci: CanvasItem, rows: Array[String], top_left: Vector2) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch := row[x]
			if ch != ".":
				var c: Color = PALETTE[ch]
				ci.draw_rect(Rect2(top_left.x + x, top_left.y + y, 1, 1), c)


## Peixe genérico 7x4 com a cor da espécie.
static func draw_fish(ci: CanvasItem, top_left: Vector2, body: Color, flip: bool = false) -> void:
	var shape: Array[String] = [
		"..bbb..",
		"bbbbbeb",
		"bbbbbbb",
		"..bbb..",
	]
	var dark := body.darkened(0.35)
	for y in shape.size():
		for x in 7:
			var ch := shape[y][x]
			if ch == ".":
				continue
			var c := body if ch == "b" else Color("1b1b1b")
			if y == 0 and ch == "b":
				c = dark
			var px: int = (6 - x) if flip else x
			ci.draw_rect(Rect2(top_left.x + px, top_left.y + y, 1, 1), c)
	# cauda
	var tx: float = top_left.x + (7.0 if flip else -1.0)
	ci.draw_rect(Rect2(tx, top_left.y, 1, 1), dark)
	ci.draw_rect(Rect2(tx, top_left.y + 3, 1, 1), dark)


## Pegador de arrasto: 2x3 pontinhos.
static func draw_grip(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color(0.2, 0.15, 0.1, 0.75))
	for gx in 2:
		for gy in 3:
			ci.draw_rect(Rect2(r.position.x + 2 + gx * 2, r.position.y + 1 + gy * 2, 1, 1), Color.WHITE)


## Botão de fixar (7x7): alfinete; fundo amarelo quando fixado.
static func draw_pin(ci: CanvasItem, r: Rect2, pinned: bool) -> void:
	ci.draw_rect(r, Color("f9a825") if pinned else Color(0.2, 0.15, 0.1, 0.75))
	var w := Color.WHITE
	var p := r.position
	# cabeça, haste e ponta
	ci.draw_rect(Rect2(p.x + 2, p.y + 1, 3, 2), w if pinned else Color("e53935"))
	ci.draw_rect(Rect2(p.x + 1, p.y + 3, 5, 1), w)
	ci.draw_rect(Rect2(p.x + 3, p.y + 4, 1, 2), w)


## Ícone de ingrediente que cabe em 5x4 (prateleira e panela da cozinha).
static func draw_item(ci: CanvasItem, top_left: Vector2, id: String) -> void:
	var x := top_left.x
	var y := top_left.y
	if CROP_ICONS.has(id):
		var rows: Array = CROP_ICONS[id]
		draw_rows(ci, rows, top_left, PLANT_PAL)
		return
	if GameData.FISH.has(id):
		var body: Color = GameData.fish(id)["color"]
		if id == "bota":
			ci.draw_rect(Rect2(x + 1, y, 2, 3), body)
			ci.draw_rect(Rect2(x + 1, y + 3, 4, 1), body)
			return
		ci.draw_rect(Rect2(x + 1, y + 1, 3, 2), body)
		ci.draw_rect(Rect2(x + 3, y + 1, 1, 1), Color("1b1b1b"))
		ci.draw_rect(Rect2(x, y, 1, 1), body.darkened(0.35))
		ci.draw_rect(Rect2(x, y + 3, 1, 1), body.darkened(0.35))
		ci.draw_rect(Rect2(x, y + 1, 1, 2), body.darkened(0.2))
		return
	match id:
		"ovo", "leite", "trufa", "la":
			draw_product(ci, Vector2(x + 1, y), id)
		"queijo":
			ci.draw_rect(Rect2(x, y + 1, 5, 3), Color("ffca28"))
			ci.draw_rect(Rect2(x + 2, y, 3, 1), Color("ffca28"))
			ci.draw_rect(Rect2(x + 1, y + 2, 1, 1), Color("f9a825"))
			ci.draw_rect(Rect2(x + 3, y + 1, 1, 1), Color("f9a825"))
		"maionese":
			ci.draw_rect(Rect2(x + 1, y, 3, 1), Color("1e88e5"))
			ci.draw_rect(Rect2(x + 1, y + 1, 3, 3), Color("fff8e1"))
			ci.draw_rect(Rect2(x + 1, y + 2, 3, 1), Color("ffe082"))
		"azeite_trufa":
			ci.draw_rect(Rect2(x + 2, y, 1, 1), Color("5d4037"))
			ci.draw_rect(Rect2(x + 1, y + 1, 3, 3), Color("9ccc65"))
			ci.draw_rect(Rect2(x + 2, y + 2, 1, 1), Color("5d4037"))
		_:
			ci.draw_rect(Rect2(x + 1, y + 1, 3, 3), Color("bdbdbd"))


## Prato servido (7x4): prato branco com a comida em cima. Gororoba ganha uma mosca.
static func draw_dish(ci: CanvasItem, top_left: Vector2, dish: String) -> void:
	var x := top_left.x
	var y := top_left.y
	var food: Color = GameData.DISH_COLORS.get(dish, Color("bcaaa4"))
	var shape := str(GameData.DISH_SHAPES.get(dish, ""))
	if shape != "":
		var rows: Array = DISH_SPRITES[shape]
		# apoiado na mesma linha de baixo do prato comum (5 de altura)
		var top := y + 5 - rows.size()
		for ry in rows.size():
			var row: String = rows[ry]
			for rx in row.length():
				var ch := row[rx]
				if ch == ".":
					continue
				var c: Color
				match ch:
					"*":
						c = food
					"+":
						c = food.lightened(0.35)
					"-":
						c = food.darkened(0.3)
					_:
						c = PLANT_PAL[ch]
				ci.draw_rect(Rect2(x + rx, top + ry, 1, 1), c)
		return
	ci.draw_rect(Rect2(x, y + 3, 7, 1), Color("eceff1"))
	ci.draw_rect(Rect2(x + 1, y + 4, 5, 1), Color("b0bec5"))
	ci.draw_rect(Rect2(x + 1, y + 1, 5, 2), food)
	ci.draw_rect(Rect2(x + 2, y, 3, 1), food)
	ci.draw_rect(Rect2(x + 2, y + 1, 1, 1), food.lightened(0.35))
	if dish == GameData.FAIL_DISH:
		ci.draw_rect(Rect2(x + 5, y - 2, 1, 1), Color("212121"))
		ci.draw_rect(Rect2(x + 1, y - 1, 1, 1), Color("212121"))


## ---------------------------------------------------------------- árvores do pomar
## Copas desenhadas por código: elipse com borda recortada e luz vindo de cima à esquerda.
const TREE_LOOKS := {
	"limoeiro": {"rx": 7, "ry": 5, "trunk": 7, "leaf": ["2f6b2a", "4f9a35", "86c34a", "c5e17a"], "bark": "7a5a3c"},
	"laranjeira": {"rx": 8, "ry": 6, "trunk": 7, "leaf": ["1f4f24", "2f7a32", "4fa043", "8fd067"], "bark": "6d4c2f"},
	"goiabeira": {"rx": 8, "ry": 5, "trunk": 8, "leaf": ["3b5e26", "5e8a34", "8db552", "c2dc84"], "bark": "a07850"},
	"macieira": {"rx": 8, "ry": 6, "trunk": 7, "leaf": ["2a5a2c", "3f8a3c", "6fb54f", "a8dc78"], "bark": "5d4030"},
}
## onde as frutas aparecem na copa (relativo ao centro, para rx=8, ry=6)
const FRUIT_SPOTS: Array[Vector2i] = [
	Vector2i(-4, 1), Vector2i(3, 0), Vector2i(0, 3), Vector2i(-2, -2), Vector2i(5, 3), Vector2i(-6, -1),
]


## Ruído fixo por pixel (mesma árvore desenha sempre igual).
static func _hash(x: int, y: int, seed: int) -> float:
	var h := (x * 374761393 + y * 668265263 + seed * 2147483647) & 0x7fffffff
	h = (h ^ (h >> 13)) * 1274126177
	return float(h & 0xffff) / 65535.0


## Árvore com a base em `foot`. growth 0..1 até ficar adulta; stock = frutas no pé;
## flowering = flores brancas (perto da próxima colheita); mini = versão pequena para ícones.
static func draw_tree(ci: CanvasItem, foot: Vector2, kind: String, growth: float, stock: int, flowering: bool, t: float, mini: bool = false) -> void:
	var fruit_color: Color = GameData.FRUITS[str(GameData.tree(kind)["fruit"])]["color"]
	if kind == "coqueiro":
		_draw_palm(ci, foot, growth, stock, fruit_color, t, mini)
		return
	var look: Dictionary = TREE_LOOKS[kind]
	var leaf: Array = look["leaf"]
	var bark := Color(str(look["bark"]))
	var g := 0.4 if mini else lerpf(0.3, 1.0, growth)
	if growth < 0.15 and not mini:
		# muda: varinha com duas folhas
		ci.draw_rect(Rect2(foot.x, foot.y - 4, 1, 4), bark)
		ci.draw_rect(Rect2(foot.x - 1, foot.y - 5, 1, 1), Color(str(leaf[2])))
		ci.draw_rect(Rect2(foot.x + 1, foot.y - 4, 1, 1), Color(str(leaf[1])))
		ci.draw_rect(Rect2(foot.x, foot.y - 5, 1, 1), Color(str(leaf[3])))
		return
	var rx := maxi(2, roundi(float(look["rx"]) * g))
	var ry := maxi(2, roundi(float(look["ry"]) * g))
	var trunk := maxi(2, roundi(float(look["trunk"]) * g))
	var cx := foot.x
	var cy := foot.y - trunk - ry
	# tronco (2 px; adulto ganha galhos em V)
	var tw := 2 if g > 0.5 else 1
	ci.draw_rect(Rect2(cx - tw / 2, cy, tw, foot.y - cy), bark)
	ci.draw_rect(Rect2(cx - tw / 2, cy, 1, foot.y - cy), bark.lightened(0.2))
	if g > 0.7:
		ci.draw_rect(Rect2(cx - 2, cy + 1, 1, 2), bark)
		ci.draw_rect(Rect2(cx + 2, cy + 1, 1, 2), bark)
		ci.draw_rect(Rect2(cx - 2, foot.y - 1, 5, 1), bark.darkened(0.2))
	var seed := kind.length() * 7 + kind.unicode_at(0)
	for dy in range(-ry, ry + 1):
		for dx in range(-rx, rx + 1):
			var nx := float(dx) / (rx + 0.5)
			var ny := float(dy) / (ry + 0.5)
			var d := nx * nx + ny * ny
			var n := _hash(dx, dy, seed)
			if d > 1.0 or (d > 0.72 and n < 0.35):
				continue
			var light := -nx * 0.45 - ny * 0.85 + (n - 0.5) * 0.7
			var c: String
			if light > 0.75:
				c = leaf[3]
			elif light > 0.15:
				c = leaf[2]
			elif light > -0.45:
				c = leaf[1]
			else:
				c = leaf[0]
			ci.draw_rect(Rect2(cx + dx, cy + dy, 1, 1), Color(c))
	if flowering and not mini:
		for k in 4:
			var sp: Vector2i = FRUIT_SPOTS[(k * 2 + 1) % FRUIT_SPOTS.size()]
			ci.draw_rect(Rect2(cx + roundi(sp.x * rx / 8.0), cy + roundi(sp.y * ry / 6.0) - 1, 1, 1), Color("fafafa"))
	var shown := mini_i(stock, FRUIT_SPOTS.size())
	for k in shown:
		var sp: Vector2i = FRUIT_SPOTS[k]
		var fx := cx + roundi(sp.x * rx / 8.0)
		var fy := cy + roundi(sp.y * ry / 6.0)
		var size := 1 if mini else 2
		ci.draw_rect(Rect2(fx, fy, size, size), fruit_color)
		ci.draw_rect(Rect2(fx, fy, 1, 1), fruit_color.lightened(0.4))
		if size == 2:
			ci.draw_rect(Rect2(fx + 1, fy + 1, 1, 1), fruit_color.darkened(0.25))


static func mini_i(a: int, b: int) -> int:
	return a if a < b else b


## Coqueiro: tronco alto em gomos inclinado, folhas compridas que sobem e caem, cocos na copa.
static func _draw_palm(ci: CanvasItem, foot: Vector2, growth: float, stock: int, fruit: Color, t: float, mini: bool) -> void:
	var g := 0.45 if mini else lerpf(0.3, 1.0, growth)
	var h := maxi(3, roundi(16.0 * g))
	var bark := Color("a1887f")
	var leaf_dark := Color("2e6b2a")
	var leaf := Color("4f9a35")
	var leaf_light := Color("8bc34a")
	var top := foot
	for k in h:
		var lean := roundi(float(k) / h * 2.0 * g)
		var c := bark.darkened(0.3) if k % 3 == 0 else bark
		ci.draw_rect(Rect2(foot.x + lean, foot.y - 1 - k, 2, 1), c)
		ci.draw_rect(Rect2(foot.x + lean, foot.y - 1 - k, 1, 1), c.lightened(0.15))
		top = Vector2(foot.x + lean, foot.y - 1 - k)
	var sway := 1.0 if fmod(t * 0.6, 3.0) < 0.4 else 0.0
	var length := maxi(3, roundi(9.0 * g))
	# [direção x, subida]: as de fora caem logo, as do meio sobem antes de cair
	var fronds := [[-1.0, 0.45], [-0.75, 0.9], [-0.35, 1.2], [0.35, 1.2], [0.75, 0.9], [1.0, 0.45]]
	for fr: Array in fronds:
		var dir: float = fr[0]
		var rise: float = fr[1]
		for i in range(1, length + 1):
			var fi := float(i)
			var px := top.x + 1 + roundf(dir * fi) + (sway * signf(dir) if i > length - 2 else 0.0)
			var py := top.y + roundf(-rise * fi * 0.7 + fi * fi * 0.075)
			ci.draw_rect(Rect2(px, py, 1, 1), leaf_light if i < length / 2 else leaf)
			if i > 1 and i < length:
				ci.draw_rect(Rect2(px, py + 1, 1, 1), leaf_dark)
	ci.draw_rect(Rect2(top.x, top.y - 1, 2, 2), leaf)
	var spots := [Vector2(-1, 1), Vector2(2, 1), Vector2(0, 2), Vector2(1, 0)]
	for k in mini_i(stock, spots.size()):
		var sp: Vector2 = spots[k]
		var size := 1 if mini else 2
		ci.draw_rect(Rect2(top.x + sp.x, top.y + sp.y, size, size), fruit)
		ci.draw_rect(Rect2(top.x + sp.x, top.y + sp.y, 1, 1), fruit.lightened(0.3))


## ---------------------------------------------------------------- ícones (Loja, Mochila, Oficina)
## Caixa de 10x8 pixels lógicos. kind: "item", "seed", "animal", "tree", "upgrade".
static func draw_icon(ci: CanvasItem, id: String, kind: String) -> void:
	match kind:
		"seed":
			# pacotinho de sementes com a planta desenhada
			ci.draw_rect(Rect2(2, 0, 7, 8), PLANT_PAL["S"])
			ci.draw_rect(Rect2(2, 0, 6, 7), PLANT_PAL["s"])
			ci.draw_rect(Rect2(2, 0, 6, 1), PLANT_PAL["n"])
			draw_item(ci, Vector2(3, 2), id)
		"animal":
			var rows := animal_rows(id, true)
			draw_sprite(ci, rows, Vector2(5, 8), false)
		"tree":
			draw_tree(ci, Vector2(5, 8), id, 1.0, 3, false, 0.0, true)
		"upgrade":
			if id == "pomar":
				draw_tree(ci, Vector2(5, 8), "macieira", 1.0, 3, false, 0.0, true)
			elif UPGRADE_ICONS.has(id):
				draw_rows(ci, UPGRADE_ICONS[id], Vector2.ZERO, PLANT_PAL)
		_:
			if GameData.KITCHEN_RECIPES.has(id) or id == GameData.FAIL_DISH:
				draw_dish(ci, Vector2(1, 3), id)
			else:
				draw_item(ci, Vector2(2, 2), id)
