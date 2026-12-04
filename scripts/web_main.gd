extends Node
## Versão de navegador: tudo numa página só (o navegador não tem janelas soltas na tela).
## Embaixo, lado a lado: pomar | cercado | faixa (com o rio). A cozinha abre acima da faixa;
## o painel (Mochila, Loja...), o livro de receitas e o tutorial aparecem no alto da página.
## As cenas são as mesmas da versão de desktop, com `web = true` (sem pegador, sol e sair).
## O cenário se ajusta ao tamanho da aba em escala inteira, para o pixel art não borrar.

const PANEL_H := 240
const BOOK_H := 250
const TUTORIAL_H := 96
## área mínima no alto para painel, livro e tutorial (em pixels da tela)
const TOP_PX := 250
## o painel e o livro crescem até esta altura quando a aba tem espaço sobrando
const PANEL_MAX_H := 480
const GAP := 4
## posições em pixels lógicos dentro do cenário
const ORCHARD_POS := Vector2(0, 38)
const PETS_POS := Vector2(OrchardView.W + GAP, 38 + OrchardView.TOTAL_H - PetView.TOTAL_H)
const STRIP_POS := Vector2(OrchardView.W + GAP + PetView.W + GAP, 38 + OrchardView.TOTAL_H - StripView.TOTAL_H)
const KITCHEN_POS := Vector2(STRIP_POS.x + StripView.W - KitchenView.W, 0)
const WORLD_W := STRIP_POS.x + StripView.W
const WORLD_H := 38 + OrchardView.TOTAL_H
const SAVE_DELAY := 2.0
const TOAST_BASE := 3.5
const TOAST_PER_CHAR := 0.06
const TOAST_MAX := 7.0
const TOAST_MIN_QUEUED := 2.8
const TOAST_QUEUE_MAX := 6
const SKIPPED_TUTORIAL_WAITS := ["drag", "sun"]

var world := Node2D.new()
var strip := StripView.new()
var pets := PetView.new()
var orchard := OrchardView.new()
var kitchen := KitchenView.new()
var ui := Control.new()
var panel := PanelUI.new()
var book := RecipeBookUI.new()
var tutorial := TutorialUI.new()
var coins_label := Label.new()
var toast_label := Label.new()
var kitchen_hint := Label.new()
var expanded := false
var scale_px := 3

var _tutorial_done := false
var _tut_step := -1
var _save_left := 0.0
var _toast_left := 0.0
var _toast_shown := 0.0
var _toast_queue: Array[String] = []


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("23301f"))
	add_child(world)
	for v: Node2D in [orchard, pets, strip, kitchen]:
		v.set("web", true)
		world.add_child(v)
	pets.visible = false
	orchard.visible = false
	kitchen.visible = false
	add_child(ui)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for l: Label in [coins_label, toast_label, kitchen_hint]:
		_style_label(l)
		ui.add_child(l)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.clip_text = true
	kitchen_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kitchen_hint.clip_text = true
	kitchen_hint.add_theme_font_size_override("font_size", 11)
	tutorial.web = true
	panel.web = true
	for c: Control in [panel, book, tutorial]:
		c.visible = false
		ui.add_child(c)

	strip.toggle_requested.connect(toggle)
	strip.enter_pets.connect(func() -> void: open_pets(true))
	strip.enter_kitchen.connect(func() -> void: open_kitchen(true))
	strip.farmer_returned.connect(_on_farmer_returned)
	panel.close_requested.connect(toggle)
	panel.tutorial_requested.connect(start_tutorial)
	panel.language_changed.connect(set_language)
	pets.close_requested.connect(close_pets)
	pets.pin_toggled.connect(_on_pets_pin)
	pets.enter_orchard.connect(_on_enter_orchard)
	orchard.close_requested.connect(close_orchard)
	orchard.pin_toggled.connect(_on_orchard_pin)
	orchard.exit_requested.connect(_on_orchard_exit)
	kitchen.close_requested.connect(close_kitchen)
	kitchen.pin_toggled.connect(_on_kitchen_pin)
	kitchen.book_requested.connect(toggle_book)
	kitchen.hint_changed.connect(func(t: String) -> void: kitchen_hint.text = t)
	book.close_requested.connect(func() -> void: book.visible = false)
	tutorial.next_pressed.connect(_next_tutorial_step)
	tutorial.skip_pressed.connect(finish_tutorial)
	pets.pinned = Game.pets_pinned
	orchard.pinned = Game.orchard_pinned
	kitchen.pinned = Game.kitchen_pinned

	Game.changed.connect(_update_hud)
	Game.changed.connect(_close_locked_places)
	Game.changed.connect(func() -> void: _save_left = SAVE_DELAY)
	Game.toast.connect(show_toast)
	Game.acted.connect(_tutorial_event)
	get_viewport().size_changed.connect(_layout)
	_load_settings()
	_update_hud()
	if Game.pet_area_unlocked and Game.pets_pinned:
		open_pets(false)
	if Game.orchard_unlocked and Game.orchard_pinned:
		open_orchard(false)
	if Game.kitchen_unlocked and Game.kitchen_pinned:
		open_kitchen(false)
	_layout()
	if not _tutorial_done:
		start_tutorial()
	else:
		show_toast(tr("Clique nos canteiros ou no lago"))


