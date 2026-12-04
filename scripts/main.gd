extends Node
## Monta e posiciona as janelas do jogo:
## - faixa principal (por padrão no canto inferior direito, acima da barra de tarefas),
##   que expande para cima mostrando o painel;
## - cercado de animais (janela própria, à esquerda da faixa);
## - pomar (janela própria, à esquerda do cercado; o fazendeiro chega passando pelo cercado);
## - cozinha (janela própria, acima da faixa ou do painel);
## - tutorial (janela própria, acima de tudo);
## - modo sol: o jogo recolhido num solzinho que continua rodando.
## Tudo pode ser arrastado pelos pontinhos; as posições ficam em user://settings.cfg.

const PIXEL := 3
const PANEL_H := 240
const MARGIN_RIGHT := 8
const PETS_GAP := 4
const BOOK_SIZE := Vector2i(480, 250)
const TUTORIAL_SIZE := Vector2i(480, 96)
const STACK_GAP := 4
const SETTINGS_PATH := "user://settings.cfg"
const SETTINGS_SAVE_DELAY := 0.6
## Avisos ("+1 Ovo", "Conquista!"...): tempo na tela = base + por letra, até o máximo.
const TOAST_BASE := 3.5
const TOAST_PER_CHAR := 0.06
const TOAST_MAX := 7.0
## com outros avisos na fila, cada um fica pelo menos este tempo antes de dar a vez
const TOAST_MIN_QUEUED := 2.8
const TOAST_QUEUE_MAX := 6
const TOAST_FONT := 13
const TOAST_FONT_SMALL := 11

var strip := StripView.new()
var panel := PanelUI.new()
var hud := Control.new()
var coins_label := Label.new()
var toast_label := Label.new()
var sun := SunView.new()
var pet_window := Window.new()
var pets := PetView.new()
var orchard_window := Window.new()
var orchard := OrchardView.new()
var kitchen_window := Window.new()
var kitchen := KitchenView.new()
var kitchen_hint := Label.new()
var book_window := Window.new()
var book := RecipeBookUI.new()
var tutorial_window := Window.new()
var tutorial := TutorialUI.new()
var expanded := false
var sun_mode := false

var _strip_size := Vector2i(StripView.W * PIXEL, StripView.TOTAL_H * PIXEL)
var _pets_size := Vector2i(PetView.W * PIXEL, PetView.TOTAL_H * PIXEL)
var _orchard_size := Vector2i(OrchardView.W * PIXEL, OrchardView.TOTAL_H * PIXEL)
var _kitchen_size := Vector2i(KitchenView.W * PIXEL, KitchenView.H * PIXEL)
var _sun_size := Vector2i(SunView.SIZE * PIXEL, SunView.SIZE * PIXEL)

## canto inferior esquerdo da faixa, em coordenadas da tela: tudo se posiciona a partir dele
var _anchor := Vector2i.ZERO
var _custom_anchor := false
## posição do cercado / da cozinha relativa à âncora (só depois que o jogador arrasta)
var _pets_offset := Vector2i.ZERO
var _custom_pets := false
var _kitchen_offset := Vector2i.ZERO
var _custom_kitchen := false
var _orchard_offset := Vector2i.ZERO
var _custom_orchard := false
## onde cada janela deveria estar; diferença = o jogador arrastou
var _expected := {}
var _settings_save_left := 0.0
var _tutorial_done := false
var _tut_step := -1

var _pets_before_sun := false
var _orchard_before_sun := false
var _kitchen_before_sun := false

var _toast_left := 0.0
var _toast_shown := 0.0
var _toast_queue: Array[String] = []


