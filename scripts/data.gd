class_name GameData
extends RefCounted
## Tabelas de conteúdo: culturas, frutas, peixes, animais, receitas, conquistas e upgrades. Números iniciais, ajuste à vontade.

const CROP_ORDER: Array[String] = ["cenoura", "alface", "batata", "trigo", "milho", "tomate", "cana", "morango", "abobora"]

## seed: preço da semente | sell: venda da colheita | grow: segundos reais até ficar pronta
## Balanceado para ~4 moedas/min por canteiro; as lentas rendem um pouco menos por minuto,
## mas pedem menos cliques (boas para deixar crescendo com o jogo fechado).
const CROPS := {
	"cenoura": {"name": "Cenoura", "seed": 3, "sell": 6, "grow": 45, "color": Color("f08a24"), "leaf": Color("4caf50")},
	"alface": {"name": "Alface", "seed": 4, "sell": 9, "grow": 75, "color": Color("9ccc65"), "leaf": Color("558b2f")},
	"batata": {"name": "Batata", "seed": 6, "sell": 14, "grow": 120, "color": Color("c8a165"), "leaf": Color("6b8e23")},
	"trigo": {"name": "Trigo", "seed": 8, "sell": 20, "grow": 180, "color": Color("e6c35c"), "leaf": Color("9e9d24")},
	"milho": {"name": "Milho", "seed": 10, "sell": 26, "grow": 240, "color": Color("ffd54f"), "leaf": Color("689f38")},
	"tomate": {"name": "Tomate", "seed": 12, "sell": 32, "grow": 300, "color": Color("e53935"), "leaf": Color("388e3c")},
	"cana": {"name": "Cana", "seed": 12, "sell": 36, "grow": 360, "color": Color("c5d86d"), "leaf": Color("7cb342")},
	"morango": {"name": "Morango", "seed": 25, "sell": 80, "grow": 900, "color": Color("ff4f81"), "leaf": Color("2e7d32")},
	"abobora": {"name": "Abóbora", "seed": 50, "sell": 190, "grow": 2400, "color": Color("ff9800"), "leaf": Color("558b2f")},
}

const FISH_ORDER: Array[String] = ["bota", "lambari", "tilapia", "tucunare", "dourado", "pirarucu"]

## weight: chance relativa | speed: velocidade do marcador no minigame | min_rod: nível de vara mínimo
const FISH := {
	"bota": {"name": "Bota velha", "sell": 1, "weight": 10, "speed": 1.0, "min_rod": 1, "color": Color("6d4c41")},
	"lambari": {"name": "Lambari", "sell": 4, "weight": 40, "speed": 1.2, "min_rod": 1, "color": Color("b0bec5")},
	"tilapia": {"name": "Tilápia", "sell": 10, "weight": 30, "speed": 1.6, "min_rod": 1, "color": Color("78909c")},
	"tucunare": {"name": "Tucunaré", "sell": 25, "weight": 14, "speed": 2.2, "min_rod": 2, "color": Color("cddc39")},
	"dourado": {"name": "Dourado", "sell": 60, "weight": 6, "speed": 2.8, "min_rod": 3, "color": Color("ffc107")},
	"pirarucu": {"name": "Pirarucu", "sell": 150, "weight": 2, "speed": 3.4, "min_rod": 4, "color": Color("8d2b2b")},
}

## ---------------------------------------------------------------- cercado

const PET_AREA_COST := 150
const PET_SLOTS := 4
## produtos acumulam no animal até este limite (para quem volta depois de um tempo)
const ANIMAL_STOCK_MAX := 3
const ANIMAL_ORDER: Array[String] = ["galinha", "ovelha", "vaca", "porco"]

## cost: preço do filhote | grow: segundos até ficar adulto | cycle: segundos entre produtos
const ANIMALS := {
	"galinha": {"name": "Galinha", "cost": 40, "grow": 120, "cycle": 90, "product": "ovo"},
	"ovelha": {"name": "Ovelha", "cost": 120, "grow": 600, "cycle": 270, "product": "la"},
	"vaca": {"name": "Vaca", "cost": 250, "grow": 900, "cycle": 300, "product": "leite"},
	"porco": {"name": "Porco", "cost": 400, "grow": 1200, "cycle": 720, "product": "trufa"},
}

