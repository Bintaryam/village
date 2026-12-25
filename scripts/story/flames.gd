extends Node2D
## A small fire: three tongues, sparks, and light on the sand.
var _time := 0.0

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	for i in 4: draw_circle(Vector2(0,2),16+i*13+sin(_time*7+i)*1.5,Color(1,.62,.25,.085))
	for i in 5:
		var height := 5+i%2*3+sin(_time*(9+i)+i*2)*2.5
		var x := -6+i*3
		draw_colored_polygon(PackedVector2Array([Vector2(x-2,-1),Vector2(x+3,-1),Vector2(x+sin(_time*6+i),-1-height)]),Color("e8642c") if i%2 else Color("ffb347"))
	draw_colored_polygon(PackedVector2Array([Vector2(-2,-1),Vector2(3,-1),Vector2(sin(_time*8),-6)]),Color("fff0b0"))
	for i in 5:
		var rise := fposmod(_time*.6+i*.23,1)
		draw_rect(Rect2(roundf(sin(_time*2+i*3)*5),roundf(-8-rise*24),1,1),Color(1,.75,.35,1-rise))
