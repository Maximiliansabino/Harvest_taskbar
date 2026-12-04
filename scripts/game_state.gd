extends Node
## Autoload "Game": moedas, inventário, canteiros e upgrades.
## As plantas crescem em tempo real (relógio do sistema), inclusive com o jogo fechado.

signal changed
signal toast(text: String)
## ação do jogador ("plant", "water", "harvest", "fish", "collect", "cook", "pick", "sell",
## "buy", "craft", "cook_start", "achievement"), usada pelo tutorial e pelos sons
signal acted(kind: String)

const SAVE_VERSION := 5
const SAVE_PATH := "user://save.json"
const AUTOSAVE_SECONDS := 30.0
const MAX_PLOTS := 6
const START_PLOTS := 3

var coins: int = 10
var seeds: Dictionary[String, int] = {}
var items: Dictionary[String, int] = {}
## cada canteiro: {"crop": String, "ends_at": float, "duration": float, "watered": bool}
var plots: Array[Dictionary] = []
var plots_unlocked: int = START_PLOTS
var rod_level: int = 1
var can_level: int = 1
var selected_seed: String = "cenoura"
var stats: Dictionary[String, int] = {}
var pet_area_unlocked := false
## janela do cercado fica aberta mesmo sem o fazendeiro lá
var pets_pinned := false
## cada animal: {"kind": String, "adult_at": float, "next_at": float}
var animals: Array[Dictionary] = []
var kitchen_unlocked := false
var kitchen_pinned := false
## pratos já feitos pelo menos uma vez
var recipes_discovered: Array[String] = []
## pratos revelados por conquista (ingredientes visíveis no livro)
var recipes_revealed: Array[String] = []
var achievements_done: Array[String] = []
## fogão da cozinha: ingredientes na panela (já tirados da mochila; voltam se tirar da panela)
var pot: Array[String] = []
## prato cozinhando ("" = fogão livre); fica pronto em cook_ends_at e espera no balcão
var cooking: String = ""
var cook_ends_at: float = 0.0
var cook_duration: float = 0.0
## melhorias compradas da cozinha ("tacho", "forno")
var kitchen_tools: Array[String] = []
var orchard_unlocked := false
var orchard_pinned := false
## cada árvore: {"kind": String, "adult_at": float, "next_at": float}
var trees: Array[Dictionary] = []

var save_path: String = SAVE_PATH
var autosave_enabled := true
## true quando o save no disco é de uma versão mais nova do jogo: nada é gravado,
## para não apagar o progresso feito na versão nova
var save_blocked := false
## deslocamento de tempo usado pelos testes
var time_offset: float = 0.0
var _autosave_left: float = AUTOSAVE_SECONDS


func _ready() -> void:
	I18n.setup()
	new_game()
	if autosave_enabled:
		load_game()


func _process(delta: float) -> void:
	if not autosave_enabled:
		return
	_autosave_left -= delta
	if _autosave_left <= 0.0:
		_autosave_left = AUTOSAVE_SECONDS
		save_game()


func now() -> float:
	return Time.get_unix_time_from_system() + time_offset


func new_game() -> void:
	coins = 10
	seeds = {"cenoura": 3}
	items = {}
	plots = []
	for i in MAX_PLOTS:
		plots.append(_empty_plot())
	plots_unlocked = START_PLOTS
	rod_level = 1
	can_level = 1
	selected_seed = "cenoura"
	stats = {}
	pet_area_unlocked = false
	pets_pinned = false
	animals = []
	kitchen_unlocked = false
	kitchen_pinned = false
	recipes_discovered = []
	recipes_revealed = []
	achievements_done = []
	pot = []
	cooking = ""
	cook_ends_at = 0.0
	cook_duration = 0.0
	kitchen_tools = []
	orchard_unlocked = false
	orchard_pinned = false
	trees = []
	changed.emit()


func _empty_plot() -> Dictionary:
	return {"crop": "", "ends_at": 0.0, "duration": 0.0, "watered": false}


# ---------------------------------------------------------------- fazenda

func plot_state(i: int) -> String:
	if i >= plots_unlocked:
		return "locked"
	var p: Dictionary = plots[i]
	if str(p["crop"]) == "":
		return "empty"
	if now() >= float(p["ends_at"]):
		return "ready"
	return "growing"


## Algo esperando o jogador: planta pronta ou produto de animal pronto.
func anything_ready() -> bool:
	for i in plots_unlocked:
		if plot_state(i) == "ready":
			return true
	for i in animals.size():
		if animal_ready(i):
			return true
	for i in trees.size():
		if tree_ready(i):
			return true
	return stove_state() == "done"


