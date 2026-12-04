class_name PetView
extends Node2D
## Cercado de animais: desenhado numa janela própria, à esquerda da faixa principal.
## 96x32 pixels lógicos; acima de PANEL_TOP é transparente e o clique atravessa.

signal close_requested
signal pin_toggled
signal drag_requested
## o fazendeiro passou pela porteira da esquerda (pomar)
signal enter_orchard

const W := 96
const H := 32
const RIVER_H := StripView.RIVER_H
const TOTAL_H := H + RIVER_H
const PANEL_TOP := 6
const GROUND := 24
const SLOT_X0 := 4
const SLOT_W := 20
const BTN_GRIP := Rect2(69, 7, 7, 7)
const BTN_PIN := Rect2(78, 7, 7, 7)
const BTN_CLOSE := Rect2(87, 7, 7, 7)
const ENTRY_X := 92.0
## porteira da esquerda, para o pomar (só aparece depois de comprar o pomar)
const ORCHARD_GATE := Rect2(0, 14, 4, 15)
## balão com uma árvore em cima da porteira: avisa que o pomar fica para a esquerda
const ORCHARD_BUBBLE := Rect2(1, 7, 15, 9)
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
var hover_orchard := false

var _panel_box := StyleBoxFlat.new()
var _grass_box := StyleBoxFlat.new()


func _ready() -> void:
	_panel_box.bg_color = Color(0.62, 0.84, 0.98, 0.92)
	_panel_box.set_corner_radius_all(3)
	_grass_box.bg_color = Color("6abe30")
	var river := RiverView.new()
	add_child(river)
	# os animais pisam mais embaixo na grama que o fazendeiro da faixa
	river.setup(W, RIVER_H, H, GROUND + 4)


func farmer_enter() -> void:
	has_farmer = true
	farmer_x = ENTRY_X
	_walk(78.0, Callable())


## Volta do pomar: entra pela porteira da esquerda.
func farmer_enter_from_left() -> void:
	has_farmer = true
	farmer_x = 4.0
	_walk(14.0, Callable())


func farmer_leave() -> void:
	has_farmer = false
	_farmer_action = Callable()


func slot_rect(i: int) -> Rect2:
	return Rect2(SLOT_X0 + i * SLOT_W, PANEL_TOP + 8, SLOT_W, H - PANEL_TOP - 8)


func slot_at(p: Vector2) -> int:
	for i in GameData.PET_SLOTS:
		if slot_rect(i).has_point(p):
			return i
	return -1


## posição atual do animal (passeia dentro da sua baia)
func animal_x(i: int) -> float:
	var r := slot_rect(i)
	return r.get_center().x + sin(anim_time * 0.5 + i * 1.7) * 4.0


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
	var m := get_local_mouse_position()
	hover_orchard = Game.orchard_unlocked and (ORCHARD_GATE.grow(1).has_point(m) or ORCHARD_BUBBLE.grow(1).has_point(m))
	hover_slot = -1 if hover_orchard else slot_at(m)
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
	if Game.orchard_unlocked and (ORCHARD_GATE.grow(1).has_point(p) or ORCHARD_BUBBLE.grow(1).has_point(p)):
		if has_farmer:
			_walk(4.0, func() -> void: enter_orchard.emit())
		else:
			enter_orchard.emit()
		return
	var i := slot_at(p)
	if i < 0:
		if has_farmer:
			_walk(p.x, Callable())
		return
	if i >= Game.animals.size():
		Game.toast.emit(tr("Baia vazia: compre animais na Loja"))
		return
	if has_farmer:
		var ax := animal_x(i)
		_walk(ax + (-9.0 if farmer_x < ax else 9.0), func() -> void: _use_animal(i))
	else:
		_use_animal(i)


func _use_animal(i: int) -> void:
	if i >= Game.animals.size():
		return
	if has_farmer:
		farmer_right = animal_x(i) > farmer_x
		farmer_working = 0.45
	if not Game.collect(i):
		Game.toast.emit(Game.animal_status(i))


# ---------------------------------------------------------------- desenho

func _draw() -> void:
	draw_style_box(_panel_box, Rect2(0, PANEL_TOP, W, H - PANEL_TOP))
	draw_style_box(_grass_box, Rect2(0, GROUND, W, H - GROUND))
	for x in range(1, W - 1, 3):
		draw_rect(Rect2(x, GROUND, 1, 1), Color("8fd14f"))
	_draw_fence()
	if Game.orchard_unlocked:
		_draw_orchard_gate()
	for i in GameData.PET_SLOTS:
		_draw_slot(i)
	if has_farmer:
		_draw_farmer()
	_draw_buttons()


