extends Node2D
## The Yaroof: a long net run out in a half ring and hauled in from the beach. It closes as the village pulls.
var story: Node
var landed := false
var _in := 0.0
var _clock := 0.0

func _ready() -> void: z_index = 1

func _process(delta: float) -> void:
	_clock += delta
	if story.line.active and story.line.crew: _in = move_toward(_in,(0.0 if story.line.haul_needed>8 else .72)+(.72 if story.line.haul_needed>8 else .28)*story.line.hauled/story.line.haul_needed,delta*.25)
	if landed: _in = 1
	queue_redraw()

func _draw() -> void:
	var middle := Vector2(lerpf(800,738,_in),616)
	var reach := Vector2(lerpf(76,18,_in),lerpf(58,15,_in))
	for i in 25:
		var a := lerpf(-PI*.62,PI*.62,i/24.0)
		var at := middle+Vector2(cos(a)*reach.x,sin(a)*reach.y)
		at.y += sin(_clock*2+i)*.8
		if i%2==0: draw_rect(Rect2(at.round(),Vector2(3,2)),Color("c98f56"))
		draw_rect(Rect2(at.round()+Vector2(0,2),Vector2(4,1)),Color("e9d9b455"))
	var top := middle+Vector2(cos(PI*.62)*reach.x,-sin(PI*.62)*reach.y)
	var low := middle+Vector2(cos(PI*.62)*reach.x,sin(PI*.62)*reach.y)
	for end: Vector2 in [top,low]:
		draw_line(end,Vector2(722,606),Color("6e5132"),2)
		draw_line(end,Vector2(722,606),Color("dcb983"),1)
	draw_line(Vector2(722,606),Vector2(604,606),Color("6e5132"),2)
	draw_line(Vector2(722,606),Vector2(604,606),Color("dcb983"),1)
	# Fish show more and more as the ring closes.
	for i in int(6+_in*26):
		var turn := _clock*(1+_in*2.4)+i*2.4
		var at := middle+Vector2(cos(turn)*reach.x*.62,sin(turn*1.3+i)*reach.y*.7)
		if sin(turn*3)>.1: draw_rect(Rect2(at.round(),Vector2(4,1)),Color("eaf6ee"))