func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_viewport().transparent_bg = true
	# Cercado, cozinha e tutorial precisam ser janelas próprias do sistema. Fica no código
	# porque o editor pode regravar o project.godot sem essa opção.
	get_viewport().gui_embed_subwindows = false
	add_child(panel)
	add_child(strip)
	add_child(hud)
	add_child(sun)
	strip.scale = Vector2(PIXEL, PIXEL)
	sun.scale = Vector2(PIXEL, PIXEL)
	sun.visible = false
	strip.toggle_requested.connect(toggle)
	strip.quit_requested.connect(quit_game)
	strip.minimize_requested.connect(minimize)
	strip.drag_requested.connect(func() -> void: get_window().start_drag())
	strip.enter_pets.connect(_on_enter_pets)
	strip.farmer_returned.connect(_on_farmer_returned)
	strip.enter_kitchen.connect(_on_enter_kitchen)
	sun.restore_requested.connect(restore)
	sun.drag_requested.connect(func() -> void: get_window().start_drag())
	panel.close_requested.connect(toggle)
	panel.tutorial_requested.connect(start_tutorial)
	panel.reset_layout_requested.connect(reset_layout)
	panel.language_changed.connect(set_language)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coins_label.position = Vector2(9 * PIXEL, StripView.PANEL_TOP * PIXEL - 1)
	# do lado do contador de moedas até antes dos botões
	toast_label.position = Vector2(26 * PIXEL, StripView.PANEL_TOP * PIXEL - 1)
	toast_label.size = Vector2(StripView.BTN_GRIP.position.x * PIXEL - 26 * PIXEL - 4, 20)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.clip_text = true
	for l in [coins_label, toast_label]:
		_style_label(l)
		hud.add_child(l)
	_setup_pet_window()
	_setup_orchard_window()
	_setup_kitchen_window()
	_setup_tutorial_window()
	Game.changed.connect(_update_hud)
	Game.changed.connect(_close_locked_places)
	Game.toast.connect(show_toast)
	Game.acted.connect(_tutorial_event)
	_update_hud()
	_load_settings()
	apply_layout()
	if Game.pet_area_unlocked and Game.pets_pinned:
		open_pets(false)
	if Game.orchard_unlocked and Game.orchard_pinned:
		open_orchard(false)
	if Game.kitchen_unlocked and Game.kitchen_pinned:
		open_kitchen(false)
	if not _tutorial_done:
		start_tutorial()
	else:
		show_toast(tr("Clique nos canteiros ou no lago"))
	if Game.save_blocked:
		show_toast(tr("Save de uma versão mais nova: nada será salvo. Abra a versão nova do jogo"))


func _style_label(lbl: Label) -> void:
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color("3e2a1c"))
	lbl.add_theme_constant_override("outline_size", 4)


func _setup_side_window(w: Window, title_text: String, size: Vector2i) -> void:
	w.title = title_text
	w.borderless = true
	w.transparent = true
	w.transparent_bg = true
	w.always_on_top = true
	w.unresizable = true
	w.size = size
	w.visible = false
	add_child(w)


func _setup_pet_window() -> void:
	_setup_side_window(pet_window, tr("Cercado"), _pets_size)
	pet_window.close_requested.connect(close_pets)
	pets.scale = Vector2(PIXEL, PIXEL)
	pet_window.add_child(pets)
	var title := Label.new()
	title.text = "Cercado"
	_style_label(title)
	title.position = Vector2(4 * PIXEL, PetView.PANEL_TOP * PIXEL - 1)
	pet_window.add_child(title)
	pets.close_requested.connect(close_pets)
	pets.pin_toggled.connect(_on_pin_toggled)
	pets.drag_requested.connect(func() -> void: pet_window.start_drag())
	pets.pinned = Game.pets_pinned
	pets.enter_orchard.connect(_on_enter_orchard)


func _setup_orchard_window() -> void:
	_setup_side_window(orchard_window, tr("Pomar"), _orchard_size)
	orchard_window.close_requested.connect(close_orchard)
	orchard.scale = Vector2(PIXEL, PIXEL)
	orchard_window.add_child(orchard)
	var title := Label.new()
	title.text = "Pomar"
	_style_label(title)
	title.position = Vector2(4 * PIXEL, OrchardView.PANEL_TOP * PIXEL - 1)
	orchard_window.add_child(title)
	orchard.close_requested.connect(close_orchard)
	orchard.pin_toggled.connect(_on_orchard_pin_toggled)
	orchard.drag_requested.connect(func() -> void: orchard_window.start_drag())
	orchard.exit_requested.connect(_on_orchard_exit)
	orchard.pinned = Game.orchard_pinned


