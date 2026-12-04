class_name StripView
extends Node2D
## A faixa do jogo: 160x32 pixels lógicos, ampliados por `scale`.
## Acima de PANEL_TOP é transparente e o clique atravessa para a área de trabalho.

signal toggle_requested
signal quit_requested
signal minimize_requested
## segurou o pegador: a janela deve começar a ser arrastada
signal drag_requested
## o fazendeiro passou pela porteira e entrou no cercado
signal enter_pets
## o fazendeiro entrou na casinha (cozinha)
signal enter_kitchen
## o fazendeiro saiu do cercado ou da cozinha e voltou para a faixa ("pets" ou "kitchen")
signal farmer_returned(place: String)

const W := 160
const H := 32
## rio com reflexo embaixo da grama
const RIVER_H := 12
## altura total desenhada (cena + rio)
const TOTAL_H := H + RIVER_H
const PANEL_TOP := 6
const GROUND := 24
const PLOT_X0 := 13
const PLOT_W := 12
const PLOT_GAP := 2
const DOCK_X := 108
const POND_X := 116
const CAST_X := 140.0
const WALK_SPEED := 34.0
const BTN_GRIP := Rect2(123, 7, 7, 7)
const BTN_MIN := Rect2(132, 7, 7, 7)
const BTN_TOGGLE := Rect2(141, 7, 7, 7)
const BTN_QUIT := Rect2(150, 7, 7, 7)
const GATE := Rect2(1, 15, 10, 9)
const GATE_X := 6.0
const HOUSE := Rect2(97, 13, 10, 11)
const HOUSE_X := 102.0
## truque de teste: 5 cliques rápidos na moeda = +CHEAT_COINS (só em build de depuração / F5)
const COIN_AREA := Rect2(1, 7, 20, 7)
const CHEAT_CLICKS := 5
const CHEAT_WINDOW := 2.0
const CHEAT_COINS := 1000
const BAR := Rect2(114, 16, 40, 4)
## Acima de PANEL_TOP a janela é recortada (clique atravessa e nada aparece), exceto
## neste trecho acima do píer, onde surge o "!" da fisgada.
const BITE_NOTCH := Rect2(108, 1, 14, PANEL_TOP - 1)
const BITE_WINDOW := 1.1
const REEL_TIMEOUT := 6.0

enum State { IDLE, WALKING, WORKING, FISH_WAIT, FISH_BITE, FISH_REEL, FISH_RESULT }

var expanded := false
var state: State = State.IDLE
var char_x: float = 80.0
var facing_right := true
var target_x: float = 80.0
var pending_action: Callable = Callable()
var state_time: float = 0.0
var anim_time: float = 0.0
var idle_timer: float = 4.0
var wait_left: float = 0.0
var fish_id: String = ""
var zone_x: float = 0.0
var zone_w: float = 10.0
var marker_speed: float = 1.0
var hover_plot: int = -1
var hover_gate := false
## true enquanto o fazendeiro está no cercado ou na cozinha (some da faixa)
## versão de navegador: sem pegador, sem minimizar (sol) e sem sair
var web := false
var farmer_away := false
## onde ele está quando farmer_away: "pets" ou "kitchen"
var away_place := ""
var hover_house := false
## retângulos piscando (tutorial)
var highlights: Array[Rect2] = []
var _cheat_clicks := 0
var _cheat_left: float = 0.0
var rng := RandomNumberGenerator.new()

var _panel_box := StyleBoxFlat.new()
var _grass_box := StyleBoxFlat.new()


func _ready() -> void:
	rng.randomize()
	_panel_box.bg_color = Color(0.62, 0.84, 0.98, 0.92)
	_panel_box.set_corner_radius_all(3)
	_grass_box.bg_color = Color("6abe30")
	var river := RiverView.new()
	add_child(river)
	# reflete a partir dos pés do fazendeiro (GROUND)
	river.setup(W, RIVER_H, H, GROUND)
	Game.changed.connect(queue_redraw)