## ---------------------------------------------------------------- pomar

const ORCHARD_COST := 500
const ORCHARD_SLOTS := 4
## ciclos de frutas que ficam esperando no pé
const TREE_STOCK_CYCLES := 2
const TREE_ORDER: Array[String] = ["limoeiro", "laranjeira", "goiabeira", "macieira", "coqueiro"]

## cost: muda | grow: segundos até dar fruto | cycle: segundos entre colheitas | yield: frutas por ciclo
const TREES := {
	"limoeiro": {"name": "Limoeiro", "cost": 150, "grow": 600, "cycle": 360, "fruit": "limao", "yield": 3},
	"laranjeira": {"name": "Laranjeira", "cost": 220, "grow": 900, "cycle": 420, "fruit": "laranja", "yield": 3},
	"goiabeira": {"name": "Goiabeira", "cost": 300, "grow": 1200, "cycle": 480, "fruit": "goiaba", "yield": 3},
	"macieira": {"name": "Macieira", "cost": 380, "grow": 1500, "cycle": 540, "fruit": "maca", "yield": 3},
	"coqueiro": {"name": "Coqueiro", "cost": 500, "grow": 2400, "cycle": 720, "fruit": "coco", "yield": 2},
}

const FRUIT_ORDER: Array[String] = ["limao", "laranja", "goiaba", "maca", "coco"]
const FRUITS := {
	"limao": {"name": "Limão", "sell": 10, "color": Color("c0d730")},
	"laranja": {"name": "Laranja", "sell": 14, "color": Color("ff9a1f")},
	"goiaba": {"name": "Goiaba", "sell": 16, "color": Color("f06292")},
	"maca": {"name": "Maçã", "sell": 20, "color": Color("e53935")},
	"coco": {"name": "Coco", "sell": 45, "color": Color("5a3a22")},
}

## produtos dos animais, itens da Oficina e pratos da Cozinha
const GOODS_ORDER: Array[String] = [
	"ovo", "la", "leite", "trufa",
	"maionese", "queijo", "manteiga", "farinha", "fuba", "acucar", "novelo", "sueter", "azeite_trufa",
	"omelete", "salada", "salada_verde", "pure", "salada_batata", "lambari_frito", "peixe_assado",
	"moqueca", "suco_laranja", "limonada", "pamonha", "pipoca", "bolo", "quiche", "pizza",
	"dourado_brasa", "sorvete", "pure_trufado", "caldo_pirarucu", "sopa", "sanduiche",
	"goiabada", "cocada", "doce_leite", "geleia_morango", "maca_caramelada", "doce_abobora",
	"pao", "pao_queijo", "bolo_cenoura", "bolo_fuba", "bolo_laranja", "torta_maca", "torta_limao",
	"torta_abobora", "pudim",
	"gororoba",
]
const GOODS := {
	"ovo": {"name": "Ovo", "sell": 8},
	"la": {"name": "Lã", "sell": 25},
	"leite": {"name": "Leite", "sell": 32},
	"trufa": {"name": "Trufa", "sell": 80},
	"maionese": {"name": "Maionese", "sell": 30},
	"queijo": {"name": "Queijo", "sell": 100},
	"manteiga": {"name": "Manteiga", "sell": 45},
	"farinha": {"name": "Farinha", "sell": 55},
	"fuba": {"name": "Fubá", "sell": 70},
	"acucar": {"name": "Açúcar", "sell": 50},
	"novelo": {"name": "Novelo de lã", "sell": 40},
	"sueter": {"name": "Suéter", "sell": 170},
	"azeite_trufa": {"name": "Azeite de trufa", "sell": 220},
	"omelete": {"name": "Omelete", "sell": 75},
	"salada": {"name": "Salada da horta", "sell": 85},
	"salada_verde": {"name": "Salada verde", "sell": 80},
	"pure": {"name": "Purê de batata", "sell": 95},
	"salada_batata": {"name": "Salada de batata", "sell": 95},
	"lambari_frito": {"name": "Lambari frito", "sell": 27},
	"peixe_assado": {"name": "Peixe assado", "sell": 60},
	"moqueca": {"name": "Moqueca de tilápia", "sell": 120},
	"suco_laranja": {"name": "Suco de laranja", "sell": 65},
	"limonada": {"name": "Limonada", "sell": 110},
	"pamonha": {"name": "Pamonha", "sell": 125},
	"pipoca": {"name": "Pipoca", "sell": 145},
	"bolo": {"name": "Bolo de morango", "sell": 180},
	"quiche": {"name": "Quiche de queijo", "sell": 175},
	"pizza": {"name": "Pizza caipira", "sell": 210},
	"dourado_brasa": {"name": "Dourado na brasa", "sell": 105},
	"sorvete": {"name": "Sorvete de morango", "sell": 290},
	"pure_trufado": {"name": "Purê trufado", "sell": 290},
	"caldo_pirarucu": {"name": "Caldo de pirarucu", "sell": 255},
	"sopa": {"name": "Sopa de abóbora", "sell": 310},
	"sanduiche": {"name": "Sanduíche caipira", "sell": 400},
	"goiabada": {"name": "Goiabada", "sell": 145},
	"cocada": {"name": "Cocada", "sell": 210},
	"doce_leite": {"name": "Doce de leite", "sell": 170},
	"geleia_morango": {"name": "Geleia de morango", "sell": 295},
	"maca_caramelada": {"name": "Maçã do amor", "sell": 110},
	"doce_abobora": {"name": "Doce de abóbora", "sell": 335},
	"pao": {"name": "Pão caseiro", "sell": 175},
	"pao_queijo": {"name": "Pão de queijo", "sell": 245},
	"bolo_cenoura": {"name": "Bolo de cenoura", "sell": 120},
	"bolo_fuba": {"name": "Bolo de fubá", "sell": 165},
	"bolo_laranja": {"name": "Bolo de laranja", "sell": 135},
	"torta_maca": {"name": "Torta de maçã", "sell": 210},
	"torta_limao": {"name": "Torta de limão", "sell": 180},
	"torta_abobora": {"name": "Torta de abóbora", "sell": 425},
	"pudim": {"name": "Pudim", "sell": 185},
	"gororoba": {"name": "Gororoba", "sell": 1},
}