func _style_label(lbl: Label) -> void:
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color("3e2a1c"))
	lbl.add_theme_constant_override("outline_size", 4)


# ---------------------------------------------------------------- layout

## Maior escala inteira que cabe na aba, e tudo centralizado na horizontal.
func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var s := int(floorf((view.x - 16.0) / WORLD_W))
	s = mini(s, int(floorf((view.y - TOP_PX - 16.0) / WORLD_H)))
	scale_px = clampi(s, 1, 4)
	var w := WORLD_W * scale_px
	var origin := Vector2(floorf((view.x - w) / 2.0), 0)
	var world_y := maxf(TOP_PX + 8.0, view.y - WORLD_H * scale_px - 8.0)
	world.position = Vector2(origin.x, world_y)
	world.scale = Vector2(scale_px, scale_px)
	orchard.position = ORCHARD_POS
	pets.position = PETS_POS
	strip.position = STRIP_POS
	kitchen.position = KITCHEN_POS
	var top_w := maxf(w, 480.0)
	var top_x := floorf((view.x - top_w) / 2.0)
	var panel_h := clampf(world_y - 12.0, PANEL_H, PANEL_MAX_H)
	var top_y := maxf(0.0, world_y - panel_h - 4.0)
	panel.position = Vector2(top_x, top_y)
	panel.size = Vector2(top_w, panel_h)
	book.position = Vector2(top_x, top_y)
	book.size = Vector2(top_w, maxf(BOOK_H, panel_h))
	tutorial.position = Vector2(top_x, world_y - TUTORIAL_H - 4.0)
	tutorial.size = Vector2(top_w, TUTORIAL_H)
	var sp := world.position + STRIP_POS * scale_px
	coins_label.position = sp + Vector2(9, StripView.PANEL_TOP) * scale_px - Vector2(0, 1)
	toast_label.position = sp + Vector2(26, StripView.PANEL_TOP) * scale_px - Vector2(0, 1)
	toast_label.size = Vector2((StripView.BTN_TOGGLE.position.x - 27) * scale_px, 20)
	var kp := world.position + KITCHEN_POS * scale_px
	kitchen_hint.position = kp + Vector2(26 * scale_px, 2)
	kitchen_hint.size = Vector2((KitchenView.BTN_PIN.position.x - 27) * scale_px, 20)
	var font := 13 if scale_px >= 3 else 10
	for l: Label in [coins_label, toast_label]:
		l.add_theme_font_size_override("font_size", font)
	_sync_titles()


