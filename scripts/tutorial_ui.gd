class_name TutorialUI
extends PanelContainer
## Caixa do tutorial: texto do passo, "Pular" e "Próximo".
## Os passos avançam sozinhos quando o jogador faz a ação pedida ("wait"),
## ou pelo botão Próximo. "highlight" diz o que piscar na faixa.

signal next_pressed
signal skip_pressed

const STEPS := [
	{"text": "Bem-vindo ao Harvest Taskbar! Sua fazendinha mora aqui no canto da tela, sempre por cima das outras janelas.", "wait": "", "highlight": ""},
	{"text": "Clique num canteiro vazio (piscando) para plantar. O fazendeiro vai até lá.", "wait": "plant", "highlight": "plots"},
	{"text": "Clique de novo no canteiro com a muda para regar. Regar corta parte do tempo que falta.", "wait": "water", "highlight": "plots"},
	{"text": "As plantas crescem pelo relógio, até com o jogo fechado. Quando o fruto aparecer e brilhar, clique para colher.", "wait": "", "highlight": "plots"},
	{"text": "Clique no lago para pescar. Quando surgir o ! clique, e depois clique de novo com o marcador no verde.", "wait": "fish", "highlight": "pond"},
	{"text": "A seta abre o painel: venda na Mochila, compre sementes e melhorias na Loja. Abra agora.", "wait": "panel", "highlight": "toggle"},
	{"text": "Segure e arraste os pontinhos para levar o jogo para onde quiser. Cercado e cozinha também têm pontinhos.", "wait": "drag", "highlight": "grip"},
	{"text": "O botão _ recolhe tudo num solzinho, e o jogo continua rodando. Teste agora e clique no sol para voltar.", "wait": "sun", "highlight": "min"},
	{"text": "Mais tarde compre o cercado e a cozinha na Loja. A porteira leva aos animais e a casinha, à cozinha.", "wait": "", "highlight": "places"},
	{"text": "Pronto! Dá para rever este tutorial nas Opções. Boa colheita!", "wait": "", "highlight": ""},
]

## boas-vindas da versão de navegador (lá não há canto da tela nem janelas por cima)
const WEB_WELCOME := "Bem-vindo ao Harvest Taskbar! Sua fazendinha fica aqui embaixo. Deixe a aba aberta ou volte quando quiser: as plantas crescem mesmo com ela fechada."

## versão de navegador: troca o texto de boas-vindas
var web := false
var _text := Label.new()
var _counter := Label.new()
var _next := Button.new()


func _ready() -> void:
	var th := Theme.new()
	th.default_font_size = 12
	theme = th
	var box := StyleBoxFlat.new()
	box.bg_color = Color("fff8e1")
	box.border_color = Color("f9a825")
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(8)
	add_theme_stylebox_override("panel", box)
	var root := VBoxContainer.new()
	add_child(root)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_color_override("font_color", Color("3e2a1c"))
	root.add_child(_text)
	var row := HBoxContainer.new()
	root.add_child(row)
	_counter.add_theme_color_override("font_color", Color("8d6e63"))
	_counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_counter)
	var skip := Button.new()
	skip.text = "Pular tutorial"
	skip.focus_mode = Control.FOCUS_NONE
	skip.pressed.connect(func() -> void: skip_pressed.emit())
	row.add_child(skip)
	_next.focus_mode = Control.FOCUS_NONE
	_next.pressed.connect(func() -> void: next_pressed.emit())
	row.add_child(_next)


static func step(i: int) -> Dictionary:
	var d: Dictionary = STEPS[i]
	return d


func show_step(i: int) -> void:
	var s := step(i)
	_text.text = tr(WEB_WELCOME) if web and i == 0 else tr(str(s["text"]))
	_counter.text = tr("Tutorial %d de %d") % [i + 1, STEPS.size()]
	var last := i == STEPS.size() - 1
	_next.text = tr("Concluir") if last else (tr("Próximo") if str(s["wait"]) == "" else tr("Pular passo"))
