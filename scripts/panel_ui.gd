class_name PanelUI
extends PanelContainer
## Painel que aparece acima da faixa quando o jogo é expandido: Mochila, Loja, Oficina, Diário e Opções.
## Cada item aparece com o ícone em pixel art (ItemIcon) para o jogador ver o que compra ou vende.

signal close_requested
signal tutorial_requested
signal reset_layout_requested
## jogador escolheu outro idioma ("pt" ou "en")
signal language_changed(lang: String)

var _tabs := TabContainer.new()
var _bag := VBoxContainer.new()
var _shop := VBoxContainer.new()
var _craft := VBoxContainer.new()
var _diary := VBoxContainer.new()
var _options := VBoxContainer.new()
## versão de navegador: sem janelas para pôr de volta no canto
var web := false
const CONFIRM_RESET_SECONDS := 5.0

var _confirm_reset := false
var _confirm_token := 0


func _ready() -> void:
	var th := Theme.new()
	th.default_font_size = 12
	theme = th
	var box := StyleBoxFlat.new()
	box.bg_color = Color("3e2a1c")
	box.border_color = Color("c8a165")
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	add_theme_stylebox_override("panel", box)
	# PanelContainer estica o filho; um Control intermediário permite sobrepor o botão Fechar
	var root := Control.new()
	add_child(root)
	root.add_child(_tabs)
	_tabs.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var close := Button.new()
	close.text = "Fechar  x"
	close.tooltip_text = "Recolher o painel (Esc)"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(func() -> void: close_requested.emit())
	root.add_child(close)
	close.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	close.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	for pair in [[_bag, "Mochila"], [_shop, "Loja"], [_craft, "Oficina"], [_diary, "Diário"], [_options, "Opções"]]:
		var scroll := ScrollContainer.new()
		scroll.name = str(pair[1])
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var content: VBoxContainer = pair[0]
		content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(content)
		_tabs.add_child(scroll)
	Game.changed.connect(refresh)
	# fechar o painel desarma a confirmação de apagar progresso
	visibility_changed.connect(func() -> void:
		if not visible:
			_disarm_reset())
	refresh()


func refresh() -> void:
	_build_bag()
	_build_shop()
	_build_craft()
	_build_diary()
	_build_options()


func _clear(c: Container) -> void:
	for child in c.get_children():
		c.remove_child(child)
		child.queue_free()


func _label(text: String, color: Color = Color("f3e5c8")) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	return l