func plot_progress(i: int) -> float:
	var p: Dictionary = plots[i]
	if str(p["crop"]) == "":
		return 0.0
	var dur: float = maxf(float(p["duration"]), 0.001)
	var left: float = float(p["ends_at"]) - now()
	return clampf(1.0 - left / dur, 0.0, 1.0)


func plot_time_left(i: int) -> float:
	var p: Dictionary = plots[i]
	return maxf(float(p["ends_at"]) - now(), 0.0)


func plant(i: int) -> bool:
	if plot_state(i) != "empty":
		return false
	var id := selected_seed
	if seeds.get(id, 0) <= 0:
		# acabou a escolhida: usa a primeira semente que ainda houver
		var other := ""
		for sid in GameData.CROP_ORDER:
			if seeds.get(sid, 0) > 0:
				other = sid
				break
		if other == "":
			toast.emit(tr("Sem sementes de %s. Compre na Loja!") % GameData.item_name(id))
			return false
		selected_seed = other
		id = other
	seeds[id] = seeds[id] - 1
	var grow: float = float(GameData.crop(id)["grow"])
	plots[i] = {"crop": id, "ends_at": now() + grow, "duration": grow, "watered": false}
	toast.emit(tr("Plantou %s") % GameData.item_name(id))
	changed.emit()
	acted.emit("plant")
	return true


func water(i: int) -> bool:
	if plot_state(i) != "growing":
		return false
	var p: Dictionary = plots[i]
	if bool(p["watered"]):
		toast.emit(tr("Já foi regado. Falta %s") % GameData.format_time(plot_time_left(i)))
		return false
	var left: float = plot_time_left(i)
	var cut: float = left * can_bonus()
	p["ends_at"] = float(p["ends_at"]) - cut
	p["watered"] = true
	toast.emit(tr("Regou! Falta %s") % GameData.format_time(plot_time_left(i)))
	changed.emit()
	acted.emit("water")
	return true


func can_bonus() -> float:
	return GameData.CAN_BONUS[clampi(can_level - 1, 0, GameData.CAN_BONUS.size() - 1)]


func harvest(i: int) -> bool:
	if plot_state(i) != "ready":
		return false
	var id: String = str(plots[i]["crop"])
	_add(items, id, 1)
	_add(stats, "harvest_" + id, 1)
	_add(stats, "harvest_total", 1)
	plots[i] = _empty_plot()
	toast.emit(tr("+1 %s") % GameData.item_name(id))
	check_achievements()
	changed.emit()
	acted.emit("harvest")
	return true


# ---------------------------------------------------------------- pesca

func roll_fish(rng: RandomNumberGenerator) -> String:
	var total := 0
	for id in GameData.FISH_ORDER:
		var f: Dictionary = GameData.fish(id)
		if rod_level >= int(f["min_rod"]):
			total += int(f["weight"])
	var r: int = rng.randi_range(1, total)
	for id in GameData.FISH_ORDER:
		var f: Dictionary = GameData.fish(id)
		if rod_level < int(f["min_rod"]):
			continue
		r -= int(f["weight"])
		if r <= 0:
			return id
	return GameData.FISH_ORDER[0]


func add_fish(id: String) -> void:
	_add(items, id, 1)
	_add(stats, "fish_" + id, 1)
	toast.emit(tr("Pescou: %s!") % GameData.item_name(id))
	check_achievements()
	changed.emit()
	acted.emit("fish")


func reel_zone_width() -> float:
	return 6.0 + 3.0 * rod_level


# ---------------------------------------------------------------- cercado

func buy_pet_area() -> bool:
	if pet_area_unlocked:
		return false
	if not _pay(GameData.PET_AREA_COST):
		return false
	pet_area_unlocked = true
	toast.emit(tr("Cercado liberado! Entre pela porteira"))
	changed.emit()
	acted.emit("buy")
	return true


func buy_animal(kind: String) -> bool:
	if not pet_area_unlocked:
		toast.emit(tr("Compre o cercado primeiro"))
		return false
	if animals.size() >= GameData.PET_SLOTS:
		toast.emit(tr("O cercado está cheio"))
		return false
	var a := GameData.animal(kind)
	if not _pay(int(a["cost"])):
		return false
	var adult_at: float = now() + float(a["grow"])
	animals.append({"kind": kind, "adult_at": adult_at, "next_at": adult_at + float(a["cycle"])})
	toast.emit(tr("Chegou: %s (filhote)") % tr(str(a["name"])))
	changed.emit()
	acted.emit("buy")
	return true