func _sync_titles() -> void:
	kitchen_hint.visible = kitchen.visible


func _process(delta: float) -> void:
	_update_toast(delta)
	if _save_left > 0.0:
		_save_left -= delta
		if _save_left <= 0.0:
			Game.save_game()


func _notification(what: int) -> void:
	# aba escondida ou trocada: grava logo (fechar a aba não avisa o jogo)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		Game.save_game()
		_save_settings()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if book.visible:
			book.visible = false
		elif expanded:
			toggle()


func toggle() -> void:
	expanded = not expanded
	panel.visible = expanded
	strip.expanded = expanded
	if expanded:
		book.visible = false
		_tutorial_event("panel")


# ---------------------------------------------------------------- lugares

func open_pets(with_farmer: bool) -> void:
	pets.visible = true
	if with_farmer:
		pets.farmer_enter()
	_sync_titles()


func close_pets() -> void:
	if pets.has_farmer:
		pets.farmer_leave()
		strip.return_farmer()
	if orchard.has_farmer:
		strip.return_farmer()
	pets.visible = false
	_sync_titles()


func _on_pets_pin() -> void:
	Game.set_pets_pinned(not Game.pets_pinned)
	pets.pinned = Game.pets_pinned
	show_toast(tr("Cercado fixado na tela") if Game.pets_pinned else tr("Cercado fecha quando o fazendeiro sair"))
	if not Game.pets_pinned and not pets.has_farmer and not orchard.has_farmer:
		pets.visible = false
	_sync_titles()


func open_orchard(with_farmer: bool) -> void:
	orchard.visible = true
	if with_farmer:
		orchard.farmer_enter()
	_sync_titles()


func close_orchard() -> void:
	if orchard.has_farmer:
		orchard.farmer_leave()
		strip.return_farmer()
	orchard.visible = false
	_sync_titles()


func _on_enter_orchard() -> void:
	var with_farmer := pets.has_farmer
	if with_farmer:
		pets.farmer_leave()
	open_orchard(with_farmer)


func _on_orchard_exit() -> void:
	var had := orchard.has_farmer
	orchard.farmer_leave()
	if had:
		pets.visible = true
		pets.farmer_enter_from_left()
	if not Game.orchard_pinned or not had:
		orchard.visible = false
	_sync_titles()


func _on_orchard_pin() -> void:
	Game.set_orchard_pinned(not Game.orchard_pinned)
	orchard.pinned = Game.orchard_pinned
	show_toast(tr("Pomar fixado na tela") if Game.orchard_pinned else tr("Pomar fecha quando o fazendeiro sair"))
	if not Game.orchard_pinned and not orchard.has_farmer:
		orchard.visible = false
	_sync_titles()


func open_kitchen(with_farmer: bool) -> void:
	kitchen.visible = true
	if with_farmer:
		kitchen.farmer_enter()
	_sync_titles()


func close_kitchen() -> void:
	if strip.farmer_away and strip.away_place == "kitchen":
		strip.return_farmer()
	kitchen.farmer_leave()
	kitchen.visible = false
	book.visible = false
	_sync_titles()


func toggle_book() -> void:
	book.visible = not book.visible
	if book.visible and expanded:
		toggle()


func _on_kitchen_pin() -> void:
	Game.set_kitchen_pinned(not Game.kitchen_pinned)
	kitchen.pinned = Game.kitchen_pinned
	show_toast(tr("Cozinha fixada na tela") if Game.kitchen_pinned else tr("Cozinha fecha quando o fazendeiro sair"))
	var inside := strip.farmer_away and strip.away_place == "kitchen"
	if not Game.kitchen_pinned and not inside:
		kitchen.visible = false
		book.visible = false
	_sync_titles()


