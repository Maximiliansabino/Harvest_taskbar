class_name OrchardView
extends Node2D
## Pomar: janela própria à esquerda do cercado. O fazendeiro chega pela porteira da direita
## (vindo do cercado) e colhe as frutas das árvores grandes.
## 104x44 pixels lógicos; acima de PANEL_TOP é transparente e o clique atravessa.

signal close_requested
signal pin_toggled
signal drag_requested
## o fazendeiro saiu pela porteira da direita e volta para o cercado
signal exit_requested

const W := 104
const H := 44
const RIVER_H := StripView.RIVER_H
const TOTAL_H := H + RIVER_H
const PANEL_TOP := 6
const GROUND := 36
const SLOT_X0 := 3
const SLOT_W := 24
const BTN_GRIP := Rect2(77, 7, 7, 7)
const BTN_PIN := Rect2(86, 7, 7, 7)
const BTN_CLOSE := Rect2(95, 7, 7, 7)
## porteira de volta para o cercado
const EXIT := Rect2(W - 5, GROUND - 9, 5, 12)
const ENTRY_X := 99.0
const WALK_SPEED := 34.0

var has_farmer := false
var farmer_x: float = ENTRY_X
var farmer_target: float = ENTRY_X
var farmer_right := false
var farmer_working: float = 0.0
var _farmer_action: Callable = Callable()
var pinned := false
## versão de navegador: tudo numa página só, sem arrastar janelas
var web := false
var anim_time: float = 0.0
var hover_slot: int = -1
var hover_exit := false
## frutas caindo na cesta depois da colheita: [x, y, vy, cor]
var _falling: Array = []

var _panel_box := StyleBoxFlat.new()
var _grass_box := StyleBoxFlat.new()


func _ready() -> void:
	_panel_box.bg_color = Color(0.62, 0.84, 0.98, 0.92)
	_panel_box.set_corner_radius_all(3)
	_grass_box.bg_color = Color("6abe30")
	var river := RiverView.new()
	add_child(river)
	river.setup(W, RIVER_H, H, GROUND + 3)


func farmer_enter() -> void:
	has_farmer = true
	farmer_x = ENTRY_X
	_walk(ENTRY_X - 12.0, Callable())


func farmer_leave() -> void:
	has_farmer = false
	_farmer_action = Callable()


func slot_rect(i: int) -> Rect2:
	return Rect2(SLOT_X0 + i * SLOT_W, PANEL_TOP + 8, SLOT_W, H - PANEL_TOP - 8)


func slot_at(p: Vector2) -> int:
	for i in GameData.ORCHARD_SLOTS:
		if slot_rect(i).has_point(p):
			return i
	return -1


func tree_x(i: int) -> float:
	return slot_rect(i).get_center().x


func _process(delta: float) -> void:
	anim_time += delta
	if has_farmer:
		if farmer_working > 0.0:
			farmer_working -= delta
		elif absf(farmer_target - farmer_x) > 0.01:
			var step := WALK_SPEED * delta
			if absf(farmer_target - farmer_x) <= step:
				farmer_x = farmer_target
				if _farmer_action.is_valid():
					var a := _farmer_action
					_farmer_action = Callable()
					a.call()
			else:
				farmer_x += step * signf(farmer_target - farmer_x)
	for f: Array in _falling:
		f[2] = float(f[2]) + 60.0 * delta
		f[1] = minf(float(f[1]) + float(f[2]) * delta, GROUND + 2.0)
	_falling = _falling.filter(func(f: Array) -> bool: return float(f[1]) < GROUND + 2.0 or float(f[2]) < 200.0)
	var m := get_local_mouse_position()
	var inside := Rect2(0, PANEL_TOP, W, H - PANEL_TOP).has_point(m)
	hover_exit = inside and EXIT.grow(1).has_point(m)
	hover_slot = -1 if hover_exit or not inside else slot_at(m)
	queue_redraw()


func _walk(x: float, action: Callable) -> void:
	farmer_target = clampf(x, 4.0, ENTRY_X)
	if absf(farmer_target - farmer_x) > 0.5:
		farmer_right = farmer_target > farmer_x
	_farmer_action = action
	farmer_working = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var p := get_local_mouse_position()
	if p.y < PANEL_TOP or p.x < 0 or p.x > W or p.y > H:
		return
	get_viewport().set_input_as_handled()
	handle_click(p)


func handle_click(p: Vector2) -> void:
	if not web and BTN_GRIP.grow(1).has_point(p):
		drag_requested.emit()
		return
	if BTN_PIN.grow(1).has_point(p):
		pin_toggled.emit()
		return
	if BTN_CLOSE.grow(1).has_point(p):
		close_requested.emit()
		return
	if EXIT.grow(1).has_point(p):
		if has_farmer:
			_walk(ENTRY_X, func() -> void: exit_requested.emit())
		else:
			exit_requested.emit()
		return
	var i := slot_at(p)
	if i < 0:
		if has_farmer:
			_walk(p.x, Callable())
		return
	if i >= Game.trees.size():
		Game.toast.emit(tr("Lugar livre: compre mudas na Loja"))
		return
	if has_farmer:
		var tx := tree_x(i)
		_walk(tx + (-6.0 if farmer_x < tx else 6.0), func() -> void: _use_tree(i))
	else:
		_use_tree(i)