func _button(text: String, cb: Callable, disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.disabled = disabled
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b


func _header(text: String) -> Label:
	return _label(text, Color("ffd54f"))


# ---------------------------------------------------------------- Mochila

func _build_bag() -> void:
	_clear(_bag)
	_bag.add_child(_header(tr("Moedas: %d") % Game.coins))
	_bag.add_child(_label(tr("Semente para plantar (clique no canteiro vazio):")))
	var seeds_row := HFlowContainer.new()
	for id in GameData.CROP_ORDER:
		var n: int = Game.seeds.get(id, 0)
		if n <= 0 and Game.selected_seed != id:
			continue
		var b := _button("%s (%d)" % [GameData.item_name(id), n], func() -> void:
			Game.selected_seed = id
			Game.changed.emit())
		b.toggle_mode = true
		b.button_pressed = Game.selected_seed == id
		seeds_row.add_child(_with_icon(ItemIcon.make(id, "seed"), b))
	_bag.add_child(seeds_row)
	_bag.add_child(HSeparator.new())
	_bag.add_child(_label(tr("Itens:")))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	var any := false
	for id in GameData.all_items():
		var n: int = Game.items.get(id, 0)
		if n <= 0:
			continue
		any = true
		grid.add_child(ItemIcon.make(id))
		grid.add_child(_label(GameData.item_name(id)))
		grid.add_child(_label("x%d" % n))
		grid.add_child(_label(tr("%d moedas") % (GameData.item_value(id) * n), Color("ffd54f")))
		grid.add_child(_button(tr("Vender"), func() -> void: Game.sell_item(id)))
	if any:
		_bag.add_child(grid)
	else:
		grid.free()
		_bag.add_child(_label(tr("Vazia. Colha plantas ou pesque no lago!"), Color("a1887f")))
	var total := Game.sell_all_value()
	var all := _button(tr("Vender tudo (+%d)") % total, func() -> void: Game.sell_all(), total <= 0)
	all.tooltip_text = tr("Guarda ovo, leite, lã, trufa e os itens da Oficina, que servem de ingrediente")
	_bag.add_child(all)
	_bag.add_child(_label(tr("Vender tudo guarda ovos, leite, lã, trufa e itens da Oficina (venda um a um)."), Color("a1887f")))


## Ícone + controle lado a lado.
func _with_icon(icon: Control, c: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_child(icon)
	row.add_child(c)
	return row


# ---------------------------------------------------------------- Loja

func _build_shop() -> void:
	_clear(_shop)
	_shop.add_child(_header(tr("Moedas: %d") % Game.coins))
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 10)
	for h in ["", tr("Semente"), tr("Preço"), tr("Cresce"), tr("Vende"), ""]:
		grid.add_child(_label(h, Color("c8a165")))
	for id in GameData.CROP_ORDER:
		var c := GameData.crop(id)
		var price: int = int(c["seed"])
		grid.add_child(ItemIcon.make(id, "seed"))
		grid.add_child(_label(GameData.item_name(id)))
		grid.add_child(_label(str(price)))
		grid.add_child(_label(GameData.format_time(float(c["grow"]))))
		grid.add_child(_label(str(c["sell"])))
		var row := HBoxContainer.new()
		row.add_child(_button("+1", func() -> void: Game.buy_seed(id, 1), Game.coins < price))
		row.add_child(_button("+5", func() -> void: Game.buy_seed(id, 5), Game.coins < price * 5))
		grid.add_child(row)
	_shop.add_child(grid)
	_shop.add_child(HSeparator.new())
	_shop.add_child(_header(tr("Melhorias")))
	_upgrade_row("vara", tr("Vara de pesca nv %d (zona maior, peixes raros)") % Game.rod_level, Game.next_rod_cost(), Game.buy_rod)
	_upgrade_row("regador", tr("Regador nv %d (regar corta %d%% do tempo)") % [Game.can_level, roundi(Game.can_bonus() * 100)], Game.next_can_cost(), Game.buy_can)
	_upgrade_row("canteiro", tr("Canteiros: %d de %d") % [Game.plots_unlocked, Game.MAX_PLOTS], Game.next_plot_cost(), Game.buy_plot)
	_shop.add_child(HSeparator.new())
	_shop.add_child(_header(tr("Cozinha")))
	if Game.kitchen_unlocked:
		_done_row("cozinha", tr("Cozinha: liberada (entre pela casinha)"))
		for tool in GameData.KITCHEN_TOOL_ORDER:
			var t: Dictionary = GameData.KITCHEN_TOOLS[tool]
			var text := "%s: %s" % [tr(str(t["name"])), tr(str(t["desc"]))]
			if Game.has_tool(tool):
				_done_row(tool, text + tr(" (comprado)"))
			else:
				_upgrade_row(tool, text, int(t["cost"]), func() -> bool: return Game.buy_kitchen_tool(tool))
	else:
		_upgrade_row("cozinha", tr("Cozinha (descubra receitas; entrada pela casinha)"), GameData.KITCHEN_COST, Game.buy_kitchen)
	_shop.add_child(HSeparator.new())
	_build_shop_animals()
	_shop.add_child(HSeparator.new())
	_build_shop_orchard()


func _build_shop_animals() -> void:
	if not Game.pet_area_unlocked:
		_shop.add_child(_header(tr("Animais")))
		_upgrade_row("cercado", tr("Cercado de animais (entrada pela porteira à esquerda)"), GameData.PET_AREA_COST, Game.buy_pet_area)
		return
	_shop.add_child(_header(tr("Animais: %d de %d no cercado") % [Game.animals.size(), GameData.PET_SLOTS]))
	var full := Game.animals.size() >= GameData.PET_SLOTS
	var agrid := GridContainer.new()
	agrid.columns = 6
	agrid.add_theme_constant_override("h_separation", 10)
	for h in ["", tr("Filhote"), tr("Preço"), tr("Adulto em"), tr("Produz"), ""]:
		agrid.add_child(_label(h, Color("c8a165")))
	for kind in GameData.ANIMAL_ORDER:
		var a := GameData.animal(kind)
		var cost: int = int(a["cost"])
		var product := str(a["product"])
		agrid.add_child(ItemIcon.make(kind, "animal"))
		agrid.add_child(_label(tr(str(a["name"]))))
		agrid.add_child(_label(str(cost)))
		agrid.add_child(_label(GameData.format_time(float(a["grow"]))))
		agrid.add_child(_with_icon(ItemIcon.make(product), _label(tr("a cada %s") % GameData.format_time(float(a["cycle"])))))
		agrid.add_child(_button(tr("Comprar"), func() -> void: Game.buy_animal(kind), full or Game.coins < cost))
	_shop.add_child(agrid)
	_shop.add_child(_label(tr("Os produtos acumulam até %d por animal enquanto você está fora.") % GameData.ANIMAL_STOCK_MAX, Color("a1887f")))
	if Game.animals.is_empty():
		return
	_shop.add_child(_label(tr("No cercado (vender devolve metade do preço e libera a baia):"), Color("c8a165")))
	for i in Game.animals.size():
		var kind := str(Game.animals[i]["kind"])
		var aname := tr(str(GameData.animal(kind)["name"]))
		# só nome e fase: o painel não se redesenha a cada segundo, então tempos ficariam velhos
		var l := _label("%s%s" % [aname, "" if Game.animal_is_adult(i) else tr(" (filhote)")])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row := _with_icon(ItemIcon.make(kind, "animal"), l)
		var idx := i
		row.add_child(_button(tr("Vender (+%d)") % Game.animal_sell_price(i), func() -> void: Game.sell_animal(idx)))
		_shop.add_child(row)


func _build_shop_orchard() -> void:
	if not Game.orchard_unlocked:
		_shop.add_child(_header(tr("Pomar")))
		if not Game.pet_area_unlocked:
			_done_row("pomar", tr("Pomar: fica depois do cercado (compre o cercado primeiro)"))
		else:
			_upgrade_row("pomar", tr("Pomar com árvores frutíferas (saída à esquerda do cercado)"), GameData.ORCHARD_COST, Game.buy_orchard)
		return
	_shop.add_child(_header(tr("Pomar: %d de %d árvores") % [Game.trees.size(), GameData.ORCHARD_SLOTS]))
	var full := Game.trees.size() >= GameData.ORCHARD_SLOTS
	var tgrid := GridContainer.new()
	tgrid.columns = 6
	tgrid.add_theme_constant_override("h_separation", 10)
	for h in ["", tr("Muda"), tr("Preço"), tr("Dá frutos em"), tr("Colheita"), ""]:
		tgrid.add_child(_label(h, Color("c8a165")))
	for kind in GameData.TREE_ORDER:
		var t := GameData.tree(kind)
		var cost: int = int(t["cost"])
		var fruit := str(t["fruit"])
		tgrid.add_child(ItemIcon.make(kind, "tree"))
		tgrid.add_child(_label(tr(str(t["name"]))))
		tgrid.add_child(_label(str(cost)))
		tgrid.add_child(_label(GameData.format_time(float(t["grow"]))))
		var text := tr("%d a cada %s") % [int(t["yield"]), GameData.format_time(float(t["cycle"]))]
		tgrid.add_child(_with_icon(ItemIcon.make(fruit), _label(text)))
		tgrid.add_child(_button(tr("Plantar"), func() -> void: Game.buy_tree(kind), full or Game.coins < cost))
	_shop.add_child(tgrid)
	if Game.trees.is_empty():
		return
	_shop.add_child(_label(tr("No pomar (cortar devolve metade do preço e libera o lugar):"), Color("c8a165")))
	for i in Game.trees.size():
		var kind := str(Game.trees[i]["kind"])
		var l := _label("%s%s" % [tr(str(GameData.tree(kind)["name"])), "" if Game.tree_is_adult(i) else tr(" (muda)")])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row := _with_icon(ItemIcon.make(kind, "tree"), l)
		var idx := i
		row.add_child(_button(tr("Cortar (+%d)") % Game.tree_sell_price(i), func() -> void: Game.sell_tree(idx)))
		_shop.add_child(row)


func _upgrade_row(icon: String, text: String, cost: int, cb: Callable) -> void:
	var l := _label(text)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	var row := _with_icon(ItemIcon.make(icon, "upgrade"), l)
	if cost <= 0:
		row.add_child(_label(tr("máximo"), Color("a1887f")))
	else:
		row.add_child(_button(tr("Comprar (%d)") % cost, func() -> void: cb.call(), Game.coins < cost))
	_shop.add_child(row)


## Linha só informativa (já comprado / ainda indisponível).
func _done_row(icon: String, text: String) -> void:
	var l := _label(text, Color("a1887f"))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	_shop.add_child(_with_icon(ItemIcon.make(icon, "upgrade"), l))


# ---------------------------------------------------------------- Oficina

func _build_craft() -> void:
	_clear(_craft)
	_craft.add_child(_label(tr("Processe colheitas e produtos dos animais. Pratos são feitos na Cozinha."), Color("a1887f")))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	for h in ["", tr("Receita"), tr("Ingredientes (tem/precisa)"), tr("Vende"), ""]:
		grid.add_child(_label(h, Color("c8a165")))
	for rid in GameData.RECIPE_ORDER:
		var r := GameData.recipe(rid)
		var ok := Game.can_craft(rid)
		var parts := HBoxContainer.new()
		for id: String in r:
			var have: int = Game.items.get(id, 0)
			parts.add_child(ItemIcon.make(id))
			parts.add_child(_label("%s %d/%d" % [GameData.item_name(id), have, int(r[id])], Color("f3e5c8") if ok else Color("a1887f")))
		grid.add_child(ItemIcon.make(rid))
		grid.add_child(_label(GameData.item_name(rid)))
		grid.add_child(parts)
		grid.add_child(_label(str(GameData.item_value(rid)), Color("ffd54f")))
		grid.add_child(_button(tr("Fazer"), func() -> void: Game.craft(rid), not ok))
	_craft.add_child(grid)


# ---------------------------------------------------------------- Diário

func _build_diary() -> void:
	_clear(_diary)
	_diary.add_child(_header(tr("Peixes pescados")))
	for id in GameData.FISH_ORDER:
		var n: int = Game.stats.get("fish_" + id, 0)
		var f := GameData.fish(id)
		var locked := Game.rod_level < int(f["min_rod"])
		var name := tr("???  (vara nv %d)") % int(f["min_rod"]) if locked and n == 0 else GameData.item_name(id)
		_diary.add_child(_label("  %s: %d" % [name, n]))
	_diary.add_child(_header(tr("Colheitas")))
	var crops: PackedStringArray = []
	for id in GameData.CROP_ORDER:
		crops.append("%s: %d" % [GameData.item_name(id), Game.stats.get("harvest_" + id, 0)])
	var cl := _label("  " + "   ".join(crops))
	cl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_diary.add_child(cl)
	if Game.orchard_unlocked:
		_diary.add_child(_header(tr("Frutas")))
		var fruits: PackedStringArray = []
		for id in GameData.FRUIT_ORDER:
			fruits.append("%s: %d" % [GameData.item_name(id), Game.stats.get("fruit_" + id, 0)])
		_diary.add_child(_label("  " + "   ".join(fruits)))
	_diary.add_child(_header(tr("Conquistas (%d de %d)") % [Game.achievements_done.size(), GameData.ACHIEVEMENTS.size()]))
	for a: Dictionary in GameData.ACHIEVEMENTS:
		var done := str(a["id"]) in Game.achievements_done
		var prog := mini(Game.achievement_progress(a), int(a["target"]))
		var prize := tr("receita") if str(a.get("reveals", "")) != "" else tr("+%d moedas") % int(a.get("reward", 0))
		var state := tr("(feito)") if done else "%d/%d" % [prog, int(a["target"])]
		var text := "  %s: %s  %s  [%s]" % [tr(str(a["name"])), tr(str(a["desc"])), state, prize]
		_diary.add_child(_label(text, Color("aed581") if done else Color("f3e5c8")))
	var made: PackedStringArray = []
	for id in GameData.GOODS_ORDER:
		for prefix in ["product_", "craft_", "cook_"]:
			var n: int = Game.stats.get(prefix + id, 0)
			if n > 0:
				made.append("%s: %d" % [GameData.item_name(id), n])
	if not made.is_empty():
		_diary.add_child(_header(tr("Cercado, oficina e cozinha")))
		var l := _label("  " + "   ".join(made))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		_diary.add_child(l)
	_diary.add_child(HSeparator.new())
	_diary.add_child(_label(tr("Dica: plantas, animais e árvores crescem mesmo com o jogo fechado."), Color("a1887f")))


# ---------------------------------------------------------------- Opções

func _build_options() -> void:
	_clear(_options)
	_options.add_child(_header(tr("Som")))
	var sound := HBoxContainer.new()
	var music := CheckButton.new()
	music.text = tr("Música")
	music.focus_mode = Control.FOCUS_NONE
	music.button_pressed = Sound.music_on
	music.toggled.connect(func(on: bool) -> void: Sound.set_music(on))
	sound.add_child(music)
	var sfx := CheckButton.new()
	sfx.text = tr("Efeitos sonoros")
	sfx.focus_mode = Control.FOCUS_NONE
	sfx.button_pressed = Sound.sfx_on
	sfx.toggled.connect(func(on: bool) -> void: Sound.set_sfx(on))
	sound.add_child(sfx)
	_options.add_child(sound)
	_options.add_child(HSeparator.new())
	_options.add_child(_header(tr("Idioma")))
	var langs := HBoxContainer.new()
	var group := ButtonGroup.new()
	for lang: String in I18n.LANGUAGES:
		var b := Button.new()
		b.text = str(I18n.LANGUAGE_NAMES[lang])
		# nome do idioma sempre escrito nele mesmo
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = I18n.current() == lang
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: language_changed.emit(lang))
		langs.add_child(b)
	_options.add_child(langs)
	_options.add_child(HSeparator.new())
	_options.add_child(_header(tr("Ajuda") if web else tr("Janela")))
	var tools := HBoxContainer.new()
	tools.add_child(_button(tr("Rever tutorial"), func() -> void: tutorial_requested.emit()))
	if not web:
		tools.add_child(_button(tr("Janelas de volta ao canto"), func() -> void: reset_layout_requested.emit()))
	_options.add_child(tools)
	_options.add_child(HSeparator.new())
	_options.add_child(_header(tr("Progresso")))
	_options.add_child(_label(tr("Apaga moedas, plantas, animais, árvores e receitas. Não dá para desfazer."), Color("a1887f")))
	var text := tr("Tem certeza? Clique de novo") if _confirm_reset else tr("Apagar progresso")
	var reset := _button(text, _on_reset)
	reset.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_options.add_child(reset)


func _on_reset() -> void:
	if not _confirm_reset:
		_confirm_reset = true
		_confirm_token += 1
		var token := _confirm_token
		refresh()
		# sem o segundo clique em alguns segundos, o botão desarma
		get_tree().create_timer(CONFIRM_RESET_SECONDS).timeout.connect(func() -> void:
			if token == _confirm_token:
				_disarm_reset())
		return
	_confirm_reset = false
	Game.new_game()
	Game.save_game()


func _disarm_reset() -> void:
	if not _confirm_reset:
		return
	_confirm_reset = false
	_confirm_token += 1
	refresh()