func _on_farmer_returned(place: String) -> void:
	if place == "pets":
		pets.farmer_leave()
		orchard.farmer_leave()
		if not Game.pets_pinned:
			pets.visible = false
		if not Game.orchard_pinned:
			orchard.visible = false
	elif place == "kitchen":
		kitchen.farmer_leave()
		if not Game.kitchen_pinned:
			kitchen.visible = false
			book.visible = false
	_sync_titles()


func _close_locked_places() -> void:
	if not Game.kitchen_unlocked and (kitchen.visible or strip.away_place == "kitchen"):
		close_kitchen()
	if not Game.orchard_unlocked and orchard.visible:
		close_orchard()
	if not Game.pet_area_unlocked and (pets.visible or strip.away_place == "pets"):
		close_pets()
		strip.return_farmer()


# ---------------------------------------------------------------- tutorial e opções

func start_tutorial() -> void:
	_tut_step = 0
	if expanded:
		toggle()
	_show_tutorial_step()
	tutorial.visible = true


func _show_tutorial_step() -> void:
	tutorial.show_step(_tut_step)
	strip.highlights = strip.tutorial_rects(str(TutorialUI.step(_tut_step)["highlight"]))


func _next_tutorial_step() -> void:
	if _tut_step < 0:
		return
	_tut_step += 1
	# passos de arrastar janela e de recolher no sol não existem no navegador
	while _tut_step < TutorialUI.STEPS.size() and str(TutorialUI.step(_tut_step)["wait"]) in SKIPPED_TUTORIAL_WAITS:
		_tut_step += 1
	if _tut_step >= TutorialUI.STEPS.size():
		finish_tutorial()
		return
	_show_tutorial_step()


func _tutorial_event(kind: String) -> void:
	if _tut_step < 0:
		return
	if str(TutorialUI.step(_tut_step)["wait"]) == kind:
		_next_tutorial_step()


func finish_tutorial() -> void:
	_tut_step = -1
	strip.highlights = []
	tutorial.visible = false
	_tutorial_done = true
	_save_settings()


func set_language(lang: String) -> void:
	I18n.set_language(lang)
	if _tut_step >= 0:
		tutorial.show_step(_tut_step)
	_toast_queue.clear()
	toast_label.text = ""
	_toast_left = 0.0
	Game.changed.emit()


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		_tutorial_done = bool(cfg.get_value("ui", "tutorial_done", false))


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	cfg.set_value("ui", "tutorial_done", _tutorial_done)
	cfg.save("user://settings.cfg")


# ---------------------------------------------------------------- avisos

func _update_hud() -> void:
	coins_label.text = str(Game.coins)


func show_toast(text: String) -> void:
	if toast_label.text == text and _toast_left > 0.0:
		_toast_left = maxf(_toast_left, _toast_duration(text))
		return
	if text in _toast_queue:
		return
	_toast_queue.append(text)
	while _toast_queue.size() > TOAST_QUEUE_MAX:
		_toast_queue.pop_front()
	if _toast_left <= 0.0:
		_next_toast()


func _toast_duration(text: String) -> float:
	return minf(TOAST_BASE + text.length() * TOAST_PER_CHAR, TOAST_MAX)


func _next_toast() -> void:
	if _toast_queue.is_empty():
		toast_label.text = ""
		_toast_left = 0.0
		return
	var text: String = _toast_queue.pop_front()
	toast_label.text = text
	var font := toast_label.get_theme_font("font")
	var size := 13 if scale_px >= 3 else 10
	var fits := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= toast_label.size.x
	toast_label.add_theme_font_size_override("font_size", size if fits else size - 2)
	_toast_left = _toast_duration(text)
	_toast_shown = 0.0


func _update_toast(delta: float) -> void:
	if _toast_left <= 0.0:
		return
	_toast_left -= delta
	_toast_shown += delta
	var queued_turn := not _toast_queue.is_empty() and _toast_shown >= TOAST_MIN_QUEUED
	if _toast_left <= 0.0 or queued_turn:
		_next_toast()