func _setup_kitchen_window() -> void:
	_setup_side_window(kitchen_window, tr("Cozinha"), _kitchen_size)
	kitchen_window.close_requested.connect(close_kitchen)
	kitchen.scale = Vector2(PIXEL, PIXEL)
	kitchen_window.add_child(kitchen)
	var title := Label.new()
	title.text = "Cozinha"
	_style_label(title)
	title.position = Vector2(3 * PIXEL, 1)
	kitchen_window.add_child(title)
	# dica do que está sob o mouse, entre o título e os botões
	_style_label(kitchen_hint)
	kitchen_hint.add_theme_font_size_override("font_size", TOAST_FONT_SMALL)
	kitchen_hint.position = Vector2(26 * PIXEL, 2)
	kitchen_hint.size = Vector2((KitchenView.BTN_GRIP.position.x - 27) * PIXEL, 20)
	kitchen_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kitchen_hint.clip_text = true
	kitchen_window.add_child(kitchen_hint)
	kitchen.pinned = Game.kitchen_pinned
	kitchen.close_requested.connect(close_kitchen)
	kitchen.pin_toggled.connect(_on_kitchen_pin_toggled)
	kitchen.drag_requested.connect(func() -> void: kitchen_window.start_drag())
	kitchen.book_requested.connect(toggle_book)
	kitchen.hint_changed.connect(func(t: String) -> void: kitchen_hint.text = t)
	_setup_side_window(book_window, tr("Livro de receitas"), BOOK_SIZE)
	book_window.close_requested.connect(func() -> void: book_window.hide())
	book.size = Vector2(BOOK_SIZE)
	book_window.add_child(book)
	book.close_requested.connect(func() -> void: book_window.hide())


func _setup_tutorial_window() -> void:
	_setup_side_window(tutorial_window, tr("Tutorial"), TUTORIAL_SIZE)
	tutorial.size = Vector2(TUTORIAL_SIZE)
	tutorial_window.add_child(tutorial)
	tutorial.next_pressed.connect(_next_tutorial_step)
	tutorial.skip_pressed.connect(finish_tutorial)


func _process(delta: float) -> void:
	_update_toast(delta)
	_track_moves()
	if _settings_save_left > 0.0:
		_settings_save_left -= delta
		if _settings_save_left <= 0.0:
			_save_settings()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()


func _unhandled_input(event: InputEvent) -> void:
	if expanded and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		toggle()


func toggle() -> void:
	expanded = not expanded
	apply_layout()
	if expanded:
		_tutorial_event("panel")


# ---------------------------------------------------------------- sol (minimizar)

func minimize() -> void:
	# o jogo continua rodando; plantas e animais seguem o relógio de qualquer forma
	_pets_before_sun = pet_window.visible
	_orchard_before_sun = orchard_window.visible
	_kitchen_before_sun = kitchen_window.visible
	pet_window.hide()
	orchard_window.hide()
	kitchen_window.hide()
	book_window.hide()
	expanded = false
	sun_mode = true
	apply_layout()
	Game.save_game()


func restore() -> void:
	if not sun_mode:
		return
	sun_mode = false
	apply_layout()
	if _pets_before_sun:
		pet_window.show()
	if _orchard_before_sun:
		orchard_window.show()
	if _kitchen_before_sun:
		kitchen_window.show()
	_place_side_windows()
	_tutorial_event("sun")


# ---------------------------------------------------------------- posições

func _default_anchor() -> Vector2i:
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.get_primary_screen())
	return Vector2i(usable.end.x - _strip_size.x - MARGIN_RIGHT, usable.end.y)


func _default_pets_offset() -> Vector2i:
	return Vector2i(-_pets_size.x - PETS_GAP, -_pets_size.y)