# ---------------------------------------------------------------- lógica

func _process(delta: float) -> void:
	anim_time += delta
	state_time += delta
	if _cheat_left > 0.0:
		_cheat_left -= delta
		if _cheat_left <= 0.0:
			_cheat_clicks = 0
	match state:
		State.IDLE:
			if not farmer_away:
				idle_timer -= delta
			if idle_timer <= 0.0 and not farmer_away:
				idle_timer = rng.randf_range(4.0, 9.0)
				go_to(rng.randf_range(50.0, 96.0), Callable())
		State.WALKING:
			var step := WALK_SPEED * delta
			if absf(target_x - char_x) <= step:
				char_x = target_x
				_set_state(State.IDLE)
				if pending_action.is_valid():
					var action := pending_action
					pending_action = Callable()
					action.call()
			else:
				char_x += step * signf(target_x - char_x)
		State.WORKING:
			if state_time >= 0.45:
				_set_state(State.IDLE)
		State.FISH_WAIT:
			wait_left -= delta
			if wait_left <= 0.0:
				fish_id = Game.roll_fish(rng)
				_set_state(State.FISH_BITE)
				Sound.play("bite")
		State.FISH_BITE:
			if state_time > BITE_WINDOW:
				Game.toast.emit(tr("Escapou... clique quando aparecer o !"))
				_set_state(State.IDLE)
		State.FISH_REEL:
			if state_time > REEL_TIMEOUT:
				Game.toast.emit(tr("A linha afrouxou e o peixe fugiu"))
				_set_state(State.IDLE)
		State.FISH_RESULT:
			if state_time > 1.4:
				_set_state(State.IDLE)
	var m := get_local_mouse_position()
	var inside := Rect2(0, PANEL_TOP, W, H - PANEL_TOP).has_point(m)
	hover_plot = plot_at(m) if inside else -1
	hover_gate = inside and GATE.grow(1).has_point(m)
	hover_house = inside and HOUSE.grow(1).has_point(m)
	queue_redraw()


## Áreas que o tutorial destaca.
func tutorial_rects(key: String) -> Array[Rect2]:
	var out: Array[Rect2] = []
	match key:
		"plots":
			for i in Game.plots_unlocked:
				out.append(plot_rect(i))
		"pond":
			out.append(Rect2(POND_X, GROUND + 1, W - POND_X - 3, H - GROUND - 3))
		"toggle":
			out.append(BTN_TOGGLE)
		"grip":
			out.append(BTN_GRIP)
		"min":
			out.append(BTN_MIN)
		"places":
			out.append(GATE)
			out.append(HOUSE)
	return out


func _set_state(s: State) -> void:
	state = s
	state_time = 0.0


func go_to(x: float, action: Callable) -> void:
	target_x = clampf(x, 5.0, float(DOCK_X + 6))
	if absf(target_x - char_x) > 0.5:
		facing_right = target_x > char_x
	pending_action = action
	_set_state(State.WALKING)


func is_fishing() -> bool:
	return state in [State.FISH_WAIT, State.FISH_BITE, State.FISH_REEL]


func marker_pos() -> float:
	var t := (sin(state_time * marker_speed * 2.6 - PI / 2.0) + 1.0) * 0.5
	return t * BAR.size.x


func plot_rect(i: int) -> Rect2:
	return Rect2(PLOT_X0 + i * (PLOT_W + PLOT_GAP), GROUND + 1, PLOT_W, 5)


func plot_at(p: Vector2) -> int:
	for i in Game.MAX_PLOTS:
		var r := plot_rect(i)
		# a área clicável inclui a planta acima do canteiro
		if Rect2(r.position.x, PANEL_TOP + 8, r.size.x, H - PANEL_TOP - 8).has_point(p):
			return i
	return -1


