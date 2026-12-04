class_name KitchenView
extends Node2D
## Cozinha desenhada: janela própria acima da faixa. O fazendeiro entra pela porta e usa
## a prateleira (ingredientes), a panela no fogão, o livro de receitas e o balcão (prato pronto).
## 128x34 pixels lógicos, ampliados por `scale`. A lógica fica no Game; aqui só desenho e cliques.

signal close_requested
signal pin_toggled
signal drag_requested
signal book_requested
## texto de ajuda do que está sob o mouse (ou o estado do fogão)
signal hint_changed(text: String)

const W := 128
const H := 34
## faixa de cima com título, dica e botões
const TOP_BAR := 8
const GROUND := 28
const WALK_SPEED := 34.0
const BTN_GRIP := Rect2(101, 1, 6, 6)
const BTN_PIN := Rect2(109, 1, 6, 6)
const BTN_CLOSE := Rect2(117, 1, 6, 6)
## prateleira: 2 andares de 7 ícones (5x4)
const SHELF := Rect2(3, 10, 39, 18)
const SHELF_COLS := 7
const SHELF_ROWS := 2
const POT_SLOT_X0 := 43
const POT_SLOT_Y := 9
const POT := Rect2(48, 14, 11, 5)
const STOVE := Rect2(45, 19, 17, 9)
const LECTERN := Rect2(71, 15, 9, 13)
const COUNTER := Rect2(85, 20, 22, 8)
const DISH_POS := Vector2(92, 15)
const DOOR := Rect2(112, 12, 11, 16)
const ENTRY_X := 117.0
const SHELF_STAND_X := 24.0
const STOVE_STAND_X := 65.0
const COUNTER_STAND_X := 96.0

var pinned := false
## versão de navegador: tudo numa página só, sem arrastar janelas
var web := false
var has_farmer := false
var farmer_x: float = ENTRY_X
var farmer_target: float = ENTRY_X
var farmer_right := false
var farmer_working: float = 0.0
## ingrediente que o fazendeiro leva da prateleira para a panela (só visual)
var carrying := ""
var anim_time: float = 0.0
var shelf_page := 0
var _action: Callable = Callable()
var _hover := ""
var _hint := ""
var _wall_box := StyleBoxFlat.new()


func _ready() -> void:
	_wall_box.bg_color = Color("f3e0c0")
	_wall_box.set_corner_radius_all(3)


# ---------------------------------------------------------------- fazendeiro

func farmer_enter() -> void:
	has_farmer = true
	farmer_x = ENTRY_X
	carrying = ""
	_walk(COUNTER_STAND_X + 8.0, Callable())


func farmer_leave() -> void:
	has_farmer = false
	carrying = ""
	_action = Callable()


## Qualquer caminhada nova cancela o que ele levava (o ingrediente já está na panela).
func _walk(x: float, action: Callable) -> void:
	carrying = ""
	farmer_target = clampf(x, 6.0, ENTRY_X)
	if absf(farmer_target - farmer_x) > 0.5:
		farmer_right = farmer_target > farmer_x
	_action = action


func _work(seconds: float) -> void:
	farmer_working = seconds


# ---------------------------------------------------------------- áreas

## ingredientes da mochila que podem ir para a panela
func shelf_items() -> Array[String]:
	var out: Array[String] = []
	for id in GameData.KITCHEN_INGREDIENTS:
		if Game.items.get(id, 0) > 0:
			out.append(id)
	return out


func _per_page(total: int) -> int:
	var slots := SHELF_COLS * SHELF_ROWS
	return slots if total <= slots else slots - 1


func shelf_pages() -> int:
	var n := shelf_items().size()
	return maxi(1, ceili(float(n) / _per_page(n)))


func shelf_slot_rect(i: int) -> Rect2:
	var col := i % SHELF_COLS
	var row := i / SHELF_COLS
	return Rect2(SHELF.position.x + 3 + col * 5, SHELF.position.y + 2 + row * 7, 5, 4)


## O que está na posição i da prateleira nesta página: id, "next" (seta) ou "".
func shelf_entry(i: int) -> String:
	var list := shelf_items()
	var per := _per_page(list.size())
	if per < SHELF_COLS * SHELF_ROWS and i == per:
		return "next"
	var idx := shelf_page * per + i
	if i >= per or idx >= list.size():
		return ""
	return list[idx]


func pot_slot_rect(i: int) -> Rect2:
	return Rect2(POT_SLOT_X0 + i * 5, POT_SLOT_Y, 5, 4)