## Metade do preço do filhote volta ao vender (libera a baia para outro animal).
func animal_sell_price(i: int) -> int:
	return int(GameData.animal(str(animals[i]["kind"]))["cost"]) / 2


func sell_animal(i: int) -> int:
	if i < 0 or i >= animals.size():
		return 0
	var price := animal_sell_price(i)
	var aname := tr(str(GameData.animal(str(animals[i]["kind"]))["name"]))
	animals.remove_at(i)
	coins += price
	toast.emit(tr("Vendeu %s por %d") % [aname, price])
	changed.emit()
	return price


func animal_is_adult(i: int) -> bool:
	return now() >= float(animals[i]["adult_at"])


func animal_ready(i: int) -> bool:
	return animal_is_adult(i) and now() >= float(animals[i]["next_at"])


## Quantos produtos estão esperando (acumulam até ANIMAL_STOCK_MAX).
func animal_stock(i: int) -> int:
	if not animal_ready(i):
		return 0
	var cycle: float = float(GameData.animal(str(animals[i]["kind"]))["cycle"])
	var extra := int((now() - float(animals[i]["next_at"])) / cycle)
	return mini(1 + extra, GameData.ANIMAL_STOCK_MAX)


## segundos até virar adulto ou até o próximo produto
func animal_time_left(i: int) -> float:
	var key := "next_at" if animal_is_adult(i) else "adult_at"
	return maxf(float(animals[i][key]) - now(), 0.0)


func animal_status(i: int) -> String:
	var a := GameData.animal(str(animals[i]["kind"]))
	if not animal_is_adult(i):
		return tr("%s filhote: adulto em %s") % [tr(str(a["name"])), GameData.format_time(animal_time_left(i))]
	if animal_ready(i):
		return tr("%s: %d %s pronto!") % [tr(str(a["name"])), animal_stock(i), GameData.item_name(str(a["product"]))]
	return tr("%s: próximo %s em %s") % [tr(str(a["name"])), GameData.item_name(str(a["product"])), GameData.format_time(animal_time_left(i))]


func collect(i: int) -> bool:
	if not animal_ready(i):
		return false
	var a := GameData.animal(str(animals[i]["kind"]))
	var product := str(a["product"])
	var n := animal_stock(i)
	_add(items, product, n)
	_add(stats, "product_" + product, n)
	animals[i]["next_at"] = now() + float(a["cycle"])
	toast.emit(tr("+%d %s") % [n, GameData.item_name(product)])
	check_achievements()
	changed.emit()
	acted.emit("collect")
	return true


func set_pets_pinned(v: bool) -> void:
	pets_pinned = v
	changed.emit()


# ---------------------------------------------------------------- pomar

func buy_orchard() -> bool:
	if orchard_unlocked:
		return false
	if not pet_area_unlocked:
		toast.emit(tr("O pomar fica depois do cercado: compre o cercado primeiro"))
		return false
	if not _pay(GameData.ORCHARD_COST):
		return false
	orchard_unlocked = true
	toast.emit(tr("Pomar liberado! Passe pelo cercado e saia pela porteira da esquerda"))
	changed.emit()
	acted.emit("buy")
	return true


func buy_tree(kind: String) -> bool:
	if not orchard_unlocked:
		toast.emit(tr("Compre o pomar primeiro"))
		return false
	if trees.size() >= GameData.ORCHARD_SLOTS:
		toast.emit(tr("O pomar está cheio"))
		return false
	var t := GameData.tree(kind)
	if not _pay(int(t["cost"])):
		return false
	var adult_at: float = now() + float(t["grow"])
	trees.append({"kind": kind, "adult_at": adult_at, "next_at": adult_at + float(t["cycle"])})
	toast.emit(tr("Plantou uma muda de %s") % tr(str(t["name"])).to_lower())
	check_achievements()
	changed.emit()
	acted.emit("buy")
	return true


## Metade do preço da muda volta ao cortar a árvore (libera o lugar).
func tree_sell_price(i: int) -> int:
	return int(GameData.tree(str(trees[i]["kind"]))["cost"]) / 2


func sell_tree(i: int) -> int:
	if i < 0 or i >= trees.size():
		return 0
	var price := tree_sell_price(i)
	var tname := tr(str(GameData.tree(str(trees[i]["kind"]))["name"]))
	trees.remove_at(i)
	coins += price
	toast.emit(tr("Vendeu o %s por %d") % [tname.to_lower(), price])
	changed.emit()
	return price


func tree_is_adult(i: int) -> bool:
	return now() >= float(trees[i]["adult_at"])