# ---------------------------------------------------------------- entrada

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
	if OS.is_debug_build() and COIN_AREA.has_point(p):
		_cheat_left = CHEAT_WINDOW
		_cheat_clicks += 1
		if _cheat_clicks >= CHEAT_CLICKS:
			_cheat_clicks = 0
			Game.add_coins(CHEAT_COINS)
		return
	if not web and BTN_GRIP.grow(1).has_point(p):
		drag_requested.emit()
		return
	if BTN_TOGGLE.grow(1).has_point(p):
		toggle_requested.emit()
		return
	if not web and BTN_QUIT.grow(1).has_point(p):
		quit_requested.emit()
		return
	if not web and BTN_MIN.grow(1).has_point(p):
		minimize_requested.emit()
		return
	var on_gate := GATE.grow(1).has_point(p)
	var on_house := HOUSE.grow(1).has_point(p)
	if farmer_away:
		if (on_gate and away_place == "pets") or (on_house and away_place == "kitchen"):
			return
		return_farmer()
	if on_gate:
		_click_gate()
		return
	if on_house:
		_click_house()
		return
	var on_pond := p.x >= DOCK_X
	match state:
		State.FISH_BITE:
			_start_reel()
			return
		State.FISH_REEL:
			_resolve_reel()
			return
		State.FISH_WAIT:
			if on_pond:
				Game.toast.emit(tr("Puxou cedo demais!"))
				_set_state(State.IDLE)
				return
		State.FISH_RESULT:
			return
	var plot := plot_at(p)
	if plot >= 0:
		var r := plot_rect(plot)
		go_to(r.get_center().x + (-7.0 if char_x < r.get_center().x else 7.0), func() -> void: _do_plot(plot))
	elif on_pond:
		go_to(DOCK_X + 6.0, _start_fishing)
	else:
		go_to(p.x, Callable())


func _click_gate() -> void:
	if not Game.pet_area_unlocked:
		Game.toast.emit(tr("Cercado fechado: compre na Loja (%d)") % GameData.PET_AREA_COST)
		return
	go_to(GATE_X, func() -> void: _go_inside("pets"))


func _click_house() -> void:
	if not Game.kitchen_unlocked:
		Game.toast.emit(tr("Cozinha fechada: compre na Loja (%d)") % GameData.KITCHEN_COST)
		return
	go_to(HOUSE_X, func() -> void: _go_inside("kitchen"))


func _go_inside(place: String) -> void:
	farmer_away = true
	away_place = place
	_set_state(State.IDLE)
	if place == "pets":
		enter_pets.emit()
	else:
		enter_kitchen.emit()


## O fazendeiro reaparece na porta de onde estava (cercado ou cozinha).
func return_farmer() -> void:
	if not farmer_away:
		return
	var place := away_place
	farmer_away = false
	away_place = ""
	char_x = GATE_X if place == "pets" else HOUSE_X
	facing_right = place == "pets"
	_set_state(State.IDLE)
	idle_timer = 3.0
	farmer_returned.emit(place)


func _do_plot(i: int) -> void:
	facing_right = plot_rect(i).get_center().x > char_x
	match Game.plot_state(i):
		"locked":
			var cost := Game.next_plot_cost()
			Game.toast.emit(tr("Canteiro bloqueado: compre na Loja (%d)") % cost)
			return
		"empty":
			Game.plant(i)
		"growing":
			Game.water(i)
		"ready":
			Game.harvest(i)
	_set_state(State.WORKING)


func _start_fishing() -> void:
	facing_right = true
	Sound.play("cast")
	wait_left = rng.randf_range(2.5, 7.0) * (1.0 - 0.08 * (Game.rod_level - 1))
	_set_state(State.FISH_WAIT)


func _start_reel() -> void:
	zone_w = Game.reel_zone_width()
	zone_x = rng.randf_range(0.0, BAR.size.x - zone_w)
	marker_speed = float(GameData.fish(fish_id)["speed"])
	_set_state(State.FISH_REEL)