## Nome da área sob o ponto: "shelf:3", "pot:1", "stove", "book", "counter", "grip"... ou "".
func area_at(p: Vector2) -> String:
	if not web and BTN_GRIP.grow(1).has_point(p):
		return "grip"
	if BTN_PIN.grow(1).has_point(p):
		return "pin"
	if BTN_CLOSE.grow(1).has_point(p):
		return "close"
	for i in SHELF_COLS * SHELF_ROWS:
		if shelf_slot_rect(i).grow(0.5).has_point(p):
			return "shelf:%d" % i
	for i in GameData.POT_SIZE:
		if pot_slot_rect(i).has_point(p):
			return "pot:%d" % i
	if POT.grow(1).merge(STOVE).has_point(p):
		return "stove"
	if LECTERN.grow(1).has_point(p):
		return "book"
	if Rect2(COUNTER.position.x, DISH_POS.y - 2, COUNTER.size.x, COUNTER.end.y - DISH_POS.y + 2).has_point(p):
		return "counter"
	return ""


# ---------------------------------------------------------------- lógica

func _process(delta: float) -> void:
	anim_time += delta
	shelf_page = clampi(shelf_page, 0, shelf_pages() - 1)
	if has_farmer:
		if farmer_working > 0.0:
			farmer_working -= delta
		elif absf(farmer_target - farmer_x) > 0.01:
			var step := WALK_SPEED * delta
			if absf(farmer_target - farmer_x) <= step:
				farmer_x = farmer_target
				if _action.is_valid():
					var a := _action
					_action = Callable()
					a.call()
			else:
				farmer_x += step * signf(farmer_target - farmer_x)
	var m := get_local_mouse_position()
	_hover = area_at(m) if Rect2(0, 0, W, H).has_point(m) else ""
	var text := _hint_for(_hover)
	if text != _hint:
		_hint = text
		hint_changed.emit(text)
	queue_redraw()


func _hint_for(area: String) -> String:
	var st := Game.stove_state()
	if area.begins_with("shelf:"):
		var id := shelf_entry(int(area.get_slice(":", 1)))
		if id == "next":
			return tr("Mais ingredientes (página %d de %d)") % [shelf_page + 1, shelf_pages()]
		if id != "":
			return tr("%s (%d): pôr na panela") % [GameData.item_name(id), Game.items.get(id, 0)]
	elif area.begins_with("pot:"):
		var i := int(area.get_slice(":", 1))
		if i < Game.pot.size():
			return tr("Tirar %s da panela") % GameData.item_name(Game.pot[i])
	elif area == "stove":
		if st == "idle":
			return tr("Cozinhar (%d de %d na panela)") % [Game.pot.size(), GameData.POT_SIZE] if not Game.pot.is_empty() else tr("Panela vazia: pegue da prateleira")
	elif area == "book":
		return tr("Livro de receitas")
	elif area == "counter" and st == "done":
		return tr("Pegar o prato")
	elif area == "grip":
		return tr("Arraste para mover")
	elif area == "pin":
		return tr("Fixada: fica aberta") if pinned else tr("Fixar a cozinha na tela")
	elif area == "close":
		return tr("Sair da cozinha")
	# estado geral
	match st:
		"cooking":
			var what := GameData.item_name(Game.cooking) if Game.recipe_known(Game.cooking) else "???"
			return tr("Cozinhando %s: %s") % [what, GameData.format_time(Game.cook_time_left())]
		"done":
			return tr("Prato pronto no balcão!")
	if Game.pot.is_empty():
		return tr("Clique nos ingredientes da prateleira")
	return tr("Panela: %d de %d. Clique no fogão") % [Game.pot.size(), GameData.POT_SIZE]


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var p := get_local_mouse_position()
	if not Rect2(0, 0, W, H).has_point(p):
		return
	get_viewport().set_input_as_handled()
	handle_click(p)


func handle_click(p: Vector2) -> void:
	var area := area_at(p)
	match area:
		"grip":
			drag_requested.emit()
			return
		"pin":
			pin_toggled.emit()
			return
		"close":
			close_requested.emit()
			return
		"stove":
			_click_stove()
			return
		"book":
			if has_farmer:
				_walk(LECTERN.get_center().x - 7.0, func() -> void: farmer_right = true)
			book_requested.emit()
			return
		"counter":
			_click_counter()
			return
	if area.begins_with("shelf:"):
		_click_shelf(int(area.get_slice(":", 1)))
	elif area.begins_with("pot:"):
		var i := int(area.get_slice(":", 1))
		if Game.pot_remove(i) and has_farmer:
			_walk(STOVE_STAND_X, func() -> void: _face_and_work(POT.get_center().x))
	elif has_farmer:
		_walk(p.x, Callable())


