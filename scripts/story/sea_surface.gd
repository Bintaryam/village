extends Node2D
## A few drifting marks over the static painted water, with no horizon.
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