func tree_ready(i: int) -> bool:
	return tree_is_adult(i) and now() >= float(trees[i]["next_at"])


## 0..1 até a árvore ficar adulta (desenho da muda crescendo).
func tree_growth(i: int) -> float:
	var t := GameData.tree(str(trees[i]["kind"]))
	var grow: float = maxf(float(t["grow"]), 0.001)
	return clampf(1.0 - (float(trees[i]["adult_at"]) - now()) / grow, 0.0, 1.0)


## Frutas no pé: cada ciclo completo soma "yield", até TREE_STOCK_CYCLES ciclos.
func tree_stock(i: int) -> int:
	if not tree_ready(i):
		return 0
	var t := GameData.tree(str(trees[i]["kind"]))
	var cycles := 1 + int((now() - float(trees[i]["next_at"])) / float(t["cycle"]))
	return mini(cycles, GameData.TREE_STOCK_CYCLES) * int(t["yield"])


func tree_time_left(i: int) -> float:
	var key := "next_at" if tree_is_adult(i) else "adult_at"
	return maxf(float(trees[i][key]) - now(), 0.0)


func tree_status(i: int) -> String:
	var t := GameData.tree(str(trees[i]["kind"]))
	var fruit := GameData.item_name(str(t["fruit"]))
	if not tree_is_adult(i):
		return tr("%s: dá frutos em %s") % [tr(str(t["name"])), GameData.format_time(tree_time_left(i))]
	if tree_ready(i):
		return tr("%s: %d %s para colher!") % [tr(str(t["name"])), tree_stock(i), fruit]
	return tr("%s: próxima colheita em %s") % [tr(str(t["name"])), GameData.format_time(tree_time_left(i))]


func pick_tree(i: int) -> bool:
	if i < 0 or i >= trees.size() or not tree_ready(i):
		return false
	var t := GameData.tree(str(trees[i]["kind"]))
	var fruit := str(t["fruit"])
	var n := tree_stock(i)
	_add(items, fruit, n)
	_add(stats, "fruit_" + fruit, n)
	_add(stats, "fruit_total", n)
	trees[i]["next_at"] = now() + float(t["cycle"])
	toast.emit(tr("+%d %s") % [n, GameData.item_name(fruit)])
	check_achievements()
	changed.emit()
	acted.emit("pick")
	return true


func set_orchard_pinned(v: bool) -> void:
	orchard_pinned = v
	changed.emit()


# ---------------------------------------------------------------- oficina

func can_craft(rid: String) -> bool:
	var r := GameData.recipe(rid)
	for id in r:
		if items.get(id, 0) < int(r[id]):
			return false
	return true


func craft(rid: String) -> bool:
	if not can_craft(rid):
		toast.emit(tr("Faltam ingredientes"))
		return false
	var r := GameData.recipe(rid)
	for id in r:
		items[id] = items[id] - int(r[id])
		if items[id] <= 0:
			items.erase(id)
	_add(items, rid, 1)
	_add(stats, "craft_" + rid, 1)
	toast.emit(tr("Fez: %s") % GameData.item_name(rid))
	check_achievements()
	changed.emit()
	acted.emit("craft")
	return true


# ---------------------------------------------------------------- cozinha

func buy_kitchen() -> bool:
	if kitchen_unlocked:
		return false
	if not _pay(GameData.KITCHEN_COST):
		return false
	kitchen_unlocked = true
	toast.emit(tr("Cozinha liberada! Entre pela casinha"))
	changed.emit()
	acted.emit("buy")
	return true


func has_tool(tool: String) -> bool:
	return tool == "" or tool in kitchen_tools


func buy_kitchen_tool(tool: String) -> bool:
	if not kitchen_unlocked:
		toast.emit(tr("Compre a cozinha primeiro"))
		return false
	if not GameData.KITCHEN_TOOLS.has(tool) or tool in kitchen_tools:
		return false
	var t: Dictionary = GameData.KITCHEN_TOOLS[tool]
	if not _pay(int(t["cost"])):
		return false
	kitchen_tools.append(tool)
	toast.emit(tr("%s na cozinha! Novas receitas para descobrir") % tr(str(t["name"])))
	changed.emit()
	acted.emit("buy")
	return true


## Receita conhecida e com a melhoria necessária.
func can_use_recipe(rid: String) -> bool:
	return has_tool(GameData.recipe_tool(rid))


func set_kitchen_pinned(v: bool) -> void:
	kitchen_pinned = v
	changed.emit()


func recipe_known(rid: String) -> bool:
	return rid in recipes_discovered or rid in recipes_revealed