## Área útil (sem barra de tarefas) da tela onde está o ponto.
func _usable_at(p: Vector2i) -> Rect2i:
	var screen := DisplayServer.get_screen_from_rect(Rect2(Vector2(p), Vector2.ONE))
	if screen < 0:
		screen = DisplayServer.get_primary_screen()
	return DisplayServer.screen_get_usable_rect(screen)


func _clamp_to_screen(pos: Vector2i, size: Vector2i) -> Vector2i:
	var usable := _usable_at(pos + size / 2)
	return Vector2i(
		clampi(pos.x, usable.position.x, maxi(usable.end.x - size.x, usable.position.x)),
		clampi(pos.y, usable.position.y, maxi(usable.end.y - size.y, usable.position.y)))


func _strip_window_size() -> Vector2i:
	return Vector2i(_strip_size.x, _strip_size.y + (PANEL_H if expanded else 0))


func apply_layout() -> void:
	if not _custom_anchor:
		_anchor = _default_anchor()
	# mantém a faixa inteira dentro de alguma tela (monitor removido, resolução mudou...)
	var strip_pos := _clamp_to_screen(_anchor - Vector2i(0, _strip_size.y), _strip_size)
	_anchor = strip_pos + Vector2i(0, _strip_size.y)
	var win := get_window()
	strip.visible = not sun_mode
	hud.visible = not sun_mode
	sun.visible = sun_mode
	panel.visible = expanded and not sun_mode
	if sun_mode:
		win.size = _sun_size
		# o sistema pode impor um tamanho mínimo de janela: usa o tamanho real e
		# encosta o sol no canto inferior direito; a sobra é transparente e deixa o clique passar
		var actual := win.size
		var off := actual - _sun_size
		sun.position = Vector2(off)
		win.position = _anchor + Vector2i(_strip_size.x - actual.x, -actual.y)
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array([
			Vector2(off.x, off.y), Vector2(actual.x, off.y), Vector2(actual.x, actual.y), Vector2(off.x, actual.y),
		]), win.get_window_id())
	else:
		var size := _strip_window_size()
		var top := size.y - _strip_size.y
		panel.position = Vector2.ZERO
		panel.size = Vector2(size.x, PANEL_H - 4)
		strip.position = Vector2(0, top)
		strip.expanded = expanded
		hud.position = Vector2(0, top)
		win.size = size
		win.position = _anchor - Vector2i(0, size.y)
		var poly := _rect_poly(0, size) if expanded else _strip_poly(size)
		DisplayServer.window_set_mouse_passthrough(poly, win.get_window_id())
	_expected["main"] = win.position
	_place_side_windows()


## Região que CAPTURA o mouse; fora dela o clique vai para o que estiver atrás.
func _rect_poly(y0: int, size: Vector2i) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0, y0), Vector2(size.x, y0), Vector2(size.x, size.y), Vector2(0, size.y),
	])


## Faixa recolhida: do topo do painel para baixo, mais o trecho acima do píer onde
## aparece o "!" da pesca. No Windows a área fora deste contorno também não é desenhada.
func _strip_poly(size: Vector2i) -> PackedVector2Array:
	var y0 := float(StripView.PANEL_TOP * PIXEL)
	var n := StripView.BITE_NOTCH
	var nx0 := n.position.x * PIXEL
	var nx1 := n.end.x * PIXEL
	var ny := n.position.y * PIXEL
	return PackedVector2Array([
		Vector2(0, y0), Vector2(nx0, y0), Vector2(nx0, ny), Vector2(nx1, ny), Vector2(nx1, y0),
		Vector2(size.x, y0), Vector2(size.x, size.y), Vector2(0, size.y),
	])


func _place_side_windows() -> void:
	_place_pets()
	_place_orchard()
	_place_kitchen()
	_place_tutorial()


func _place_pets() -> void:
	var off := _pets_offset if _custom_pets else _default_pets_offset()
	pet_window.position = _clamp_to_screen(_anchor + off, _pets_size)
	pet_window.mouse_passthrough_polygon = _rect_poly(PetView.PANEL_TOP * PIXEL, _pets_size)
	_expected["pets"] = pet_window.position