## "Vender tudo" guarda estes: ingredientes que dão trabalho para conseguir de novo.
const SELL_ALL_KEEPS: Array[String] = [
	"ovo", "leite", "trufa", "la", "queijo", "maionese", "manteiga", "farinha", "fuba", "acucar",
	"novelo", "azeite_trufa", "pao",
]

## Oficina (receitas sempre visíveis): item resultante -> ingredientes {id: quantidade}
const RECIPE_ORDER: Array[String] = ["maionese", "queijo", "manteiga", "farinha", "fuba", "acucar", "novelo", "sueter", "azeite_trufa"]
const RECIPES := {
	"maionese": {"ovo": 2},
	"queijo": {"leite": 2},
	"manteiga": {"leite": 1},
	"farinha": {"trigo": 2},
	"fuba": {"milho": 2},
	"acucar": {"cana": 1},
	"novelo": {"la": 1},
	"sueter": {"novelo": 3},
	"azeite_trufa": {"trufa": 2},
}

## ---------------------------------------------------------------- cozinha

const KITCHEN_COST := 250
const POT_SIZE := 4
const FAIL_DISH := "gororoba"

## Melhorias da cozinha: cada uma libera um grupo de receitas.
const KITCHEN_TOOL_ORDER: Array[String] = ["tacho", "forno"]
const KITCHEN_TOOLS := {
	"tacho": {"name": "Tacho de cobre", "cost": 300, "desc": "doces de panela: goiabada, cocada, doce de leite..."},
	"forno": {"name": "Forno a lenha", "cost": 450, "desc": "pães, bolos, tortas e pudim"},
}

## O que pode ir na panela
const KITCHEN_INGREDIENTS: Array[String] = [
	"cenoura", "alface", "batata", "trigo", "milho", "tomate", "cana", "morango", "abobora",
	"limao", "laranja", "goiaba", "maca", "coco",
	"bota", "lambari", "tilapia", "tucunare", "dourado", "pirarucu",
	"ovo", "leite", "trufa", "queijo", "maionese", "manteiga", "farinha", "fuba", "acucar", "azeite_trufa",
	"pao",
]

