extends Node2D
## Distant swimmers tread water around the dock. Their strokes never take them anywhere.
const SWIMMERS := [
	preload("res://assets/investigation/swimmer_0.png"),
	preload("res://assets/investigation/swimmer_1.png"),
	preload("res://assets/investigation/swimmer_2.png")
]
const STROKES := [0, 1, 2, 1]
const FIGURES := [
	Vector2i(32, 55), Vector2i(87, 28), Vector2i(140, 46), Vector2i(198, 31),
	Vector2i(256, 61), Vector2i(313, 37), Vector2i(364, 52), Vector2i(427, 25),
	Vector2i(475, 70), Vector2i(58, 117), Vector2i(114, 97), Vector2i(177, 119),
	Vector2i(224, 101), Vector2i(288, 119), Vector2i(347, 94), Vector2i(405, 118),
	Vector2i(462, 106), Vector2i(43, 213), Vector2i(102, 244), Vector2i(151, 199),
	Vector2i(214, 217), Vector2i(276, 192), Vector2i(339, 230), Vector2i(394, 196),
	Vector2i(463, 235), Vector2i(84, 282), Vector2i(174, 278), Vector2i(251, 268),
	Vector2i(314, 291), Vector2i(391, 272), Vector2i(464, 292)
]
const HOMES := [Vector2i(40,14),Vector2i(104,4),Vector2i(170,18),Vector2i(238,6),Vector2i(304,20),Vector2i(372,8),Vector2i(440,18),
	Vector2i(72,78),Vector2i(138,66),Vector2i(206,82),Vector2i(272,70),Vector2i(340,84),Vector2i(408,72),Vector2i(476,80),
	Vector2i(50,200),Vector2i(120,214),Vector2i(192,198),Vector2i(262,216),Vector2i(334,202),Vector2i(404,214),Vector2i(470,200),
	Vector2i(84,270),Vector2i(158,262),Vector2i(230,274),Vector2i(302,264),Vector2i(376,272),Vector2i(446,262)]
var phase := 0.0
var drowned := false
var opened := 0.0

func _process(delta: float) -> void:
	phase += delta
	if opened>0: opened += delta*4
	queue_redraw()

func _draw() -> void:
	for index in range(42):
		var x := fposmod(index * 83.0 + phase * (2.0 + index % 4), 510.0)
		var y := 11 + (index * 71) % 299
		if y > 139 and y < 183: continue
		var alpha := .12 + .10 * sin(phase * .5 + index)
		draw_rect(Rect2(floor(x), y, 4 + index % 12, 1), Color(.60, .78, .76, alpha))
	if drowned:
		for index in HOMES.size(): _home(index)
		return
	for index in FIGURES.size():
		var at := Vector2(FIGURES[index])
		var scale_factor := 0.55 if at.y < 80 else (0.78 if at.y < 180 else 1.0)
		var frame: int = STROKES[posmod(int(phase * (1.75 + (index % 4) * .18) + index * 1.3), STROKES.size())]
		var sprite: Texture2D = SWIMMERS[frame]
		var bounds := (sprite.get_size() * scale_factor).round()
		at.y += roundf(sin(phase * 1.4 + index) * .75)
		draw_texture_rect(sprite, Rect2((at - bounds / 2.0).round(), bounds), false, Color(1, 1, 1, .60 + scale_factor * .27))

## A house a long way down, bending with the water. The lamps are lit, and later the doors open.
func _home(index: int) -> void:
	var at: Vector2i = HOMES[index]
	var lit := .75 + .2 * sin(phase * .9 + index * 2.1)
	var wide := 40 + index % 3 * 8
	var high := 34 + index % 2 * 8
	var open := opened > 0 and opened > index * .28
	for row in high:
		var sway := roundf(sin(phase * 1.1 + row * .28 + index) * 2)
		var left := at.x - wide / 2 + sway
		var y := at.y + row
		if row < 3:
			for i in 4: draw_rect(Rect2(left + i * (wide - 5) / 3.0, y, 5, 1), Color("86a9a0", .6))
			continue
		draw_rect(Rect2(left, y, wide, 1), Color("86a9a0", .6) if row == 3 else Color("1c3a46", .72))
		draw_rect(Rect2(left, y, 2, 1), Color("557c7c", .6))
		if row > 9 and row < 16:
			for x in [6, wide - 11]: draw_rect(Rect2(left + x, y, 5, 1), Color(1, .80, .45, lit))
		if row > high - 18:
			draw_rect(Rect2(left + wide / 2 - 5, y, 10, 1), Color(1, .86, .56, .95) if open else Color("0f2530", .9))
	if open:
		for i in 7: draw_rect(Rect2(at.x - 5 - i * 1.5, at.y + high + i * 2, 10 + i * 3, 2), Color(1, .82, .5, .34 - i * .045))