## Qual prato sai desta combinação (ordem não importa). "" se nenhum.
func match_dish(ingredients: Array[String]) -> String:
	var counts: Dictionary[String, int] = {}
	for id in ingredients:
		_add(counts, id, 1)
	for rid in GameData.KITCHEN_ORDER:
		var r := GameData.kitchen_recipe(rid)
		if r.size() != counts.size():
			continue
		var same := true
		for id: String in r:
			if counts.get(id, 0) != int(r[id]):
				same = false
				break
		if same:
			return rid
	return ""


## Quantos de cada ingrediente a lista pede, checando o que há na mochila.
func has_ingredients(ingredients: Array[String]) -> bool:
	var need: Dictionary[String, int] = {}
	for id in ingredients:
		_add(need, id, 1)
	for id in need:
		if items.get(id, 0) < need[id]:
			return false
	return true


## "idle" (fogão livre), "cooking" ou "done" (prato pronto esperando no balcão).
func stove_state() -> String:
	if cooking == "":
		return "idle"
	return "done" if now() >= cook_ends_at else "cooking"


func cook_progress() -> float:
	if cooking == "":
		return 0.0
	return clampf(1.0 - (cook_ends_at - now()) / maxf(cook_duration, 0.001), 0.0, 1.0)


func cook_time_left() -> float:
	return maxf(cook_ends_at - now(), 0.0)


## Tira um ingrediente da mochila e põe na panela.
func pot_add(id: String) -> bool:
	if not kitchen_unlocked or id not in GameData.KITCHEN_INGREDIENTS:
		return false
	if stove_state() != "idle":
		toast.emit(tr("O fogão está ocupado"))
		return false
	if pot.size() >= GameData.POT_SIZE:
		toast.emit(tr("A panela está cheia (%d itens)") % GameData.POT_SIZE)
		return false
	if items.get(id, 0) <= 0:
		return false
	_take(id, 1)
	pot.append(id)
	changed.emit()
	return true


## Tira da panela e devolve à mochila.
func pot_remove(idx: int) -> bool:
	if idx < 0 or idx >= pot.size():
		return false
	_add(items, pot[idx], 1)
	pot.remove_at(idx)
	changed.emit()
	return true


func pot_clear() -> void:
	for id in pot:
		_add(items, id, 1)
	pot.clear()
	changed.emit()


## Acende o fogão com o que está na panela. Retorna o prato que vai sair ("" se não deu).
## Combinação errada também cozinha: vira Gororoba (só se descobre no fim).
func start_cooking() -> String:
	if not kitchen_unlocked or pot.is_empty() or stove_state() != "idle":
		return ""
	var dish := match_dish(pot)
	if dish == "":
		dish = GameData.FAIL_DISH
	elif not has_tool(GameData.recipe_tool(dish)):
		# combinação certa, mas falta a melhoria: avisa e não gasta nada
		var tool: Dictionary = GameData.KITCHEN_TOOLS[GameData.recipe_tool(dish)]
		toast.emit(tr("Essa combinação pede %s (Loja)") % tr(str(tool["name"])).to_lower())
		return ""
	cooking = dish
	cook_duration = float(GameData.cook_seconds(dish))
	cook_ends_at = now() + cook_duration
	pot.clear()
	toast.emit(tr("Cozinhando... pronto em %s") % GameData.format_time(cook_duration))
	changed.emit()
	acted.emit("cook_start")
	return dish


## Pega o prato pronto no balcão. Retorna o prato ("" se ainda não está pronto).
func collect_dish() -> String:
	if stove_state() != "done":
		return ""
	var dish := cooking
	cooking = ""
	cook_ends_at = 0.0
	cook_duration = 0.0
	if dish == GameData.FAIL_DISH:
		toast.emit(tr("Não deu certo... saiu uma Gororoba"))
	elif dish not in recipes_discovered:
		recipes_discovered.append(dish)
		toast.emit(tr("Receita descoberta: %s!") % GameData.item_name(dish))
	else:
		toast.emit(tr("Pronto: %s") % GameData.item_name(dish))
	_add(items, dish, 1)
	_add(stats, "cook_" + dish, 1)
	if dish != GameData.FAIL_DISH:
		_add(stats, "cook_total", 1)
		var tool := GameData.recipe_tool(dish)
		if tool != "":
			_add(stats, "cook_" + tool, 1)
	check_achievements()
	changed.emit()
	acted.emit("cook")
	return dish


