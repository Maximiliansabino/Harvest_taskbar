class_name RecipeBookUI
extends PanelContainer
## Livro de receitas: abre acima da cozinha quando o fazendeiro clica no livro.
## Receitas escondidas mostram só quantos ingredientes pedem; as conhecidas podem ser
## cozinhadas direto daqui (a panela é preenchida e o fogão acende).

signal close_requested

const TEXT := Color("f3e5c8")
const GOLD := Color("ffd54f")
const SOFT := Color("c8a165")
## falta ingrediente: ainda legível sobre o marrom
const MISSING := Color("ffab91")
const UNKNOWN := Color("bcaaa4")

var _title := Label.new()
var _status := Label.new()
## uma linha por receita (nome | ingredientes | tempo | valor | Cozinhar)
var _book := GridContainer.new()


func _ready() -> void:
	var th := Theme.new()
	th.default_font_size = 13
	theme = th
	var box := StyleBoxFlat.new()
	box.bg_color = Color("3e2a1c")
	box.border_color = Color("c8a165")
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	add_theme_stylebox_override("panel", box)

	var root := VBoxContainer.new()
	add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	_title.add_theme_color_override("font_color", GOLD)
	_title.add_theme_font_size_override("font_size", 15)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	var close := Button.new()
	close.text = "Fechar  x"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(func() -> void: close_requested.emit())
	header.add_child(close)
	_status.add_theme_color_override("font_color", SOFT)
	root.add_child(_status)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_book.columns = 5
	_book.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_book.add_theme_constant_override("h_separation", 12)
	_book.add_theme_constant_override("v_separation", 4)
	scroll.add_child(_book)

	Game.changed.connect(refresh)
	visibility_changed.connect(refresh)
	refresh()


func _label(text: String, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	return l


func _clear(c: Container) -> void:
	for child in c.get_children():
		c.remove_child(child)
		child.queue_free()


func refresh() -> void:
	if not is_visible_in_tree():
		return
	var known := 0
	for rid in GameData.KITCHEN_ORDER:
		if Game.recipe_known(rid):
			known += 1
	_title.text = tr("Livro de receitas (%d de %d)") % [known, GameData.KITCHEN_ORDER.size()]
	var idle := Game.stove_state() == "idle"
	match Game.stove_state():
		"done":
			_status.text = tr("Tem prato pronto no balcão: pegue antes de cozinhar outro.")
		"cooking":
			_status.text = tr("O fogão está ocupado: espere o prato ficar pronto.")
		_:
			_status.text = tr("Descubra receitas testando combinações na panela, ou por conquistas (Diário).")
	_clear(_book)
	for rid in GameData.KITCHEN_ORDER:
		_add_row(rid, idle)


## " (tacho)" / " (forno)" depois do nome, para pratos que pedem melhoria.
func _tool_suffix(rid: String) -> String:
	var tool := GameData.recipe_tool(rid)
	return "" if tool == "" else " (%s)" % tr(tool)


func _add_row(rid: String, idle: bool) -> void:
	var r := GameData.kitchen_recipe(rid)
	var tool := GameData.recipe_tool(rid)
	if not Game.recipe_known(rid):
		_book.add_child(_label("???" + _tool_suffix(rid), UNKNOWN))
		_book.add_child(_label(tr("%d ingredientes") % GameData.ingredient_count(r), UNKNOWN))
		for k in 3:
			_book.add_child(_label(""))
		return
	var parts: PackedStringArray = []
	var can := true
	for id: String in r:
		parts.append("%d %s" % [int(r[id]), GameData.item_name(id)])
		# o que está na panela volta para a mochila antes de cozinhar, então conta também
		if Game.items.get(id, 0) + Game.pot.count(id) < int(r[id]):
			can = false
	var title := HBoxContainer.new()
	title.add_child(ItemIcon.make(rid))
	title.add_child(_label(GameData.item_name(rid) + _tool_suffix(rid), GOLD))
	_book.add_child(title)
	var ing := _label(" + ".join(parts), TEXT if can else MISSING)
	ing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ing.tooltip_text = "" if can else tr("Falta ingrediente na mochila")
	ing.mouse_filter = Control.MOUSE_FILTER_PASS
	_book.add_child(ing)
	_book.add_child(_label(GameData.format_time(GameData.cook_seconds(rid)), SOFT))
	_book.add_child(_label(str(GameData.item_value(rid)), GOLD))
	var b := Button.new()
	b.text = tr("Cozinhar")
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not can or not idle or not Game.has_tool(tool)
	if not Game.has_tool(tool):
		b.tooltip_text = tr("Precisa de %s (Loja)") % tr(str(GameData.KITCHEN_TOOLS[tool]["name"])).to_lower()
	b.pressed.connect(func() -> void: Game.cook_recipe(rid))
	_book.add_child(b)
