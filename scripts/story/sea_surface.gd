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
var phase := 0.0

func _process(delta: float) -> void:
	phase += delta
	queue_redraw()

func _draw() -> void:
	for index in range(42):
		var x := fposmod(index * 83.0 + phase * (2.0 + index % 4), 510.0)
		var y := 11 + (index * 71) % 299
		if y > 139 and y < 183: continue
		var alpha := .12 + .10 * sin(phase * .5 + index)
		draw_rect(Rect2(floor(x), y, 4 + index % 12, 1), Color(.60, .78, .76, alpha))
	for index in FIGURES.size():
		var at := Vector2(FIGURES[index])
		var scale_factor := 0.55 if at.y < 80 else (0.78 if at.y < 180 else 1.0)
		var frame: int = STROKES[posmod(int(phase * (1.75 + (index % 4) * .18) + index * 1.3), STROKES.size())]
		var sprite: Texture2D = SWIMMERS[frame]
		var bounds := (sprite.get_size() * scale_factor).round()
		at.y += roundf(sin(phase * 1.4 + index) * .75)
		draw_texture_rect(sprite, Rect2((at - bounds / 2.0).round(), bounds), false, Color(1, 1, 1, .60 + scale_factor * .27))