func _resolve_reel() -> void:
	var m := marker_pos()
	if m >= zone_x - 0.5 and m <= zone_x + zone_w + 0.5:
		Game.add_fish(fish_id)
		_set_state(State.FISH_RESULT)
	else:
		Game.toast.emit(tr("Errou o tempo, o peixe fugiu"))
		Sound.play("miss")
		_set_state(State.IDLE)


# ---------------------------------------------------------------- desenho

func _draw() -> void:
	draw_style_box(_panel_box, Rect2(0, PANEL_TOP, W, H - PANEL_TOP))
	_draw_clouds()
	draw_style_box(_grass_box, Rect2(0, GROUND, W, H - GROUND))
	for x in range(1, W - 1, 3):
		draw_rect(Rect2(x, GROUND, 1, 1), Color("8fd14f"))
	PixelArt.draw_at(self, PixelArt.COIN, Vector2(3, PANEL_TOP + 2))
	for i in Game.MAX_PLOTS:
		_draw_plot(i)
	_draw_pond()
	_draw_gate()
	_draw_house()
	if not farmer_away:
		_draw_farmer()
	_draw_buttons()
	if state == State.FISH_REEL:
		_draw_reel_bar()
	if not highlights.is_empty() and fmod(anim_time, 0.8) < 0.55:
		for r in highlights:
			draw_rect(r.grow(1), Color("ffeb3b"), false, 1.0)


func _draw_gate() -> void:
	var wood := Color("a1887f")
	var dark := Color("6d4c41")
	var g := GATE
	draw_rect(Rect2(g.position.x, g.position.y, 1, g.size.y), dark)
	draw_rect(Rect2(g.end.x - 1, g.position.y, 1, g.size.y), dark)
	if Game.pet_area_unlocked:
		# porteira aberta para dentro quando o fazendeiro está no cercado
		var w := 3.0 if farmer_away and away_place == "pets" else g.size.x - 2
		draw_rect(Rect2(g.position.x + 1, g.position.y + 2, w, 1), wood)
		draw_rect(Rect2(g.position.x + 1, g.position.y + 5, w, 1), wood)
	else:
		for k in 3:
			draw_rect(Rect2(g.position.x + 1, g.position.y + 2 + k * 2, g.size.x - 2, 1), wood.darkened(0.3))
		draw_rect(Rect2(g.get_center().x - 1, g.position.y + 3, 3, 3), Color("ffca28"))
	if hover_gate:
		draw_rect(g.grow(1), Color(1, 1, 0.6, 0.9), false, 1.0)


func _draw_house() -> void:
	var h := HOUSE
	var wall := Color("f3e5c8") if Game.kitchen_unlocked else Color("bcaaa4")
	var roof := Color("c0392b") if Game.kitchen_unlocked else Color("8d6e63")
	# chaminé e fumaça
	draw_rect(Rect2(h.end.x - 3, h.position.y, 2, 3), Color("6d4c41"))
	if Game.kitchen_unlocked:
		for k in 2:
			var t := fmod(anim_time * 0.8 + k * 0.5, 1.0)
			draw_rect(Rect2(h.end.x - 3 + t * 2.0, h.position.y - 2 - t * 5.0, 2, 1), Color(1, 1, 1, 0.8 - t * 0.6))
	# telhado em degraus
	for k in 4:
		draw_rect(Rect2(h.position.x + 1 + k, h.position.y + 1 + k, h.size.x - 2 - k * 2, 1), roof)
	draw_rect(Rect2(h.position.x, h.position.y + 4, h.size.x, 1), roof.darkened(0.2))
	# parede e porta
	draw_rect(Rect2(h.position.x + 1, h.position.y + 5, h.size.x - 2, h.size.y - 5), wall)
	var door_open := farmer_away and away_place == "kitchen"
	draw_rect(Rect2(h.position.x + 4, h.end.y - 4, 2, 4), Color("3e2723") if door_open else Color("8d6e63"))
	draw_rect(Rect2(h.position.x + 2, h.position.y + 6, 1, 1), Color("4fc3f7"))
	draw_rect(Rect2(h.end.x - 3, h.position.y + 6, 1, 1), Color("4fc3f7"))
	if not Game.kitchen_unlocked:
		draw_rect(Rect2(h.position.x + 3, h.end.y - 3, 4, 1), Color("5d4037"))
		draw_rect(Rect2(h.get_center().x - 1, h.end.y - 6, 3, 2), Color("ffca28"))
	# prato pronto esperando no balcão da cozinha
	if Game.kitchen_unlocked and Game.stove_state() == "done" and fmod(anim_time, 1.0) < 0.7:
		PixelArt.draw_dish(self, Vector2(h.position.x + 1, h.position.y - 5), Game.cooking)
	if hover_house:
		draw_rect(h.grow(1), Color(1, 1, 0.6, 0.9), false, 1.0)