## Pratos: começam escondidos; são descobertos acertando a combinação na panela
## ou revelados por conquistas. "fogao" não precisa de melhoria.
const KITCHEN_ORDER: Array[String] = [
	"omelete", "salada", "salada_verde", "pure", "salada_batata", "lambari_frito", "peixe_assado",
	"moqueca", "suco_laranja", "limonada", "pamonha", "pipoca", "bolo", "quiche", "pizza",
	"dourado_brasa", "sorvete", "pure_trufado", "caldo_pirarucu", "sopa", "sanduiche",
	"goiabada", "cocada", "doce_leite", "geleia_morango", "maca_caramelada", "doce_abobora",
	"pao", "pao_queijo", "bolo_cenoura", "bolo_fuba", "bolo_laranja", "torta_maca", "torta_limao",
	"torta_abobora", "pudim",
]
const KITCHEN_RECIPES := {
	"omelete": {"ovo": 2, "tomate": 1},
	"salada": {"cenoura": 1, "tomate": 1, "batata": 1},
	"salada_verde": {"alface": 2, "tomate": 1},
	"pure": {"batata": 2, "leite": 1},
	"salada_batata": {"batata": 2, "maionese": 1},
	"lambari_frito": {"lambari": 3},
	"peixe_assado": {"tucunare": 1, "batata": 1},
	"moqueca": {"tilapia": 1, "tomate": 1, "leite": 1},
	"suco_laranja": {"laranja": 3},
	"limonada": {"limao": 2, "acucar": 1},
	"pamonha": {"milho": 2, "leite": 1},
	"pipoca": {"milho": 2, "manteiga": 1},
	"bolo": {"ovo": 1, "leite": 1, "morango": 1},
	"quiche": {"ovo": 2, "queijo": 1},
	"pizza": {"tomate": 1, "queijo": 1, "ovo": 1},
	"dourado_brasa": {"dourado": 1, "cenoura": 1},
	"sorvete": {"morango": 2, "leite": 1},
	"pure_trufado": {"batata": 1, "trufa": 1, "queijo": 1},
	"caldo_pirarucu": {"pirarucu": 1, "batata": 1, "cenoura": 1},
	"sopa": {"abobora": 1, "leite": 1},
	"sanduiche": {"pao": 1, "queijo": 1, "alface": 1},
	"goiabada": {"goiaba": 3, "acucar": 1},
	"cocada": {"coco": 2, "acucar": 1},
	"doce_leite": {"leite": 2, "acucar": 1},
	"geleia_morango": {"morango": 2, "acucar": 1},
	"maca_caramelada": {"maca": 1, "acucar": 1},
	"doce_abobora": {"abobora": 1, "acucar": 1},
	"pao": {"farinha": 2, "ovo": 1},
	"pao_queijo": {"farinha": 1, "queijo": 1, "ovo": 1},
	"bolo_cenoura": {"cenoura": 2, "farinha": 1, "ovo": 1},
	"bolo_fuba": {"fuba": 1, "ovo": 1, "leite": 1},
	"bolo_laranja": {"laranja": 2, "farinha": 1, "ovo": 1},
	"torta_maca": {"maca": 2, "farinha": 1, "manteiga": 1},
	"torta_limao": {"limao": 2, "farinha": 1, "manteiga": 1},
	"torta_abobora": {"abobora": 1, "farinha": 1, "acucar": 1, "ovo": 1},
	"pudim": {"leite": 2, "ovo": 1, "acucar": 1},
}
## Pratos que precisam de melhoria (o resto vai no fogão).
const RECIPE_TOOLS := {
	"goiabada": "tacho", "cocada": "tacho", "doce_leite": "tacho", "geleia_morango": "tacho",
	"maca_caramelada": "tacho", "doce_abobora": "tacho",
	"pao": "forno", "pao_queijo": "forno", "bolo_cenoura": "forno", "bolo_fuba": "forno",
	"bolo_laranja": "forno", "torta_maca": "forno", "torta_limao": "forno", "torta_abobora": "forno",
	"pudim": "forno",
}