func _click_shelf(i: int) -> void:
	var id := shelf_entry(i)
	if id == "next":
		shelf_page = (shelf_page + 1) % shelf_pages()
		return
	if id == "" or not Game.pot_add(id):
		return
	if not has_farmer:
		return
	# vai até a prateleira, pega o ingrediente e leva até a panela
	var r := shelf_slot_rect(i)
	_walk(r.get_center().x + 6.0, func() -> void:
		farmer_right = false
		_work(0.25)
		_walk(STOVE_STAND_X, func() -> void:
			carrying = ""
			_face_and_work(POT.get_center().x))
		carrying = id)


func _click_stove() -> void:
	match Game.stove_state():
		"idle":
			if Game.pot.is_empty():
				Game.toast.emit(tr("Panela vazia: clique nos ingredientes da prateleira"))
				return
			Game.start_cooking()
		"cooking":
			Game.toast.emit(tr("Ainda cozinhando: falta %s") % GameData.format_time(Game.cook_time_left()))
		"done":
			Game.collect_dish()
	if has_farmer:
		_walk(STOVE_STAND_X, func() -> void: _face_and_work(POT.get_center().x))


func _click_counter() -> void:
	if Game.stove_state() != "done":
		Game.toast.emit(tr("O prato aparece aqui quando fica pronto"))
		return
	Game.collect_dish()
	if has_farmer:
		_walk(COUNTER_STAND_X + 8.0, func() -> void: _face_and_work(COUNTER_STAND_X))


func _face_and_work(x: float) -> void:
	farmer_right = x > farmer_x
	_work(0.35)


# ---------------------------------------------------------------- desenho

func _draw() -> void:
	draw_style_box(_wall_box, Rect2(0, 0, W, H))
	# azulejos atrás do fogão e do balcão
	for tx in range(44, 108, 4):
		for ty in range(12, GROUND, 4):
			if (tx / 4 + ty / 4) % 2 == 0:
				draw_rect(Rect2(tx, ty, 4, 4), Color("e7d3ae"))
	# viga de cima (título, dica e botões)
	draw_rect(Rect2(0, 0, W, TOP_BAR), Color("6d4c41"))
	draw_rect(Rect2(0, TOP_BAR, W, 1), Color("4e342e"))
	# chão de tábuas
	draw_rect(Rect2(0, GROUND, W, H - GROUND), Color("a1724e"))
	draw_rect(Rect2(0, GROUND, W, 1), Color("7b5236"))
	for x in range(5, W, 11):
		draw_rect(Rect2(x, GROUND + 2 + (x / 11) % 3, 1, 2), Color("8a5f40"))
	_draw_shelf()
	_draw_stove()
	_draw_lectern()
	_draw_counter()
	_draw_door()
	if has_farmer:
		_draw_farmer()
	_draw_buttons()


func _hl(r: Rect2) -> void:
	draw_rect(r.grow(1), Color(1, 1, 0.6, 0.9), false, 1.0)


func _draw_shelf() -> void:
	var dark := Color("6d4c41")
	var wood := Color("a1887f")
	draw_rect(Rect2(SHELF.position.x, SHELF.position.y, 1, SHELF.size.y), dark)
	draw_rect(Rect2(SHELF.end.x - 1, SHELF.position.y, 1, SHELF.size.y), dark)
	for row in SHELF_ROWS:
		var y := SHELF.position.y + 6 + row * 7
		draw_rect(Rect2(SHELF.position.x, y, SHELF.size.x, 1), wood)
		draw_rect(Rect2(SHELF.position.x, y + 1, SHELF.size.x, 1), dark)
	for i in SHELF_COLS * SHELF_ROWS:
		var id := shelf_entry(i)
		var r := shelf_slot_rect(i)
		if id == "next":
			for k in 3:
				draw_rect(Rect2(r.position.x + 1 + k, r.position.y + k, 1, 4 - k * 2 if k < 2 else 1), Color("ffca28"))
		elif id != "":
			PixelArt.draw_item(self, r.position, id)
		if _hover == "shelf:%d" % i and id != "":
			_hl(r)


