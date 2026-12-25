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
const HOMES := [Vector2i(70,56),Vector2i(118,28),Vector2i(166,62),Vector2i(212,34),Vector2i(262,66),Vector2i(318,40),Vector2i(372,70),Vector2i(430,36),
	Vector2i(48,226),Vector2i(104,252),Vector2i(158,222),Vector2i(208,266),Vector2i(262,232),Vector2i(322,262),Vector2i(384,228),Vector2i(446,258)]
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
	var lit := .55 + .2 * sin(phase * .9 + index * 2.1)
	var wide := 30 + index % 3 * 6
	for row in 22:
		var sway := roundf(sin(phase * 1.1 + row * .35 + index) * 1.6)
		var colour := Color("5f7f7a", .50) if row < 2 else Color("29474f", .62)
		draw_rect(Rect2(at.x - wide / 2 + sway, at.y + row, wide, 1), colour)
		if row in [7, 8, 9]: draw_rect(Rect2(at.x - wide / 2 + 5 + sway, at.y + row, 4, 1), Color(1, .80, .45, lit))
		if row > 8:
			var open := opened > index * .8 and opened > 0
			draw_rect(Rect2(at.x + 3 + sway, at.y + row, 7, 1), Color(1, .84, .55, .85) if open else Color("16303a", .8))
	if opened > index * .8 and opened > 0:
		for i in 4: draw_rect(Rect2(at.x + 1 - i, at.y + 23 + i * 2, 11 + i * 2, 1), Color(1, .82, .5, .26 - i * .05))