## Conquistas: somam as estatísticas listadas em "stats" até "target" e revelam uma receita
## ("reveals") e/ou dão moedas ("reward").
## Estatísticas: fish_, harvest_, fruit_, product_, craft_, cook_ (+ cook_total, cook_tacho,
## cook_forno, harvest_total, fruit_total, earned). As que começam com "@" são calculadas na hora.
const ACHIEVEMENTS := [
	{"id": "lambari", "name": "Cardume", "desc": "Pesque 15 lambaris", "stats": ["fish_lambari"], "target": 15, "reveals": "lambari_frito"},
	{"id": "tilapia", "name": "Tilápia de domingo", "desc": "Pesque 8 tilápias", "stats": ["fish_tilapia"], "target": 8, "reveals": "moqueca"},
	{"id": "tucunare", "name": "Briga boa", "desc": "Pesque 3 tucunarés", "stats": ["fish_tucunare"], "target": 3, "reveals": "peixe_assado"},
	{"id": "dourado", "name": "Ouro no anzol", "desc": "Pesque 5 dourados", "stats": ["fish_dourado"], "target": 5, "reveals": "dourado_brasa"},
	{"id": "pirarucu", "name": "Lenda do lago", "desc": "Pesque um pirarucu", "stats": ["fish_pirarucu"], "target": 1, "reveals": "caldo_pirarucu"},
	{"id": "pescador", "name": "Pescador de verdade", "desc": "Pesque 40 peixes", "stats": ["fish_lambari", "fish_tilapia", "fish_tucunare", "fish_dourado", "fish_pirarucu"], "target": 40, "reveals": "sopa"},
	{"id": "botas", "name": "Sapateiro do lago", "desc": "Pesque 10 botas velhas", "stats": ["fish_bota"], "target": 10, "reward": 150},
	{"id": "alface", "name": "Folha verde", "desc": "Colha 15 alfaces", "stats": ["harvest_alface"], "target": 15, "reveals": "salada_verde"},
	{"id": "batata", "name": "Batateiro", "desc": "Colha 20 batatas", "stats": ["harvest_batata"], "target": 20, "reveals": "pure"},
	{"id": "trigo", "name": "Mar de trigo", "desc": "Colha 20 trigos", "stats": ["harvest_trigo"], "target": 20, "reveals": "pao"},
	{"id": "milho", "name": "Espiga dourada", "desc": "Colha 20 milhos", "stats": ["harvest_milho"], "target": 20, "reveals": "pamonha"},
	{"id": "tomate", "name": "Mão vermelha", "desc": "Colha 15 tomates", "stats": ["harvest_tomate"], "target": 15, "reveals": "salada"},
	{"id": "cana", "name": "Canavial", "desc": "Colha 10 canas", "stats": ["harvest_cana"], "target": 10, "reveals": "doce_leite"},
	{"id": "morango", "name": "Doce colheita", "desc": "Colha 10 morangos", "stats": ["harvest_morango"], "target": 10, "reveals": "sorvete"},
	{"id": "abobora", "name": "Abóbora gigante", "desc": "Colha 5 abóboras", "stats": ["harvest_abobora"], "target": 5, "reveals": "doce_abobora"},
	{"id": "fazendeiro", "name": "Fazendeiro de mão cheia", "desc": "Colha 100 plantas", "stats": ["harvest_total"], "target": 100, "reveals": "torta_limao"},
	{"id": "ovos", "name": "Granja feliz", "desc": "Colete 15 ovos", "stats": ["product_ovo"], "target": 15, "reveals": "quiche"},
	{"id": "leite", "name": "Leiteria", "desc": "Colete 12 leites", "stats": ["product_leite"], "target": 12, "reveals": "pudim"},
	{"id": "la", "name": "Tosquia", "desc": "Colete 8 lãs", "stats": ["product_la"], "target": 8, "reward": 120},
	{"id": "trufa", "name": "Faro de porco", "desc": "Colete 3 trufas", "stats": ["product_trufa"], "target": 3, "reveals": "pure_trufado"},
	{"id": "limao", "name": "Azedinho", "desc": "Colha 15 limões", "stats": ["fruit_limao"], "target": 15, "reveals": "limonada"},
	{"id": "laranja", "name": "Suco natural", "desc": "Colha 15 laranjas", "stats": ["fruit_laranja"], "target": 15, "reveals": "suco_laranja"},
	{"id": "goiaba", "name": "Goiabal", "desc": "Colha 12 goiabas", "stats": ["fruit_goiaba"], "target": 12, "reveals": "goiabada"},
	{"id": "maca", "name": "Maçã do amor", "desc": "Colha 12 maçãs", "stats": ["fruit_maca"], "target": 12, "reveals": "maca_caramelada"},
	{"id": "coco", "name": "Coqueiral", "desc": "Colha 6 cocos", "stats": ["fruit_coco"], "target": 6, "reveals": "cocada"},
	{"id": "pomar", "name": "Pomar carregado", "desc": "Colha 30 frutas", "stats": ["fruit_total"], "target": 30, "reveals": "bolo_laranja"},
	{"id": "pomar_cheio", "name": "Sombra e fruta fresca", "desc": "Tenha 4 árvores no pomar", "stats": ["@trees"], "target": 4, "reward": 300},
	{"id": "farinha", "name": "Moleiro", "desc": "Faça 5 farinhas na Oficina", "stats": ["craft_farinha"], "target": 5, "reveals": "bolo_cenoura"},
	{"id": "fuba", "name": "Fubá mimoso", "desc": "Faça 4 fubás na Oficina", "stats": ["craft_fuba"], "target": 4, "reveals": "bolo_fuba"},
	{"id": "queijo", "name": "Queijeiro", "desc": "Faça 5 queijos na Oficina", "stats": ["craft_queijo"], "target": 5, "reveals": "pao_queijo"},
	{"id": "manteiga", "name": "Batedeira", "desc": "Faça 5 manteigas na Oficina", "stats": ["craft_manteiga"], "target": 5, "reveals": "pipoca"},
	{"id": "cozinheiro", "name": "Cozinheiro", "desc": "Cozinhe 15 pratos", "stats": ["cook_total"], "target": 15, "reveals": "torta_abobora"},
	{"id": "doceiro", "name": "Formiguinha", "desc": "Faça 5 doces no tacho", "stats": ["cook_tacho"], "target": 5, "reveals": "geleia_morango"},
	{"id": "padeiro", "name": "Padeiro", "desc": "Asse 5 receitas no forno", "stats": ["cook_forno"], "target": 5, "reveals": "torta_maca"},
	{"id": "gororoba", "name": "Mestre da gororoba", "desc": "Faça 3 gororobas", "stats": ["cook_gororoba"], "target": 3, "reward": 50},
	{"id": "chef", "name": "Chef", "desc": "Descubra 10 receitas", "stats": ["@discovered"], "target": 10, "reward": 300},
	{"id": "mestre_cuca", "name": "Mestre-cuca", "desc": "Descubra todas as receitas", "stats": ["@discovered"], "target": 36, "reward": 2000},
	{"id": "rico", "name": "Pé-de-meia", "desc": "Ganhe 5000 moedas vendendo", "stats": ["earned"], "target": 5000, "reveals": "sanduiche"},
]