## Põe a lista na panela (devolvendo o que já estava lá) e acende o fogão.
## Retorna o prato que vai sair ("" se faltou ingrediente ou o fogão está ocupado).
func cook(ingredients: Array[String]) -> String:
	if not kitchen_unlocked or ingredients.is_empty():
		return ""
	if stove_state() != "idle":
		toast.emit(tr("O fogão está ocupado"))
		return ""
	var back := pot.duplicate()
	for id in back:
		_add(items, id, 1)
	pot.clear()
	if ingredients.size() > GameData.POT_SIZE or not has_ingredients(ingredients):
		# devolve a panela como estava
		for id in back:
			_take(id, 1)
		pot.assign(back)
		toast.emit(tr("Faltam ingredientes"))
		return ""
	for id in ingredients:
		_take(id, 1)
		pot.append(id)
	var dish := start_cooking()
	if dish == "":
		# não acendeu (falta melhoria): a panela fica como o jogador deixou
		for id in pot:
			_add(items, id, 1)
		pot.clear()
		for id in back:
			_take(id, 1)
		pot.assign(back)
	return dish


## Livro de receitas: cozinha uma receita conhecida.
func cook_recipe(rid: String) -> String:
	var list: Array[String] = []
	var r := GameData.kitchen_recipe(rid)
	for id: String in r:
		for k in int(r[id]):
			list.append(id)
	return cook(list)


func _take(id: String, amount: int) -> void:
	items[id] = items.get(id, 0) - amount
	if items[id] <= 0:
		items.erase(id)


func achievement_progress(a: Dictionary) -> int:
	var total := 0
	for key: Variant in a["stats"]:
		match str(key):
			"@trees":
				total += trees.size()
			"@discovered":
				total += recipes_discovered.size()
			_:
				total += int(stats.get(str(key), 0))
	return total


## Marca conquistas atingidas e revela suas receitas. Retorna quantas foram novas.
func check_achievements(announce: bool = true) -> int:
	var fresh := 0
	for a: Dictionary in GameData.ACHIEVEMENTS:
		var aid := str(a["id"])
		if aid in achievements_done:
			continue
		if achievement_progress(a) >= int(a["target"]):
			achievements_done.append(aid)
			var rid := str(a.get("reveals", ""))
			if rid != "" and rid not in recipes_revealed:
				recipes_revealed.append(rid)
			var reward := int(a.get("reward", 0))
			# também vale para conquistas novas reconhecidas ao carregar um save antigo
			coins += reward
			fresh += 1
			if announce:
				if rid != "":
					toast.emit(tr("Conquista: %s! Nova receita no livro") % tr(str(a["name"])))
				else:
					toast.emit(tr("Conquista: %s! +%d moedas") % [tr(str(a["name"])), reward])
				acted.emit("achievement")
	return fresh


# ---------------------------------------------------------------- loja

func _pay(cost: int) -> bool:
	if coins < cost:
		toast.emit(tr("Faltam %d moedas") % (cost - coins))
		return false
	coins -= cost
	return true


func add_coins(amount: int) -> void:
	coins += amount
	toast.emit(tr("+%d moedas (truque de teste)") % amount)
	changed.emit()


func sell_item(id: String) -> int:
	var n: int = items.get(id, 0)
	if n <= 0:
		return 0
	var total := GameData.item_value(id) * n
	coins += total
	items.erase(id)
	_add(stats, "earned", total)
	toast.emit(tr("Vendeu %s por %d") % [GameData.item_name(id), total])
	check_achievements()
	changed.emit()
	acted.emit("sell")
	return total


func buy_seed(id: String, amount: int) -> bool:
	var cost: int = int(GameData.crop(id)["seed"]) * amount
	if not _pay(cost):
		return false
	_add(seeds, id, amount)
	selected_seed = id
	changed.emit()
	acted.emit("buy")
	return true


func inventory_value() -> int:
	var total := 0
	for id in items:
		total += GameData.item_value(id) * items[id]
	return total


## Valor do que "Vender tudo" vende (guarda os ingredientes de SELL_ALL_KEEPS).
func sell_all_value() -> int:
	var total := 0
	for id in items:
		if id not in GameData.SELL_ALL_KEEPS:
			total += GameData.item_value(id) * items[id]
	return total


func sell_all() -> int:
	var total := sell_all_value()
	if total <= 0:
		toast.emit(tr("Nada para vender"))
		return 0
	coins += total
	for id in items.keys():
		if id not in GameData.SELL_ALL_KEEPS:
			items.erase(id)
	_add(stats, "earned", total)
	toast.emit(tr("Vendeu tudo por %d moedas") % total)
	check_achievements()
	changed.emit()
	acted.emit("sell")
	return total