func _draw_fence() -> void:
	var wood := Color("a1887f")
	var dark := Color("795548")
	draw_rect(Rect2(1, 17, W - 2, 1), wood)
	draw_rect(Rect2(1, 20, W - 2, 1), wood)
	for i in GameData.PET_SLOTS + 1:
		var x := SLOT_X0 + i * SLOT_W - 1
		draw_rect(Rect2(x, 15, 1, GROUND - 15 + 3), dark)
		draw_rect(Rect2(x, 15, 1, 1), wood)


func _draw_orchard_gate() -> void:
	var g := ORCHARD_GATE
	# portão aberto e uma seta para a esquerda: o pomar fica do outro lado
	draw_rect(Rect2(g.position.x, 17, 1, GROUND - 14), Color("795548"))
	draw_rect(Rect2(g.position.x + 1, 17, 2, 1), Color("a1887f"))
	draw_rect(Rect2(g.position.x + 1, 20, 2, 1), Color("a1887f"))
	_draw_orchard_bubble()


## Balão de fala com uma macieira dentro e uma seta para a esquerda, pulando de leve.
## Fica dentro do painel (y >= PANEL_TOP) para não cair na área transparente.
func _draw_orchard_bubble() -> void:
	var b := ORCHARD_BUBBLE
	var bob := 0.0 if fmod(anim_time, 1.6) < 1.1 else -1.0
	var x := b.position.x
	var y := b.position.y + bob
	var fill := Color("fffde7") if hover_orchard else Color.WHITE
	var line := Color("ffb300") if hover_orchard else Color("5d4037")
	# contorno com cantos arredondados
	draw_rect(Rect2(x + 1, y, b.size.x - 2, 1), line)
	draw_rect(Rect2(x + 1, y + b.size.y - 1, b.size.x - 2, 1), line)
	draw_rect(Rect2(x, y + 1, 1, b.size.y - 2), line)
	draw_rect(Rect2(x + b.size.x - 1, y + 1, 1, b.size.y - 2), line)
	draw_rect(Rect2(x + 1, y + 1, b.size.x - 2, b.size.y - 2), fill)
	# rabinho apontando para a porteira
	draw_rect(Rect2(x + 2, y + b.size.y - 1, 2, 1), fill)
	draw_rect(Rect2(x + 1, y + b.size.y, 2, 1), line)
	draw_rect(Rect2(x + 2, y + b.size.y - 1, 1, 1), fill)
	draw_rect(Rect2(x + 1, y + b.size.y - 1, 1, 1), line)
	draw_rect(Rect2(x + 4, y + b.size.y - 1, 1, 1), line)
	# seta "<" e a árvore
	var arrow := Color("ffb300") if hover_orchard else Color("8d6e63")
	draw_rect(Rect2(x + 2, y + 4, 1, 1), arrow)
	draw_rect(Rect2(x + 3, y + 3, 1, 3), arrow)
	draw_rect(Rect2(x + 4, y + 2, 1, 5), arrow)
	PixelArt.draw_tree(self, Vector2(x + 10, y + b.size.y - 1), "macieira", 1.0, 3, false, 0.0, true)


func _draw_slot(i: int) -> void:
	var r := slot_rect(i)
	if i == hover_slot:
		draw_rect(Rect2(r.position.x + 1, GROUND + 1, r.size.x - 2, H - GROUND - 3), Color(1, 1, 0.6, 0.35))
	if i >= Game.animals.size():
		var c := Vector2(r.get_center().x, GROUND + 3)
		draw_rect(Rect2(c.x - 1, c.y, 3, 1), Color(1, 1, 1, 0.6))
		draw_rect(Rect2(c.x, c.y - 1, 1, 3), Color(1, 1, 1, 0.6))
		return
	var kind := str(Game.animals[i]["kind"])
	var adult := Game.animal_is_adult(i)
	var x := animal_x(i)
	var going_right := cos(anim_time * 0.5 + i * 1.7) > 0.0
	var hop := -1.0 if fmod(anim_time * 2.0 + i * 0.37, 2.0) < 0.15 else 0.0
	var rows := PixelArt.animal_rows(kind, adult)
	PixelArt.draw_sprite(self, rows, Vector2(roundf(x), GROUND + 5 + hop), not going_right)
	if Game.animal_ready(i):
		var bob := 0.0 if fmod(anim_time, 1.0) < 0.5 else -1.0
		var top := GROUND + 5 - rows.size() - 8 + bob
		var bx := roundf(x) - 3
		draw_rect(Rect2(bx, top, 7, 6), Color.WHITE)
		draw_rect(Rect2(bx + 3, top + 6, 1, 1), Color.WHITE)
		var product := str(GameData.animal(kind)["product"])
		PixelArt.draw_product(self, Vector2(bx + 2, top + 1), product)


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