## Sem posição escolhida, o pomar fica colado à esquerda do cercado, alinhado embaixo.
func _place_orchard() -> void:
	var pos: Vector2i
	if _custom_orchard:
		pos = _anchor + _orchard_offset
	else:
		var pets_pos := _anchor + (_pets_offset if _custom_pets else _default_pets_offset())
		pos = pets_pos + Vector2i(-_orchard_size.x - PETS_GAP, _pets_size.y - _orchard_size.y)
	orchard_window.position = _clamp_to_screen(pos, _orchard_size)
	orchard_window.mouse_passthrough_polygon = _rect_poly(OrchardView.PANEL_TOP * PIXEL, _orchard_size)
	_expected["orchard"] = orchard_window.position


## Sem posição escolhida, a cozinha abre para cima: acima da faixa, ou do painel aberto.
func _place_kitchen() -> void:
	var pos: Vector2i
	if _custom_kitchen:
		pos = _anchor + _kitchen_offset
	else:
		pos = Vector2i(_anchor.x, _main_top() - _kitchen_size.y - STACK_GAP)
	kitchen_window.position = _clamp_to_screen(pos, _kitchen_size)
	_expected["kitchen"] = kitchen_window.position
	_place_book()


## O livro abre logo acima da cozinha.
func _place_book() -> void:
	var pos := kitchen_window.position - Vector2i(0, BOOK_SIZE.y + STACK_GAP)
	book_window.position = _clamp_to_screen(pos, BOOK_SIZE)


func _place_tutorial() -> void:
	var top := _main_top()
	if kitchen_window.visible and not _custom_kitchen:
		top = kitchen_window.position.y
	var pos := Vector2i(_anchor.x, top - TUTORIAL_SIZE.y - STACK_GAP)
	tutorial_window.position = _clamp_to_screen(pos, TUTORIAL_SIZE)


func _main_top() -> int:
	var win := get_window()
	return win.position.y


## Detecta janelas arrastadas pelo jogador e guarda a nova posição.
func _track_moves() -> void:
	var win := get_window()
	if win.position != _expected.get("main", win.position):
		if sun_mode:
			_anchor = win.position - Vector2i(_strip_size.x - win.size.x, -win.size.y)
		else:
			_anchor = win.position + Vector2i(0, win.size.y)
		_custom_anchor = true
		_expected["main"] = win.position
		_place_side_windows() # cercado, cozinha e tutorial acompanham
		_moved()
	if pet_window.visible and pet_window.position != _expected.get("pets", pet_window.position):
		_pets_offset = pet_window.position - _anchor
		_custom_pets = true
		_expected["pets"] = pet_window.position
		_place_orchard() # o pomar acompanha o cercado (se não foi arrastado à parte)
		_moved()
	if orchard_window.visible and orchard_window.position != _expected.get("orchard", orchard_window.position):
		_orchard_offset = orchard_window.position - _anchor
		_custom_orchard = true
		_expected["orchard"] = orchard_window.position
		_moved()
	if kitchen_window.visible and kitchen_window.position != _expected.get("kitchen", kitchen_window.position):
		_kitchen_offset = kitchen_window.position - _anchor
		_custom_kitchen = true
		_expected["kitchen"] = kitchen_window.position
		_place_book()
		_place_tutorial()
		_moved()


func _moved() -> void:
	_settings_save_left = SETTINGS_SAVE_DELAY
	_tutorial_event("drag")


func reset_layout() -> void:
	_custom_anchor = false
	_custom_pets = false
	_custom_orchard = false
	_custom_kitchen = false
	apply_layout()
	_save_settings()
	show_toast(tr("Janelas de volta ao canto"))


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	_tutorial_done = bool(cfg.get_value("ui", "tutorial_done", false))
	var a: Variant = _cfg_vec(cfg, "anchor")
	if a is Vector2i:
		_anchor = a
		_custom_anchor = true
	var po: Variant = _cfg_vec(cfg, "pets_offset")
	if po is Vector2i:
		_pets_offset = po
		_custom_pets = true
	var oo: Variant = _cfg_vec(cfg, "orchard_offset")
	if oo is Vector2i:
		_orchard_offset = oo
		_custom_orchard = true
	var ko: Variant = _cfg_vec(cfg, "kitchen_offset")
	if ko is Vector2i:
		_kitchen_offset = ko
		_custom_kitchen = true