func _use_tree(i: int) -> void:
	if i >= Game.trees.size():
		return
	if has_farmer:
		farmer_right = tree_x(i) > farmer_x
		farmer_working = 0.6
	var kind := str(Game.trees[i]["kind"])
	var n := Game.tree_stock(i)
	if Game.pick_tree(i):
		var color: Color = GameData.FRUITS[str(GameData.tree(kind)["fruit"])]["color"]
		for k in mini(n, 6):
			var fx := tree_x(i) - 5.0 + k * 2.0
			_falling.append([fx, GROUND - 14.0 + (k % 3) * 2.0, -20.0 + k * 4.0, color])
	else:
		Game.toast.emit(Game.tree_status(i))


# ---------------------------------------------------------------- desenho

func _draw() -> void:
	draw_style_box(_panel_box, Rect2(0, PANEL_TOP, W, H - PANEL_TOP))
	_draw_hills()
	draw_style_box(_grass_box, Rect2(0, GROUND, W, H - GROUND))
	for x in range(1, W - 1, 3):
		draw_rect(Rect2(x, GROUND, 1, 1), Color("8fd14f"))
	for i in GameData.ORCHARD_SLOTS:
		_draw_slot(i)
	_draw_exit()
	for f: Array in _falling:
		var c: Color = f[3]
		draw_rect(Rect2(roundf(float(f[0])), roundf(float(f[1])), 1, 1), c)
	if has_farmer:
		_draw_farmer()
	_draw_buttons()


## morrinhos ao fundo
func _draw_hills() -> void:
	var far := Color("a5d6a7")
	for x in range(0, W):
		var hgt := 4.0 + sin(x * 0.11) * 2.0 + sin(x * 0.29 + 1.0) * 1.0
		draw_rect(Rect2(x, GROUND - hgt, 1, hgt), far)


func _draw_slot(i: int) -> void:
	var r := slot_rect(i)
	var cx := roundf(tree_x(i))
	if i == hover_slot:
		draw_rect(Rect2(r.position.x + 1, GROUND + 1, r.size.x - 2, H - GROUND - 3), Color(1, 1, 0.6, 0.35))
	if i >= Game.trees.size():
		# cova vazia com um "+"
		draw_rect(Rect2(cx - 3, GROUND + 2, 7, 2), Color("8b5a2b"))
		draw_rect(Rect2(cx - 1, GROUND - 2, 3, 1), Color(1, 1, 1, 0.6))
		draw_rect(Rect2(cx, GROUND - 3, 1, 3), Color(1, 1, 1, 0.6))
		return
	var kind := str(Game.trees[i]["kind"])
	var stock := Game.tree_stock(i)
	# flores na segunda metade do ciclo, antes das frutas
	var flowering := false
	if Game.tree_is_adult(i) and stock == 0:
		var cycle: float = float(GameData.tree(kind)["cycle"])
		flowering = Game.tree_time_left(i) < cycle * 0.4
	# sombra no chão
	draw_rect(Rect2(cx - 6, GROUND + 3, 13, 1), Color(0, 0, 0, 0.15))
	PixelArt.draw_tree(self, Vector2(cx, GROUND + 3), kind, Game.tree_growth(i), stock, flowering, anim_time + i)
	if stock > 0 and fmod(anim_time + i * 0.4, 1.4) < 0.25:
		draw_rect(Rect2(cx + 7, GROUND - 16, 1, 1), Color.WHITE)


func _draw_exit() -> void:
	var e := EXIT
	var wood := Color("a1887f")
	var dark := Color("795548")
	draw_rect(Rect2(e.position.x, e.position.y + 2, 1, e.size.y - 2), dark)
	draw_rect(Rect2(e.end.x - 1, e.position.y + 2, 1, e.size.y - 2), dark)
	draw_rect(Rect2(e.position.x, e.position.y + 4, e.size.x, 1), wood)
	draw_rect(Rect2(e.position.x, e.position.y + 7, e.size.x, 1), wood)
	# seta para a direita: volta ao cercado
	var c := Color("ffd54f") if hover_exit else Color(1, 1, 1, 0.8)
	draw_rect(Rect2(e.position.x + 1, e.position.y - 1, 2, 1), c)
	draw_rect(Rect2(e.position.x + 3, e.position.y - 2, 1, 3), c)


func _draw_farmer() -> void:
	var walking := absf(farmer_target - farmer_x) > 0.01 and farmer_working <= 0.0
	var frame := PixelArt.FARMER_B if walking and fmod(anim_time, 0.3) < 0.15 else PixelArt.FARMER_A
	var bob := -1.0 if farmer_working > 0.0 and fmod(farmer_working, 0.2) < 0.1 else 0.0
	PixelArt.draw_sprite(self, frame, Vector2(roundf(farmer_x), GROUND + 3 + bob), not farmer_right)


func _draw_buttons() -> void:
	var bg := Color(0.2, 0.15, 0.1, 0.75)
	draw_rect(BTN_CLOSE, bg)
	if not web:
		PixelArt.draw_grip(self, BTN_GRIP)
	var w := Color.WHITE
	PixelArt.draw_pin(self, BTN_PIN, pinned)
	var q := BTN_CLOSE.position
	for k in 3:
		draw_rect(Rect2(q.x + 2 + k, q.y + 2 + k, 1, 1), w)
		draw_rect(Rect2(q.x + 4 - k, q.y + 2 + k, 1, 1), w)