func next_rod_cost() -> int:
	if rod_level >= GameData.ROD_COSTS.size():
		return 0
	return GameData.ROD_COSTS[rod_level]


func next_can_cost() -> int:
	if can_level >= GameData.CAN_COSTS.size():
		return 0
	return GameData.CAN_COSTS[can_level]


func next_plot_cost() -> int:
	var idx := plots_unlocked - START_PLOTS
	if idx >= GameData.PLOT_COSTS.size():
		return 0
	return GameData.PLOT_COSTS[idx]


func buy_rod() -> bool:
	return _buy_upgrade(next_rod_cost(), "rod")


func buy_can() -> bool:
	return _buy_upgrade(next_can_cost(), "can")


func buy_plot() -> bool:
	return _buy_upgrade(next_plot_cost(), "plot")


func _buy_upgrade(cost: int, kind: String) -> bool:
	if cost <= 0:
		return false
	if not _pay(cost):
		return false
	match kind:
		"rod":
			rod_level += 1
			toast.emit(tr("Vara nível %d!") % rod_level)
		"can":
			can_level += 1
			toast.emit(tr("Regador nível %d!") % can_level)
		"plot":
			plots_unlocked += 1
			toast.emit(tr("Novo canteiro!"))
	changed.emit()
	acted.emit("buy")
	return true


func _add(dict: Dictionary[String, int], id: String, amount: int) -> void:
	dict[id] = dict.get(id, 0) + amount


# ---------------------------------------------------------------- save

func capture_state() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": coins,
		"seeds": seeds,
		"items": items,
		"plots": plots,
		"plots_unlocked": plots_unlocked,
		"rod_level": rod_level,
		"can_level": can_level,
		"selected_seed": selected_seed,
		"stats": stats,
		"pet_area_unlocked": pet_area_unlocked,
		"pets_pinned": pets_pinned,
		"animals": animals,
		"kitchen_unlocked": kitchen_unlocked,
		"kitchen_pinned": kitchen_pinned,
		"recipes_discovered": recipes_discovered,
		"recipes_revealed": recipes_revealed,
		"achievements_done": achievements_done,
		"pot": pot,
		"cooking": cooking,
		"cook_ends_at": cook_ends_at,
		"cook_duration": cook_duration,
		"kitchen_tools": kitchen_tools,
		"orchard_unlocked": orchard_unlocked,
		"orchard_pinned": orchard_pinned,
		"trees": trees,
	}


func apply_state(data: Dictionary) -> void:
	new_game()
	coins = int(data.get("coins", coins))
	seeds = _int_dict(data.get("seeds", {}))
	items = _int_dict(data.get("items", {}))
	stats = _int_dict(data.get("stats", {}))
	plots_unlocked = clampi(int(data.get("plots_unlocked", START_PLOTS)), START_PLOTS, MAX_PLOTS)
	rod_level = clampi(int(data.get("rod_level", 1)), 1, GameData.ROD_COSTS.size())
	can_level = clampi(int(data.get("can_level", 1)), 1, GameData.CAN_COSTS.size())
	var sel := str(data.get("selected_seed", "cenoura"))
	selected_seed = sel if GameData.CROPS.has(sel) else "cenoura"
	var raw_plots: Variant = data.get("plots", [])
	if raw_plots is Array:
		var arr: Array = raw_plots
		for i in mini(arr.size(), MAX_PLOTS):
			var rp: Variant = arr[i]
			if rp is Dictionary:
				var d: Dictionary = rp
				var crop := str(d.get("crop", ""))
				if crop != "" and not GameData.CROPS.has(crop):
					crop = ""
				plots[i] = {
					"crop": crop,
					"ends_at": float(d.get("ends_at", 0.0)),
					"duration": float(d.get("duration", 0.0)),
					"watered": bool(d.get("watered", false)),
				}
	pet_area_unlocked = bool(data.get("pet_area_unlocked", false))
	pets_pinned = bool(data.get("pets_pinned", false))
	var raw_animals: Variant = data.get("animals", [])
	if raw_animals is Array:
		var arr: Array = raw_animals
		for ra: Variant in arr:
			if ra is Dictionary and animals.size() < GameData.PET_SLOTS:
				var d: Dictionary = ra
				var kind := str(d.get("kind", ""))
				if GameData.ANIMALS.has(kind):
					animals.append({
						"kind": kind,
						"adult_at": float(d.get("adult_at", 0.0)),
						"next_at": float(d.get("next_at", 0.0)),
					})
	kitchen_unlocked = bool(data.get("kitchen_unlocked", false))
	kitchen_pinned = bool(data.get("kitchen_pinned", false))
	recipes_discovered = _str_list(data.get("recipes_discovered", []), GameData.KITCHEN_RECIPES)
	recipes_revealed = _str_list(data.get("recipes_revealed", []), GameData.KITCHEN_RECIPES)
	var valid_ach := {}
	for a: Dictionary in GameData.ACHIEVEMENTS:
		valid_ach[str(a["id"])] = true
	achievements_done = _str_list(data.get("achievements_done", []), valid_ach)
	var raw_pot: Variant = data.get("pot", [])
	if raw_pot is Array:
		var arr: Array = raw_pot
		for v: Variant in arr:
			if str(v) in GameData.KITCHEN_INGREDIENTS and pot.size() < GameData.POT_SIZE:
				pot.append(str(v))
	var ck := str(data.get("cooking", ""))
	if GameData.KITCHEN_RECIPES.has(ck) or ck == GameData.FAIL_DISH:
		cooking = ck
		cook_ends_at = float(data.get("cook_ends_at", 0.0))
		cook_duration = float(data.get("cook_duration", 0.0))
	kitchen_tools = _str_list(data.get("kitchen_tools", []), GameData.KITCHEN_TOOLS)
	orchard_unlocked = bool(data.get("orchard_unlocked", false))
	orchard_pinned = bool(data.get("orchard_pinned", false))
	var raw_trees: Variant = data.get("trees", [])
	if raw_trees is Array:
		var arr: Array = raw_trees
		for rt: Variant in arr:
			if rt is Dictionary and trees.size() < GameData.ORCHARD_SLOTS:
				var d: Dictionary = rt
				var kind := str(d.get("kind", ""))
				if GameData.TREES.has(kind):
					trees.append({
						"kind": kind,
						"adult_at": float(d.get("adult_at", 0.0)),
						"next_at": float(d.get("next_at", 0.0)),
					})
	check_achievements(false)
	changed.emit()