func _draw_stove() -> void:
	var st := Game.stove_state()
	var s := STOVE
	draw_rect(s, Color("455a64"))
	draw_rect(Rect2(s.position.x, s.position.y, s.size.x, 1), Color("78909c"))
	# melhoria usada pelo prato no fogo ("" = panela comum)
	var tool := GameData.recipe_tool(Game.cooking) if st != "idle" else ""
	if Game.has_tool("forno"):
		# porta do forno com vidro; brilha assando
		var glow := st == "cooking" and tool == "forno" and fmod(anim_time, 0.6) < 0.45
		draw_rect(Rect2(s.position.x + 3, s.position.y + 3, s.size.x - 6, 4), Color("263238"))
		draw_rect(Rect2(s.position.x + 4, s.position.y + 4, s.size.x - 8, 2), Color("ff7043") if glow else Color("37474f"))
		draw_rect(Rect2(s.position.x + 4, s.position.y + 2, s.size.x - 8, 1), Color("b0bec5"))
	else:
		# sem forno: armário de duas portinhas
		var wood := Color("8d6e63")
		draw_rect(Rect2(s.position.x + 2, s.position.y + 2, 6, 5), wood)
		draw_rect(Rect2(s.position.x + 9, s.position.y + 2, 6, 5), wood)
		draw_rect(Rect2(s.position.x + 7, s.position.y + 4, 1, 1), Color("ffd54f"))
		draw_rect(Rect2(s.position.x + 9, s.position.y + 4, 1, 1), Color("ffd54f"))
	if Game.has_tool("tacho") and tool != "tacho":
		_draw_tacho(Rect2(64, 10, 6, 3), true)
	# barra de progresso abaixo da porta
	if st != "idle":
		var w := (s.size.x - 4) * Game.cook_progress()
		draw_rect(Rect2(s.position.x + 2, s.end.y - 1, s.size.x - 4, 1), Color("263238"))
		draw_rect(Rect2(s.position.x + 2, s.end.y - 1, w, 1), Color("66bb6a"))
	# chama sob a panela (assando no forno, a boca fica apagada)
	if st == "cooking" and tool != "forno":
		for k in 3:
			var fy := 1.0 if fmod(anim_time * 3.0 + k * 0.4, 1.0) < 0.5 else 0.0
			draw_rect(Rect2(POT.position.x + 2 + k * 3, POT.end.y - fy, 1, 1), Color("ffb300"))
	# panela (ou o tacho de cobre, fazendo doce)
	var p := POT
	if tool == "tacho":
		_draw_tacho(Rect2(p.position.x - 1, p.position.y + 2, p.size.x + 2, p.size.y - 2), false)
	else:
		draw_rect(Rect2(p.position.x + 1, p.position.y + 1, p.size.x - 2, p.size.y - 1), Color("90a4ae"))
		draw_rect(Rect2(p.position.x, p.position.y + 1, 1, 1), Color("607d8b"))
		draw_rect(Rect2(p.end.x - 1, p.position.y + 1, 1, 1), Color("607d8b"))
		draw_rect(Rect2(p.position.x + 1, p.position.y + 1, p.size.x - 2, 1), Color("cfd8dc"))
	if st == "cooking" and tool != "forno":
		# bolhas e vapor subindo
		for k in 4:
			var t := fmod(anim_time * 0.7 + k * 0.25, 1.0)
			var vx := p.position.x + 2 + k * 2 + sin(anim_time * 2.0 + k) * 1.0
			draw_rect(Rect2(roundf(vx), p.position.y - t * 6.0, 1, 1), Color(1, 1, 1, 0.9 - t * 0.7))
		if fmod(anim_time, 0.5) < 0.25:
			draw_rect(Rect2(p.position.x + 3, p.position.y + 1, 1, 1), Color.WHITE)
	if _hover == "stove":
		_hl(Rect2(p.position.x, p.position.y, p.size.x, s.end.y - p.position.y))
	# ingredientes esperando na panela (só com o fogão livre)
	if st == "idle":
		for i in GameData.POT_SIZE:
			var r := pot_slot_rect(i)
			if i < Game.pot.size():
				var bob := 0.0 if fmod(anim_time + i * 0.3, 1.2) < 0.6 else -1.0
				PixelArt.draw_item(self, r.position + Vector2(0, bob), Game.pot[i])
				if _hover == "pot:%d" % i:
					_hl(r)
			else:
				draw_rect(Rect2(r.position.x + 2, r.position.y + 2, 1, 1), Color(0.43, 0.3, 0.2, 0.35))