func _draw_clouds() -> void:
	for k in 3:
		var x := fmod(anim_time * (1.5 + k * 0.6) + k * 57.0, W + 24.0) - 12.0
		var y := PANEL_TOP + 3.0 + k % 2 * 3.0
		if x < 2 or x > W - 12:
			continue
		var c := Color(1, 1, 1, 0.85)
		draw_rect(Rect2(x, y, 8, 2), c)
		draw_rect(Rect2(x + 2, y - 1, 4, 1), c)


func _draw_plot(i: int) -> void:
	var r := plot_rect(i)
	var st := Game.plot_state(i)
	if st == "locked":
		draw_rect(r, Color(0.35, 0.25, 0.15, 0.35))
		var c := r.get_center()
		draw_rect(Rect2(c.x - 1, c.y - 1, 3, 1), Color(1, 1, 1, 0.7))
		draw_rect(Rect2(c.x, c.y - 2, 1, 3), Color(1, 1, 1, 0.7))
	else:
		var p: Dictionary = Game.plots[i]
		var soil := Color("5d3a1a") if bool(p["watered"]) else Color("8b5a2b")
		draw_rect(r, soil)
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1), soil.darkened(0.25))
		if st != "empty":
			_draw_crop(i, r)
	if i == hover_plot:
		draw_rect(r.grow(1), Color(1, 1, 0.6, 0.9), false, 1.0)


func _draw_crop(i: int, r: Rect2) -> void:
	var id: String = str(Game.plots[i]["crop"])
	var ready := Game.plot_state(i) == "ready"
	PixelArt.draw_crop(self, r, id, Game.plot_progress(i), ready, anim_time + i * 0.8)
	if ready:
		# brilho que passeia pelo canteiro: avisa que dá para colher
		var k := int(fmod(anim_time * 2.0 + i, 4.0))
		if k < 2:
			var sx := r.position.x + (2.0 if k == 0 else 9.0)
			var sy := r.position.y - 7.0 - k
			draw_rect(Rect2(sx, sy, 1, 1), Color.WHITE)
			draw_rect(Rect2(sx - 1, sy + 1, 3, 1), Color(1, 1, 0.8, 0.6))
			draw_rect(Rect2(sx, sy + 2, 1, 1), Color.WHITE)


func _draw_pond() -> void:
	# píer
	draw_rect(Rect2(DOCK_X, GROUND - 1, POND_X - DOCK_X + 6, 2), Color("a1887f"))
	for x in range(DOCK_X, POND_X + 6, 3):
		draw_rect(Rect2(x, GROUND - 1, 1, 2), Color("795548"))
	draw_rect(Rect2(DOCK_X + 1, GROUND + 1, 1, 4), Color("5d4037"))
	draw_rect(Rect2(POND_X + 4, GROUND + 1, 1, 5), Color("5d4037"))
	# água
	var water := Rect2(POND_X, GROUND + 1, W - POND_X - 3, H - GROUND - 3)
	draw_rect(water, Color("2f80c8"))
	draw_rect(Rect2(water.position.x, water.position.y, water.size.x, 1), Color("4fa3e0"))
	for k in 5:
		var wx := water.position.x + fmod(anim_time * 4.0 + k * 9.0, water.size.x - 3)
		draw_rect(Rect2(wx, water.position.y + 2 + k % 3, 3, 1), Color("8fd3ff"))