## Vector2i salvo, ou null se a chave não existe (posição padrão).
func _cfg_vec(cfg: ConfigFile, key: String) -> Variant:
	if not cfg.has_section_key("ui", key):
		return null
	return cfg.get_value("ui", key)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ui", "tutorial_done", _tutorial_done)
	if _custom_anchor:
		cfg.set_value("ui", "anchor", _anchor)
	if _custom_pets:
		cfg.set_value("ui", "pets_offset", _pets_offset)
	if _custom_orchard:
		cfg.set_value("ui", "orchard_offset", _orchard_offset)
	if _custom_kitchen:
		cfg.set_value("ui", "kitchen_offset", _kitchen_offset)
	cfg.save(SETTINGS_PATH)


# ---------------------------------------------------------------- tutorial

func start_tutorial() -> void:
	_tut_step = 0
	if expanded:
		toggle()
	if sun_mode:
		restore()
	_show_tutorial_step()
	tutorial_window.show()
	_place_tutorial()


func _show_tutorial_step() -> void:
	tutorial.show_step(_tut_step)
	strip.highlights = strip.tutorial_rects(str(TutorialUI.step(_tut_step)["highlight"]))


func _next_tutorial_step() -> void:
	if _tut_step < 0:
		return
	_tut_step += 1
	if _tut_step >= TutorialUI.STEPS.size():
		finish_tutorial()
		return
	_show_tutorial_step()


## Avança quando o jogador faz o que o passo atual pede.
func _tutorial_event(kind: String) -> void:
	if _tut_step < 0:
		return
	if str(TutorialUI.step(_tut_step)["wait"]) == kind:
		_next_tutorial_step()


func finish_tutorial() -> void:
	_tut_step = -1
	strip.highlights = []
	tutorial_window.hide()
	_tutorial_done = true
	_save_settings()


# ---------------------------------------------------------------- cozinha

func open_kitchen(with_farmer: bool) -> void:
	_place_kitchen()
	kitchen_window.show()
	if with_farmer:
		kitchen.farmer_enter()
	_place_tutorial()


func close_kitchen() -> void:
	if strip.farmer_away and strip.away_place == "kitchen":
		strip.return_farmer()
	kitchen.farmer_leave()
	kitchen_window.hide()
	book_window.hide()
	_place_tutorial()


func _on_enter_kitchen() -> void:
	open_kitchen(true)


func toggle_book() -> void:
	if book_window.visible:
		book_window.hide()
		return
	_place_book()
	book_window.show()


func _on_kitchen_pin_toggled() -> void:
	Game.set_kitchen_pinned(not Game.kitchen_pinned)
	kitchen.pinned = Game.kitchen_pinned
	show_toast(tr("Cozinha fixada na tela") if Game.kitchen_pinned else tr("Cozinha fecha quando o fazendeiro sair"))
	var farmer_inside := strip.farmer_away and strip.away_place == "kitchen"
	if not Game.kitchen_pinned and not farmer_inside:
		kitchen_window.hide()
		book_window.hide()
	Game.save_game()


# ---------------------------------------------------------------- cercado

func open_pets(with_farmer: bool) -> void:
	_place_pets()
	pet_window.show()
	if with_farmer:
		pets.farmer_enter()


func close_pets() -> void:
	if pets.has_farmer:
		pets.farmer_leave()
		strip.return_farmer()
	if orchard.has_farmer:
		# fechar o cercado com o fazendeiro no pomar: ele volta para a faixa
		strip.return_farmer()
	pet_window.hide()


func _on_enter_pets() -> void:
	open_pets(true)