## Tacho de cobre: pendurado na parede (hanging) ou no fogo, com o cabo de madeira.
func _draw_tacho(r: Rect2, hanging: bool) -> void:
	var copper := Color("b87333")
	var light := Color("e09a5a")
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1), light)
	draw_rect(Rect2(r.position.x, r.position.y + 1, r.size.x, r.size.y - 1), copper)
	draw_rect(Rect2(r.position.x + 1, r.end.y - 1, r.size.x - 2, 1), copper.darkened(0.25))
	if hanging:
		draw_rect(Rect2(r.get_center().x, r.position.y - 1, 1, 1), Color("4e342e"))
		draw_rect(Rect2(r.end.x, r.position.y + 1, 2, 1), Color("6d4c41"))
	elif Game.stove_state() == "cooking":
		var c: Color = GameData.DISH_COLORS.get(Game.cooking, copper)
		draw_rect(Rect2(r.position.x + 1, r.position.y, r.size.x - 2, 1), c if Game.recipe_known(Game.cooking) else Color("8d6e63"))


func _draw_lectern() -> void:
	var l := LECTERN
	var wood := Color("6d4c41")
	# pé e base do suporte
	draw_rect(Rect2(l.get_center().x - 1, l.position.y + 5, 2, l.size.y - 5), wood)
	draw_rect(Rect2(l.position.x + 1, l.end.y - 1, l.size.x - 2, 1), wood)
	draw_rect(Rect2(l.position.x, l.position.y + 4, l.size.x, 1), wood)
	# livro aberto: capa, páginas com linhas e lombada
	draw_rect(Rect2(l.position.x, l.position.y, l.size.x, 4), Color("c62828"))
	draw_rect(Rect2(l.position.x + 1, l.position.y, 3, 3), Color("fffde7"))
	draw_rect(Rect2(l.position.x + 5, l.position.y, 3, 3), Color("fffde7"))
	draw_rect(Rect2(l.position.x + 4, l.position.y, 1, 4), Color("8e1c1c"))
	for k in 2:
		draw_rect(Rect2(l.position.x + 1, l.position.y + k + 1, 2, 1), Color("bcaaa4"))
		draw_rect(Rect2(l.position.x + 5, l.position.y + k + 1, 2, 1), Color("bcaaa4"))
	if _hover == "book":
		_hl(l)


func _draw_counter() -> void:
	var c := COUNTER
	draw_rect(Rect2(c.position.x, c.position.y + 1, c.size.x, c.size.y - 1), Color("8d6e63"))
	draw_rect(Rect2(c.position.x - 1, c.position.y, c.size.x + 2, 1), Color("d7ccc8"))
	for k in 2:
		draw_rect(Rect2(c.position.x + 3 + k * 11, c.position.y + 3, 7, 3), Color("795548"))
	if Game.stove_state() == "done":
		PixelArt.draw_dish(self, DISH_POS, Game.cooking)
		if fmod(anim_time, 1.0) < 0.5:
			draw_rect(Rect2(DISH_POS.x + 7, DISH_POS.y - 2, 1, 1), Color.WHITE)
		if _hover == "counter":
			_hl(Rect2(DISH_POS.x, DISH_POS.y, 7, 5))


func _draw_door() -> void:
	var d := DOOR
	draw_rect(d, Color("6d4c41"))
	draw_rect(Rect2(d.position.x + 1, d.position.y + 1, d.size.x - 2, d.size.y - 1), Color("8d6e63"))
	draw_rect(Rect2(d.position.x + 2, d.position.y + 3, d.size.x - 4, 4), Color("795548"))
	draw_rect(Rect2(d.position.x + 2, d.position.y + 9, d.size.x - 4, 5), Color("795548"))
	draw_rect(Rect2(d.position.x + 2, d.position.y + 9, 1, 1), Color("ffca28"))


func _draw_farmer() -> void:
	var walking := absf(farmer_target - farmer_x) > 0.01 and farmer_working <= 0.0
	var frame := PixelArt.FARMER_B if walking and fmod(anim_time, 0.3) < 0.15 else PixelArt.FARMER_A
	var bob := -1.0 if farmer_working > 0.0 and fmod(farmer_working, 0.2) < 0.1 else 0.0
	var foot := Vector2(roundf(farmer_x), GROUND + bob)
	PixelArt.draw_sprite(self, frame, foot, not farmer_right)
	if carrying != "":
		PixelArt.draw_item(self, Vector2(foot.x - 2, foot.y - 18), carrying)


func _draw_buttons() -> void:
	var bg := Color(0.2, 0.15, 0.1, 0.75)
	if not web:
		PixelArt.draw_grip(self, BTN_GRIP)
	PixelArt.draw_pin(self, BTN_PIN, pinned)
	draw_rect(BTN_CLOSE, bg)
	var q := BTN_CLOSE.position
	for k in 3:
		draw_rect(Rect2(q.x + 1 + k, q.y + 1 + k, 1, 1), Color.WHITE)
		draw_rect(Rect2(q.x + 3 - k, q.y + 1 + k, 1, 1), Color.WHITE)
