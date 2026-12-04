class_name RiverView
extends ColorRect
## Rio que passa embaixo da faixa (e do cercado) refletindo a cena acima, de cabeça para baixo.
## Fica como filho de um Node2D ampliado por `scale`; o reflexo é feito no shader.

const SHADER := preload("res://shaders/river_reflection.gdshader")

var _mat := ShaderMaterial.new()
var _scale := 0.0


## width/height: tamanho do rio em pixels lógicos; top: y do topo do rio;
## mirror_y: linha refletida (normalmente onde pisam os personagens).
func setup(width: float, height: float, top: float, mirror_y: float) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	position = Vector2(0, top)
	size = Vector2(width, height)
	_mat.shader = SHADER
	_mat.set_shader_parameter("river_size", Vector2(width, height))
	_mat.set_shader_parameter("mirror_gap", top - mirror_y)
	material = _mat


func _process(_delta: float) -> void:
	# o shader trabalha em pixels de tela: acompanha a escala real (PIXEL)
	var s := get_global_transform_with_canvas().get_scale().y
	if not is_equal_approx(s, _scale):
		_scale = s
		_mat.set_shader_parameter("pixel_scale", s)
