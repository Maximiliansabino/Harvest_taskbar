class_name ItemIcon
extends Control
## Ícone em pixel art para as listas do painel (Mochila, Loja, Oficina): mostra o que o
## jogador está comprando ou vendendo. Desenha numa caixa de 10x8 pixels lógicos.

const BOX := Vector2(10, 8)
const ICON_SCALE := 3.0

var id := ""
## "item", "seed", "animal", "tree" ou "upgrade" (ver PixelArt.draw_icon)
var kind := "item"


static func make(item_id: String, icon_kind: String = "item") -> ItemIcon:
	var ic := ItemIcon.new()
	ic.id = item_id
	ic.kind = icon_kind
	ic.custom_minimum_size = BOX * ICON_SCALE
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return ic


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(ICON_SCALE, ICON_SCALE))
	PixelArt.draw_icon(self, id, kind)