## custo para chegar ao nível (índice = nível atual); 0 = já está no máximo
const ROD_COSTS: Array[int] = [0, 40, 120, 300, 700]
const CAN_COSTS: Array[int] = [0, 100, 350]
## redução do tempo restante ao regar, por nível do regador
const CAN_BONUS: Array[float] = [0.3, 0.4, 0.5]
## custo do 4º, 5º e 6º canteiro
const PLOT_COSTS: Array[int] = [30, 80, 200]


static func crop(id: String) -> Dictionary:
	var d: Dictionary = CROPS[id]
	return d


static func fish(id: String) -> Dictionary:
	var d: Dictionary = FISH[id]
	return d


static func animal(id: String) -> Dictionary:
	var d: Dictionary = ANIMALS[id]
	return d


static func tree(id: String) -> Dictionary:
	var d: Dictionary = TREES[id]
	return d


## Melhoria de cozinha que o prato pede ("" = fogão comum).
static func recipe_tool(dish: String) -> String:
	return str(RECIPE_TOOLS.get(dish, ""))


static func recipe(id: String) -> Dictionary:
	var d: Dictionary = RECIPES[id]
	return d


static func kitchen_recipe(id: String) -> Dictionary:
	var d: Dictionary = KITCHEN_RECIPES[id]
	return d


