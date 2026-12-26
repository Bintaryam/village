extends Node2D
## Fatima's row by the wall: one shell for every night her father is late.
var count := 35
var heaps := false

func _draw() -> void:
	if heaps:
		for i in 7:
			var at := Vector2(i*9,i%2)
			draw_rect(Rect2(at+Vector2(-2,1),Vector2(6,2)),Color("af895d"))
			draw_rect(Rect2(at+Vector2(-1,-1),Vector2(4,3)),Color("6e3f35"))
			draw_rect(Rect2(at+Vector2(0,-2),Vector2(2,1)),Color("8a5244"))
		return
	for i in count:
		var at := Vector2(i%12*4,i/12*5)
		draw_rect(Rect2(at+Vector2(1,1),Vector2(2,2)),Color("a08058"))
		draw_rect(Rect2(at,Vector2(2,2)),Color("fff3d8") if i%5 else Color("e8b9a0"))