func _draw_farmer() -> void:
	var walking := state == State.WALKING
	var frame := PixelArt.FARMER_B if walking and fmod(anim_time, 0.3) < 0.15 else PixelArt.FARMER_A
	var bob := -1.0 if state == State.WORKING and fmod(state_time, 0.2) < 0.1 else 0.0
	var foot := Vector2(roundf(char_x), GROUND + bob)
	PixelArt.draw_sprite(self, frame, foot, not facing_right)
	if is_fishing() or state == State.FISH_RESULT:
		_draw_rod(foot)
	if state == State.FISH_BITE and fmod(state_time, 0.2) < 0.14:
		PixelArt.draw_at(self, PixelArt.BANG, Vector2(foot.x - 2, foot.y - 21))
	if state == State.FISH_RESULT:
		var t := clampf(state_time / 0.6, 0.0, 1.0)
		var fx := lerpf(CAST_X, foot.x - 3.0, t)
		# arco baixo o bastante para ficar dentro do painel (y >= PANEL_TOP)
		var fy := foot.y - 14.0 - sin(t * PI) * 3.0
		var color: Color = GameData.fish(fish_id)["color"]
		PixelArt.draw_fish(self, Vector2(fx, fy), color, true)


func _draw_rod(foot: Vector2) -> void:
	var hand := Vector2(foot.x + 4, foot.y - 6)
	var tip := Vector2(foot.x + 11, foot.y - 13)
	draw_line(hand, tip, Color("6d4c41"), 1.0)
	if state == State.FISH_RESULT:
		return
	var bobber := Vector2(CAST_X, GROUND + 2.0)
	if state == State.FISH_WAIT:
		bobber.y += 0.0 if fmod(anim_time, 1.0) < 0.5 else 1.0
	elif state == State.FISH_BITE:
		bobber.y += 2.0
	elif state == State.FISH_REEL:
		bobber.x += sin(state_time * 9.0)
	draw_line(tip, bobber, Color(1, 1, 1, 0.8), 1.0)
	draw_rect(Rect2(bobber.x, bobber.y - 1, 1, 1), Color.WHITE)
	draw_rect(Rect2(bobber.x, bobber.y, 1, 1), Color("e53935"))


func _draw_buttons() -> void:
	var bg := Color(0.2, 0.15, 0.1, 0.75)
	var w := Color.WHITE
	draw_rect(BTN_TOGGLE, bg)
	if not web:
		draw_rect(BTN_QUIT, bg)
		draw_rect(BTN_MIN, bg)
		PixelArt.draw_grip(self, BTN_GRIP)
		draw_rect(Rect2(BTN_MIN.position.x + 2, BTN_MIN.position.y + 4, 3, 1), Color.WHITE)
		var q := BTN_QUIT.position
		for k in 3:
			draw_rect(Rect2(q.x + 2 + k, q.y + 2 + k, 1, 1), w)
			draw_rect(Rect2(q.x + 4 - k, q.y + 2 + k, 1, 1), w)
	var t := BTN_TOGGLE.position
	# seta para cima quando recolhido, para baixo quando expandido
	for k in 3:
		var y := (t.y + 2 + k) if not expanded else (t.y + 4 - k)
		draw_rect(Rect2(t.x + 3 - k, y, 1 + k * 2, 1), w)


func _draw_reel_bar() -> void:
	draw_rect(BAR.grow(1), Color(0.1, 0.1, 0.1, 0.85))
	draw_rect(BAR, Color("5d4037"))
	draw_rect(Rect2(BAR.position.x + zone_x, BAR.position.y, zone_w, BAR.size.y), Color("66bb6a"))
	var mx := BAR.position.x + marker_pos()
	draw_rect(Rect2(mx - 0.5, BAR.position.y - 1, 1, BAR.size.y + 2), Color.WHITE)
