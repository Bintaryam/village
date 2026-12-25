extends Node2D
## Wet prints from the water's edge to the doors. All of them point inland.
const PATHS := [[Vector2(736,612),Vector2(690,604),Vector2(620,566),Vector2(560,520)],[Vector2(736,622),Vector2(680,622),Vector2(600,612),Vector2(520,600)],[Vector2(738,600),Vector2(690,588),Vector2(640,540),Vector2(610,500)],[Vector2(734,632),Vector2(690,640),Vector2(610,644),Vector2(520,640)],[Vector2(738,592),Vector2(700,572),Vector2(662,530),Vector2(640,490)]]

func _draw() -> void:
	for path: Array in PATHS:
		var side := 1
		for i in path.size()-1:
			var a: Vector2 = path[i]
			var b: Vector2 = path[i+1]
			var along := (b-a).normalized()
			for step in int(a.distance_to(b)/8):
				side = -side
				var at := (a+along*step*8+along.orthogonal()*side*2).round()
				draw_rect(Rect2(at,Vector2(3,2)),Color(.40,.27,.19,.55))