func _str_list(raw: Variant, valid: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		var arr: Array = raw
		for v: Variant in arr:
			var k := str(v)
			if valid.has(k) and k not in out:
				out.append(k)
	return out


func _int_dict(raw: Variant) -> Dictionary[String, int]:
	var out: Dictionary[String, int] = {}
	if raw is Dictionary:
		var d: Dictionary = raw
		for k in d:
			out[str(k)] = int(d[k])
	return out


func save_game() -> Error:
	if save_blocked:
		return ERR_LOCKED
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Falha ao salvar: %s" % error_string(FileAccess.get_open_error()))
		return FileAccess.get_open_error()
	if not f.store_string(JSON.stringify(capture_state(), "\t")):
		f.close()
		return ERR_FILE_CANT_WRITE
	f.close()
	if FileAccess.file_exists(save_path):
		if FileAccess.file_exists(save_path + ".bak"):
			DirAccess.remove_absolute(save_path + ".bak")
		DirAccess.rename_absolute(save_path, save_path + ".bak")
	return DirAccess.rename_absolute(tmp, save_path)


func load_game() -> bool:
	for p in [save_path, save_path + ".bak"]:
		var path: String = p
		if not FileAccess.file_exists(path):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			var data: Dictionary = parsed
			if not data.has("version"):
				continue
			var v: int = int(data["version"])
			if v > SAVE_VERSION:
				push_warning("Save de uma versão mais nova (%d); ignorado e protegido." % v)
				save_blocked = true
				return false
			apply_state(_migrate(data, v))
			return true
	return false


## Migrações de save, uma por versão (v -> v+1). Nunca apague as antigas.
func _migrate(data: Dictionary, v: int) -> Dictionary:
	while v < SAVE_VERSION:
		match v:
			1: # v1 -> v2: cercado e animais
				data["pet_area_unlocked"] = false
				data["pets_pinned"] = false
				data["animals"] = []
			2: # v2 -> v3: cozinha, receitas e conquistas
				data["kitchen_unlocked"] = false
				data["kitchen_pinned"] = false
				data["recipes_discovered"] = []
				data["recipes_revealed"] = []
				data["achievements_done"] = []
			3: # v3 -> v4: fogão com tempo (panela guardada no save)
				data["pot"] = []
				data["cooking"] = ""
				data["cook_ends_at"] = 0.0
				data["cook_duration"] = 0.0
			4: # v4 -> v5: pomar e melhorias da cozinha
				data["kitchen_tools"] = []
				data["orchard_unlocked"] = false
				data["orchard_pinned"] = false
				data["trees"] = []
		v += 1
		data["version"] = v
	return data
