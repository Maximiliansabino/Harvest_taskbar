class_name I18n
extends RefCounted
## Idiomas do jogo. O texto-fonte é o português (usado como chave em tr()); o inglês vem
## do dicionário EN abaixo, registrado no TranslationServer. A escolha fica em
## user://options.cfg; sem escolha salva, segue o idioma do sistema.
##
## Para traduzir um texto novo: escreva em português no código com tr("...") e acrescente
## a linha "português": "english" em EN. Textos sem tradução aparecem em português.

const OPTIONS_PATH := "user://options.cfg"
const LANGUAGES := ["pt", "en"]
const LANGUAGE_NAMES := {"pt": "Português", "en": "English"}

static var _installed := false


## Registra o inglês e aplica o idioma salvo (ou o do sistema).
static func setup() -> void:
	if not _installed:
		var t := Translation.new()
		t.locale = "en"
		for k: String in EN:
			t.add_message(k, str(EN[k]))
		TranslationServer.add_translation(t)
		_installed = true
	TranslationServer.set_locale(saved_language())


static func saved_language() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(OPTIONS_PATH) == OK:
		var lang := str(cfg.get_value("options", "language", ""))
		if lang in LANGUAGES:
			return lang
	return "pt" if OS.get_locale_language() == "pt" else "en"


static func current() -> String:
	return "en" if TranslationServer.get_locale().begins_with("en") else "pt"


static func set_language(lang: String) -> void:
	if lang not in LANGUAGES:
		return
	TranslationServer.set_locale(lang)
	var cfg := ConfigFile.new()
	cfg.load(OPTIONS_PATH)
	cfg.set_value("options", "language", lang)
	cfg.save(OPTIONS_PATH)


static func t(text: String) -> String:
	return TranslationServer.translate(text)