## Segundos no fogão: pratos que valem mais demoram mais (10 s a 1 min).
static func cook_seconds(dish: String) -> int:
	if dish == FAIL_DISH:
		return 8
	return clampi(10 + item_value(dish) / 5, 10, 60)


## Cor da comida no prato (cozinha).
const DISH_COLORS := {
	"omelete": Color("ffd54f"), "salada": Color("7cb342"), "salada_verde": Color("9ccc65"),
	"pure": Color("fff3c4"), "salada_batata": Color("f0e0a0"), "lambari_frito": Color("d4a24c"),
	"peixe_assado": Color("c58b4a"), "moqueca": Color("ff8a3d"), "suco_laranja": Color("ffa726"),
	"limonada": Color("dce775"), "pamonha": Color("e6d36a"), "pipoca": Color("fff8e1"),
	"bolo": Color("ff4f81"), "quiche": Color("f6c453"), "pizza": Color("e53935"),
	"dourado_brasa": Color("ffb300"), "sorvete": Color("ffc1d6"), "pure_trufado": Color("bfa58a"),
	"caldo_pirarucu": Color("c9773d"), "sopa": Color("ff9800"), "sanduiche": Color("d7a35a"),
	"goiabada": Color("c2185b"), "cocada": Color("f5efe0"), "doce_leite": Color("b0743a"),
	"geleia_morango": Color("e91e63"), "maca_caramelada": Color("d32f2f"), "doce_abobora": Color("f57c00"),
	"pao": Color("d39b4a"), "pao_queijo": Color("f2c85b"), "bolo_cenoura": Color("f08a24"),
	"bolo_fuba": Color("f2d06b"), "bolo_laranja": Color("ffb74d"), "torta_maca": Color("c98b45"),
	"torta_limao": Color("e6ee9c"), "torta_abobora": Color("e88a2a"), "pudim": Color("f0c060"),
	"gororoba": Color("6b7a3a"),
}

## Formato do prato desenhado: bolo (fatia em camadas), torta, pote (doces), copo, pão.
const DISH_SHAPES := {
	"bolo": "cake", "bolo_cenoura": "cake", "bolo_fuba": "cake", "bolo_laranja": "cake",
	"torta_maca": "pie", "torta_limao": "pie", "torta_abobora": "pie", "quiche": "pie", "pizza": "pie",
	"pudim": "pudding",
	"goiabada": "jar", "doce_leite": "jar", "geleia_morango": "jar", "doce_abobora": "jar",
	"cocada": "squares", "maca_caramelada": "apple",
	"suco_laranja": "glass", "limonada": "glass",
	"pao": "bread", "pao_queijo": "balls", "pipoca": "popcorn", "pamonha": "pamonha",
	"sanduiche": "sandwich",
}


static func ingredient_count(r: Dictionary) -> int:
	var n := 0
	for k: String in r:
		n += int(r[k])
	return n


static func _info(id: String) -> Dictionary:
	for table: Dictionary in [CROPS, FRUITS, FISH, GOODS]:
		if table.has(id):
			var d: Dictionary = table[id]
			return d
	return {}


## Nome no idioma atual (o português das tabelas é a chave da tradução).
static func item_name(id: String) -> String:
	return TranslationServer.translate(str(_info(id).get("name", id)))


static func item_value(id: String) -> int:
	return int(_info(id).get("sell", 0))


static func all_items() -> Array[String]:
	var out: Array[String] = []
	out.append_array(CROP_ORDER)
	out.append_array(FRUIT_ORDER)
	out.append_array(FISH_ORDER)
	out.append_array(GOODS_ORDER)
	return out


static func format_time(seconds: float) -> String:
	var s: int = int(ceilf(seconds))
	if s < 60:
		return "%ds" % s
	if s < 3600:
		return "%dm%02ds" % [s / 60, s % 60]
	return "%dh%02dm" % [s / 3600, (s % 3600) / 60]
