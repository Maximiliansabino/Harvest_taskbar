class_name SunView
extends Node2D
## Jogo recolhido: um solzinho. Clique para voltar; arraste para mudar o jogo de lugar.
## Um pontinho vermelho avisa quando há planta ou produto de animal pronto.

signal restore_requested
signal drag_requested

const SIZE := 16
const DRAG_THRESHOLD := 4.0

var anim_time: float = 0.0
var _pressed := false
var _dragged := false
var _press_pos := Vector2.ZERO
var _ready_check: float = 0.0
var _has_ready := false


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	anim_time += delta
	_ready_check -= delta
	if _ready_check <= 0.0:
		_ready_check = 1.0
		_has_ready = Game.anything_ready()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			_pressed = true
			_dragged = false
			_press_pos = mb.position
		elif _pressed:
			_pressed = false
			if not _dragged:
				restore_requested.emit()
		get_viewport().set_input_as_handled()
		return
	var mm := event as InputEventMouseMotion
	if mm != null and _pressed and not _dragged and mm.position.distance_to(_press_pos) > DRAG_THRESHOLD:
		_dragged = true
		_pressed = false
		drag_requested.emit()


func _draw() -> void:
	var c := Vector2(8, 8)
	var ray := Color("ffb300")
	var body := Color("ffd54f")
	# raios alternando entre retos e diagonais
	var straight := fmod(anim_time, 1.2) < 0.6
	for k in 8:
		var ang := k * PI / 4.0
		var is_straight := k % 2 == 0
		var length := 2 if is_straight == straight else 1
		for d in length:
			var p := c + Vector2(cos(ang), sin(ang)) * (6.0 + d)
			draw_rect(Rect2(floorf(p.x), floorf(p.y), 1, 1), ray)
	# corpo redondo em linhas
	var widths := [4, 6, 8, 8, 8, 8, 6, 4]
	for row in widths.size():
		var w: int = widths[row]
		draw_rect(Rect2(c.x - w / 2.0, c.y - 4 + row, w, 1), body)
	draw_rect(Rect2(c.x - 3, c.y - 3, 2, 1), Color("fff59d"))
	# carinha
	draw_rect(Rect2(c.x - 2, c.y - 1, 1, 1), Color("5d4037"))
	draw_rect(Rect2(c.x + 1, c.y - 1, 1, 1), Color("5d4037"))
	draw_rect(Rect2(c.x - 1, c.y + 2, 2, 1), Color("5d4037"))
	if _has_ready and fmod(anim_time, 1.0) < 0.7:
		draw_rect(Rect2(12, 1, 3, 3), Color("e53935"))
		draw_rect(Rect2(13, 1, 1, 1), Color("ff8a80"))
