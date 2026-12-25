extends Node2D
## A small fire: three tongues, sparks, and light on the sand.
var _time := 0.0
var _light: PointLight2D

func _ready() -> void:
	# The evening tint must not touch the flames, and their light must reach every face.
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var fall := Gradient.new()
	fall.offsets = PackedFloat32Array([0,.24,.25,.4,.41,.56,.57,.7,.71,.84,.85,1])
	var steps := PackedColorArray()
	for level in [1.0,.76,.54,.35,.19,.08]:
		for edge in 2: steps.append(Color(1,1,1,level))
	fall.colors = steps
	var circle := GradientTexture2D.new()
	circle.gradient = fall
	circle.width = 208
	circle.height = 208
	circle.fill = GradientTexture2D.FILL_RADIAL
	circle.fill_from = Vector2(.5,.5)
	circle.fill_to = Vector2(1,.5)
	_light = PointLight2D.new()
	_light.texture = circle
	_light.color = Color("ff9f4a")
	add_child(_light)

func _process(delta: float) -> void:
	_time += delta
	_light.energy = .62+sin(_time*7)*.05+sin(_time*11.3)*.04
	queue_redraw()

func _draw() -> void:
	for i in 5:
		var height := 5+i%2*3+sin(_time*(9+i)+i*2)*2.5
		var x := -6+i*3
		draw_colored_polygon(PackedVector2Array([Vector2(x-2,-1),Vector2(x+3,-1),Vector2(x+sin(_time*6+i),-1-height)]),Color("e8642c") if i%2 else Color("ffb347"))
	draw_colored_polygon(PackedVector2Array([Vector2(-2,-1),Vector2(3,-1),Vector2(sin(_time*8),-6)]),Color("fff0b0"))
	for i in 5:
		var rise := fposmod(_time*.6+i*.23,1)
		draw_rect(Rect2(roundf(sin(_time*2+i*3)*5),roundf(-8-rise*24),1,1),Color(1,.75,.35,1-rise))