func _on_farmer_returned(place: String) -> void:
	if place == "pets":
		pets.farmer_leave()
		orchard.farmer_leave()
		if not Game.pets_pinned:
			pet_window.hide()
		if not Game.orchard_pinned:
			orchard_window.hide()
	elif place == "kitchen":
		kitchen.farmer_leave()
		if not Game.kitchen_pinned:
			kitchen_window.hide()
			book_window.hide()
			_place_tutorial()


func _on_pin_toggled() -> void:
	Game.set_pets_pinned(not Game.pets_pinned)
	pets.pinned = Game.pets_pinned
	show_toast(tr("Cercado fixado na tela") if Game.pets_pinned else tr("Cercado fecha quando o fazendeiro sair"))
	if not Game.pets_pinned and not pets.has_farmer:
		pet_window.hide()
	Game.save_game()


# ---------------------------------------------------------------- pomar

func open_orchard(with_farmer: bool) -> void:
	_place_orchard()
	orchard_window.show()
	if with_farmer:
		orchard.farmer_enter()


## Fecha o pomar; se o fazendeiro estava lá, ele volta para a faixa.
func close_orchard() -> void:
	if orchard.has_farmer:
		orchard.farmer_leave()
		strip.return_farmer()
	orchard_window.hide()


func _on_enter_orchard() -> void:
	var with_farmer := pets.has_farmer
	if with_farmer:
		pets.farmer_leave()
	open_orchard(with_farmer)


## Saiu pela porteira da direita: volta para o cercado.
func _on_orchard_exit() -> void:
	var had := orchard.has_farmer
	orchard.farmer_leave()
	if had:
		_place_pets()
		pet_window.show()
		pets.farmer_enter_from_left()
	if not Game.orchard_pinned or not had:
		orchard_window.hide()


func _on_orchard_pin_toggled() -> void:
	Game.set_orchard_pinned(not Game.orchard_pinned)
	orchard.pinned = Game.orchard_pinned
	show_toast(tr("Pomar fixado na tela") if Game.orchard_pinned else tr("Pomar fecha quando o fazendeiro sair"))
	if not Game.orchard_pinned and not orchard.has_farmer:
		orchard_window.hide()
	Game.save_game()


# ---------------------------------------------------------------- idioma

## Troca o idioma na hora: rótulos fixos se traduzem sozinhos; listas e textos montados
## em código são refeitos.
func set_language(lang: String) -> void:
	I18n.set_language(lang)
	pet_window.title = tr("Cercado")
	orchard_window.title = tr("Pomar")
	kitchen_window.title = tr("Cozinha")
	book_window.title = tr("Livro de receitas")
	tutorial_window.title = tr("Tutorial")
	if _tut_step >= 0:
		tutorial.show_step(_tut_step)
	_toast_queue.clear()
	toast_label.text = ""
	_toast_left = 0.0
	Game.changed.emit()


# ---------------------------------------------------------------- avisos

func _update_hud() -> void:
	coins_label.text = str(Game.coins)


## Depois de "Apagar progresso" cozinha e cercado voltam a ser trancados: fecha as janelas
## e traz o fazendeiro de volta para a faixa.
func _close_locked_places() -> void:
	if not Game.kitchen_unlocked and (kitchen_window.visible or strip.away_place == "kitchen"):
		close_kitchen()
	if not Game.orchard_unlocked and orchard_window.visible:
		close_orchard()
	if not Game.pet_area_unlocked and (pet_window.visible or strip.away_place == "pets"):
		close_pets()
		strip.return_farmer()


func show_toast(text: String) -> void:
	if toast_label.text == text and _toast_left > 0.0:
		_toast_left = maxf(_toast_left, _toast_duration(text)) # repetido: só estende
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
	# texto comprido: fonte menor para caber sem cortar
	var font := toast_label.get_theme_font("font")
	var fits := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TOAST_FONT).x <= toast_label.size.x
	toast_label.add_theme_font_size_override("font_size", TOAST_FONT if fits else TOAST_FONT_SMALL)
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


func quit_game() -> void:
	Game.save_game()
	_save_settings()
	get_tree().quit()