const EN := {
	# ------------------------------------------------ culturas, frutas, peixes, animais, árvores
	"Cenoura": "Carrot", "Alface": "Lettuce", "Batata": "Potato", "Trigo": "Wheat", "Milho": "Corn",
	"Tomate": "Tomato", "Cana": "Sugarcane", "Morango": "Strawberry", "Abóbora": "Pumpkin",
	"Bota velha": "Old boot", "Lambari": "Lambari", "Tilápia": "Tilapia", "Tucunaré": "Peacock bass",
	"Dourado": "Dorado", "Pirarucu": "Arapaima",
	"Galinha": "Chicken", "Ovelha": "Sheep", "Vaca": "Cow", "Porco": "Pig",
	"Limoeiro": "Lemon tree", "Laranjeira": "Orange tree", "Goiabeira": "Guava tree",
	"Macieira": "Apple tree", "Coqueiro": "Coconut palm",
	"Limão": "Lemon", "Laranja": "Orange", "Goiaba": "Guava", "Maçã": "Apple", "Coco": "Coconut",
	# ------------------------------------------------ produtos, oficina, pratos
	"Ovo": "Egg", "Lã": "Wool", "Leite": "Milk", "Trufa": "Truffle", "Maionese": "Mayonnaise",
	"Queijo": "Cheese", "Manteiga": "Butter", "Farinha": "Flour", "Fubá": "Cornmeal", "Açúcar": "Sugar",
	"Novelo de lã": "Ball of yarn", "Suéter": "Sweater", "Azeite de trufa": "Truffle oil",
	"Omelete": "Omelette", "Salada da horta": "Garden salad", "Salada verde": "Green salad",
	"Purê de batata": "Mashed potatoes", "Salada de batata": "Potato salad",
	"Lambari frito": "Fried lambari", "Peixe assado": "Roast fish", "Moqueca de tilápia": "Tilapia moqueca",
	"Suco de laranja": "Orange juice", "Limonada": "Lemonade", "Pamonha": "Pamonha (corn cake)",
	"Pipoca": "Popcorn", "Bolo de morango": "Strawberry cake", "Quiche de queijo": "Cheese quiche",
	"Pizza caipira": "Country pizza", "Dourado na brasa": "Grilled dorado",
	"Sorvete de morango": "Strawberry ice cream", "Purê trufado": "Truffle mash",
	"Caldo de pirarucu": "Arapaima broth", "Sopa de abóbora": "Pumpkin soup",
	"Sanduíche caipira": "Country sandwich", "Goiabada": "Guava paste", "Cocada": "Coconut candy",
	"Doce de leite": "Dulce de leche", "Geleia de morango": "Strawberry jam",
	"Maçã do amor": "Candy apple", "Doce de abóbora": "Pumpkin preserve", "Pão caseiro": "Homemade bread",
	"Pão de queijo": "Cheese bread", "Bolo de cenoura": "Carrot cake", "Bolo de fubá": "Cornmeal cake",
	"Bolo de laranja": "Orange cake", "Torta de maçã": "Apple pie", "Torta de limão": "Lemon pie",
	"Torta de abóbora": "Pumpkin pie", "Pudim": "Flan", "Gororoba": "Slop",
	"Tacho de cobre": "Copper pan", "doces de panela: goiabada, cocada, doce de leite...": "stovetop sweets: guava paste, coconut candy, dulce de leche...",
	"Forno a lenha": "Wood oven", "pães, bolos, tortas e pudim": "breads, cakes, pies and flan",
	# ------------------------------------------------ conquistas
	"Cardume": "School of fish", "Pesque 15 lambaris": "Catch 15 lambaris",
	"Tilápia de domingo": "Sunday tilapia", "Pesque 8 tilápias": "Catch 8 tilapias",
	"Briga boa": "Good fight", "Pesque 3 tucunarés": "Catch 3 peacock bass",
	"Ouro no anzol": "Gold on the hook", "Pesque 5 dourados": "Catch 5 dorados",
	"Lenda do lago": "Legend of the lake", "Pesque um pirarucu": "Catch an arapaima",
	"Pescador de verdade": "Real angler", "Pesque 40 peixes": "Catch 40 fish",
	"Sapateiro do lago": "Lake cobbler", "Pesque 10 botas velhas": "Fish up 10 old boots",
	"Folha verde": "Green leaf", "Colha 15 alfaces": "Harvest 15 lettuces",
	"Batateiro": "Potato grower", "Colha 20 batatas": "Harvest 20 potatoes",
	"Mar de trigo": "Sea of wheat", "Colha 20 trigos": "Harvest 20 wheat",
	"Espiga dourada": "Golden ear", "Colha 20 milhos": "Harvest 20 corn",
	"Mão vermelha": "Red hands", "Colha 15 tomates": "Harvest 15 tomatoes",
	"Canavial": "Cane field", "Colha 10 canas": "Harvest 10 sugarcane",
	"Doce colheita": "Sweet harvest", "Colha 10 morangos": "Harvest 10 strawberries",
	"Abóbora gigante": "Giant pumpkin", "Colha 5 abóboras": "Harvest 5 pumpkins",
	"Fazendeiro de mão cheia": "Green thumb", "Colha 100 plantas": "Harvest 100 crops",
	"Granja feliz": "Happy coop", "Colete 15 ovos": "Collect 15 eggs",
	"Leiteria": "Dairy", "Colete 12 leites": "Collect 12 milk",
	"Tosquia": "Shearing", "Colete 8 lãs": "Collect 8 wool",
	"Faro de porco": "Pig's nose", "Colete 3 trufas": "Collect 3 truffles",
	"Azedinho": "Sour", "Colha 15 limões": "Pick 15 lemons",
	"Suco natural": "Fresh juice", "Colha 15 laranjas": "Pick 15 oranges",
	"Goiabal": "Guava grove", "Colha 12 goiabas": "Pick 12 guavas",
	"Colha 12 maçãs": "Pick 12 apples",
	"Coqueiral": "Coconut grove", "Colha 6 cocos": "Pick 6 coconuts",
	"Pomar carregado": "Loaded orchard", "Colha 30 frutas": "Pick 30 fruits",
	"Sombra e fruta fresca": "Shade and fresh fruit", "Tenha 4 árvores no pomar": "Have 4 trees in the orchard",
	"Moleiro": "Miller", "Faça 5 farinhas na Oficina": "Make 5 flour in the Workshop",
	"Fubá mimoso": "Fine cornmeal", "Faça 4 fubás na Oficina": "Make 4 cornmeal in the Workshop",
	"Queijeiro": "Cheesemaker", "Faça 5 queijos na Oficina": "Make 5 cheeses in the Workshop",
	"Batedeira": "Butter churn", "Faça 5 manteigas na Oficina": "Make 5 butter in the Workshop",
	"Cozinheiro": "Cook", "Cozinhe 15 pratos": "Cook 15 dishes",
	"Formiguinha": "Sweet tooth", "Faça 5 doces no tacho": "Make 5 sweets in the copper pan",
	"Padeiro": "Baker", "Asse 5 receitas no forno": "Bake 5 recipes in the oven",
	"Mestre da gororoba": "Slop master", "Faça 3 gororobas": "Make 3 slops",
	"Chef": "Chef", "Descubra 10 receitas": "Discover 10 recipes",
	"Mestre-cuca": "Master chef", "Descubra todas as receitas": "Discover every recipe",
	"Pé-de-meia": "Nest egg", "Ganhe 5000 moedas vendendo": "Earn 5000 coins selling",
	# ------------------------------------------------ avisos do jogo
	"Sem sementes de %s. Compre na Loja!": "No %s seeds. Buy some in the Shop!",
	"Plantou %s": "Planted %s",
	"Já foi regado. Falta %s": "Already watered. %s left",
	"Regou! Falta %s": "Watered! %s left",
	"+1 %s": "+1 %s",
	"Pescou: %s!": "Caught: %s!",
	"Cercado liberado! Entre pela porteira": "Pen unlocked! Go in through the gate",
	"Compre o cercado primeiro": "Buy the pen first",
	"O cercado está cheio": "The pen is full",
	"Chegou: %s (filhote)": "Arrived: %s (baby)",
	"Vendeu %s por %d": "Sold %s for %d",
	"%s filhote: adulto em %s": "%s baby: grown in %s",
	"%s: %d %s pronto!": "%s: %d %s ready!",
	"%s: próximo %s em %s": "%s: next %s in %s",
	"+%d %s": "+%d %s",
	"O pomar fica depois do cercado: compre o cercado primeiro": "The orchard is past the pen: buy the pen first",
	"Pomar liberado! Passe pelo cercado e saia pela porteira da esquerda": "Orchard unlocked! Walk through the pen and out the left gate",
	"Compre o pomar primeiro": "Buy the orchard first",
	"O pomar está cheio": "The orchard is full",
	"Plantou uma muda de %s": "Planted a %s sapling",
	"Vendeu o %s por %d": "Sold the %s for %d",
	"%s: dá frutos em %s": "%s: bears fruit in %s",
	"%s: %d %s para colher!": "%s: %d %s to pick!",
	"%s: próxima colheita em %s": "%s: next harvest in %s",
	"Faltam ingredientes": "Missing ingredients",
	"Fez: %s": "Made: %s",
	"Cozinha liberada! Entre pela casinha": "Kitchen unlocked! Go in through the little house",
	"Compre a cozinha primeiro": "Buy the kitchen first",
	"%s na cozinha! Novas receitas para descobrir": "%s in the kitchen! New recipes to discover",
	"O fogão está ocupado": "The stove is busy",
	"A panela está cheia (%d itens)": "The pot is full (%d items)",
	"Essa combinação pede %s (Loja)": "This combination needs the %s (Shop)",
	"Cozinhando... pronto em %s": "Cooking... ready in %s",
	"Não deu certo... saiu uma Gororoba": "That didn't work... you made Slop",
	"Receita descoberta: %s!": "Recipe discovered: %s!",
	"Pronto: %s": "Ready: %s",
	"Conquista: %s! Nova receita no livro": "Achievement: %s! New recipe in the book",
	"Conquista: %s! +%d moedas": "Achievement: %s! +%d coins",
	"Faltam %d moedas": "%d coins short",
	"+%d moedas (truque de teste)": "+%d coins (test cheat)",
	"Nada para vender": "Nothing to sell",
	"Vendeu tudo por %d moedas": "Sold everything for %d coins",
	"Vara nível %d!": "Rod level %d!",
	"Regador nível %d!": "Watering can level %d!",
	"Novo canteiro!": "New garden bed!",
	"Escapou... clique quando aparecer o !": "It got away... click when the ! shows up",
	"A linha afrouxou e o peixe fugiu": "The line went slack and the fish escaped",
	"Puxou cedo demais!": "Pulled too early!",
	"Cercado fechado: compre na Loja (%d)": "Pen closed: buy it in the Shop (%d)",
	"Cozinha fechada: compre na Loja (%d)": "Kitchen closed: buy it in the Shop (%d)",
	"Canteiro bloqueado: compre na Loja (%d)": "Garden bed locked: buy it in the Shop (%d)",
	"Errou o tempo, o peixe fugiu": "Bad timing, the fish escaped",
	"Lugar livre: compre mudas na Loja": "Empty spot: buy saplings in the Shop",
	"Baia vazia: compre animais na Loja": "Empty stall: buy animals in the Shop",
	"Clique nos canteiros ou no lago": "Click the garden beds or the pond",
	"Save de uma versão mais nova: nada será salvo. Abra a versão nova do jogo": "Save from a newer version: nothing will be saved. Open the newer game",
	"Janelas de volta ao canto": "Windows back in the corner",
	"Cozinha fixada na tela": "Kitchen pinned to the screen",
	"Cozinha fecha quando o fazendeiro sair": "Kitchen closes when the farmer leaves",
	"Cercado fixado na tela": "Pen pinned to the screen",
	"Cercado fecha quando o fazendeiro sair": "Pen closes when the farmer leaves",
	"Pomar fixado na tela": "Orchard pinned to the screen",
	"Pomar fecha quando o fazendeiro sair": "Orchard closes when the farmer leaves",
	# ------------------------------------------------ cozinha
	"Mais ingredientes (página %d de %d)": "More ingredients (page %d of %d)",
	"%s (%d): pôr na panela": "%s (%d): put in the pot",
	"Tirar %s da panela": "Take %s out of the pot",
	"Cozinhar (%d de %d na panela)": "Cook (%d of %d in the pot)",
	"Panela vazia: pegue da prateleira": "Empty pot: take from the shelf",
	"Livro de receitas": "Recipe book",
	"Pegar o prato": "Take the dish",
	"Arraste para mover": "Drag to move",
	"Fixada: fica aberta": "Pinned: stays open",
	"Fixar a cozinha na tela": "Pin the kitchen to the screen",
	"Sair da cozinha": "Leave the kitchen",
	"Cozinhando %s: %s": "Cooking %s: %s",
	"Prato pronto no balcão!": "Dish ready on the counter!",
	"Clique nos ingredientes da prateleira": "Click the ingredients on the shelf",
	"Panela: %d de %d. Clique no fogão": "Pot: %d of %d. Click the stove",
	"Panela vazia: clique nos ingredientes da prateleira": "Empty pot: click the ingredients on the shelf",
	"Ainda cozinhando: falta %s": "Still cooking: %s left",
	"O prato aparece aqui quando fica pronto": "The dish shows up here when it's ready",
	"Livro de receitas (%d de %d)": "Recipe book (%d of %d)",
	"Tem prato pronto no balcão: pegue antes de cozinhar outro.": "A dish is waiting on the counter: take it before cooking another.",
	"O fogão está ocupado: espere o prato ficar pronto.": "The stove is busy: wait for the dish to finish.",
	"Descubra receitas testando combinações na panela, ou por conquistas (Diário).": "Discover recipes by trying combinations in the pot, or through achievements (Journal).",
	"%d ingredientes": "%d ingredients",
	"Falta ingrediente na mochila": "Missing an ingredient in the bag",
	"Cozinhar": "Cook",
	"Precisa de %s (Loja)": "Needs the %s (Shop)",
	"tacho": "copper pan", "forno": "oven",
	# ------------------------------------------------ janelas e painel
	"Cercado": "Pen", "Pomar": "Orchard", "Cozinha": "Kitchen", "Tutorial": "Tutorial", "Ajuda": "Help",
	"Fechar  x": "Close  x", "Recolher o painel (Esc)": "Collapse the panel (Esc)",
	"Mochila": "Bag", "Loja": "Shop", "Oficina": "Workshop", "Diário": "Journal", "Opções": "Options",
	"Moedas: %d": "Coins: %d",
	"Semente para plantar (clique no canteiro vazio):": "Seed to plant (click an empty garden bed):",
	"Itens:": "Items:", "%d moedas": "%d coins", "Vender": "Sell",
	"Vazia. Colha plantas ou pesque no lago!": "Empty. Harvest crops or fish in the pond!",
	"Vender tudo (+%d)": "Sell all (+%d)",
	"Guarda ovo, leite, lã, trufa e os itens da Oficina, que servem de ingrediente": "Keeps eggs, milk, wool, truffles and Workshop items, which are ingredients",
	"Vender tudo guarda ovos, leite, lã, trufa e itens da Oficina (venda um a um).": "Sell all keeps eggs, milk, wool, truffles and Workshop items (sell them one by one).",
	"Semente": "Seed", "Preço": "Price", "Cresce": "Grows", "Vende": "Sells for",
	"Melhorias": "Upgrades",
	"Vara de pesca nv %d (zona maior, peixes raros)": "Fishing rod lv %d (bigger zone, rare fish)",
	"Regador nv %d (regar corta %d%% do tempo)": "Watering can lv %d (watering cuts %d%% of the time)",
	"Canteiros: %d de %d": "Garden beds: %d of %d",
	"Cozinha: liberada (entre pela casinha)": "Kitchen: unlocked (go in through the little house)",
	" (comprado)": " (bought)",
	"Cozinha (descubra receitas; entrada pela casinha)": "Kitchen (discover recipes; enter through the little house)",
	"Animais": "Animals",
	"Cercado de animais (entrada pela porteira à esquerda)": "Animal pen (enter through the gate on the left)",
	"Animais: %d de %d no cercado": "Animals: %d of %d in the pen",
	"Filhote": "Baby", "Adulto em": "Grown in", "Produz": "Produces", "a cada %s": "every %s",
	"Comprar": "Buy",
	"Os produtos acumulam até %d por animal enquanto você está fora.": "Products pile up to %d per animal while you're away.",
	"No cercado (vender devolve metade do preço e libera a baia):": "In the pen (selling refunds half the price and frees the stall):",
	" (filhote)": " (baby)", "Vender (+%d)": "Sell (+%d)",
	"Pomar: fica depois do cercado (compre o cercado primeiro)": "Orchard: past the pen (buy the pen first)",
	"Pomar com árvores frutíferas (saída à esquerda do cercado)": "Orchard with fruit trees (exit on the left of the pen)",
	"Pomar: %d de %d árvores": "Orchard: %d of %d trees",
	"Muda": "Sapling", "Dá frutos em": "Fruits in", "Colheita": "Harvest", "%d a cada %s": "%d every %s",
	"Plantar": "Plant",
	"No pomar (cortar devolve metade do preço e libera o lugar):": "In the orchard (cutting refunds half the price and frees the spot):",
	" (muda)": " (sapling)", "Cortar (+%d)": "Cut (+%d)", "máximo": "max", "Comprar (%d)": "Buy (%d)",
	"Processe colheitas e produtos dos animais. Pratos são feitos na Cozinha.": "Process crops and animal products. Dishes are made in the Kitchen.",
	"Receita": "Recipe", "Ingredientes (tem/precisa)": "Ingredients (have/need)", "Fazer": "Make",
	"Peixes pescados": "Fish caught", "???  (vara nv %d)": "???  (rod lv %d)",
	"Colheitas": "Harvests", "Frutas": "Fruits", "Conquistas (%d de %d)": "Achievements (%d of %d)",
	"+%d moedas": "+%d coins", "receita": "recipe", "(feito)": "(done)",
	"Cercado, oficina e cozinha": "Pen, workshop and kitchen",
	"Som": "Sound", "Música": "Music", "Efeitos sonoros": "Sound effects",
	"Idioma": "Language",
	"Dica: plantas, animais e árvores crescem mesmo com o jogo fechado.": "Tip: crops, animals and trees keep growing even with the game closed.",
	"Rever tutorial": "Replay tutorial",
	"Tem certeza? Clique de novo": "Are you sure? Click again", "Apagar progresso": "Erase progress",
	"Janela": "Windows", "Progresso": "Progress",
	"Apaga moedas, plantas, animais, árvores e receitas. Não dá para desfazer.": "Erases coins, crops, animals, trees and recipes. This can't be undone.",
	# ------------------------------------------------ tutorial
	"Bem-vindo ao Harvest Taskbar! Sua fazendinha fica aqui embaixo. Deixe a aba aberta ou volte quando quiser: as plantas crescem mesmo com ela fechada.": "Welcome to Harvest Taskbar! Your little farm lives down here. Keep the tab open or come back whenever you like: crops keep growing even while it is closed.",
	"Bem-vindo ao Harvest Taskbar! Sua fazendinha mora aqui no canto da tela, sempre por cima das outras janelas.": "Welcome to Harvest Taskbar! Your little farm lives here in the corner of the screen, always on top of other windows.",
	"Clique num canteiro vazio (piscando) para plantar. O fazendeiro vai até lá.": "Click an empty (blinking) garden bed to plant. The farmer walks over.",
	"Clique de novo no canteiro com a muda para regar. Regar corta parte do tempo que falta.": "Click the bed with the sprout again to water it. Watering cuts part of the remaining time.",
	"As plantas crescem pelo relógio, até com o jogo fechado. Quando o fruto aparecer e brilhar, clique para colher.": "Crops grow by the clock, even with the game closed. When the crop shows up and sparkles, click to harvest.",
	"Clique no lago para pescar. Quando surgir o ! clique, e depois clique de novo com o marcador no verde.": "Click the pond to fish. When the ! shows up, click, then click again with the marker in the green.",
	"A seta abre o painel: venda na Mochila, compre sementes e melhorias na Loja. Abra agora.": "The arrow opens the panel: sell in the Bag, buy seeds and upgrades in the Shop. Open it now.",
	"Segure e arraste os pontinhos para levar o jogo para onde quiser. Cercado e cozinha também têm pontinhos.": "Hold and drag the dots to move the game anywhere. The pen and the kitchen have dots too.",
	"O botão _ recolhe tudo num solzinho, e o jogo continua rodando. Teste agora e clique no sol para voltar.": "The _ button shrinks everything into a little sun, and the game keeps running. Try it now and click the sun to come back.",
	"Mais tarde compre o cercado e a cozinha na Loja. A porteira leva aos animais e a casinha, à cozinha.": "Later, buy the pen and the kitchen in the Shop. The gate leads to the animals and the little house to the kitchen.",
	"Pronto! Dá para rever este tutorial nas Opções. Boa colheita!": "All set! You can replay this tutorial in Options. Happy harvesting!",
	"Pular tutorial": "Skip tutorial", "Tutorial %d de %d": "Tutorial %d of %d",
	"Concluir": "Finish", "Próximo": "Next", "Pular passo": "Skip step",
}
