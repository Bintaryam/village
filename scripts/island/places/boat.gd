extends "res://scripts/island/place.gd"
## A dhow at night with nobody sailing it. Somebody in the water is asking to be helped.
const DECK := Vector2(150,120)
const RAIL := Vector2(330,176)
var phase := "calm"      # calm, asks, rises, passes, gives, quiet
var clock := 0.0
var patience := 0.0
var _said := 0.0
var up := 0.0

func _init() -> void:
	size = Vector2(690,460)
	arrive = Vector2(260,236)
	tone = Color("9aa8d6")
	tile = ""
	# The rail, all the way round, narrowing to the bow.
	solids = [[0,0,690,164],[0,276,690,184],[0,0,192,460]]
	for i in 13:
		var x := 396+i*9
		var half := 54.0*(1.0-i/13.0)
		solids.append([x,120,9,101-half])
		solids.append([x,221+half-3,9,140])
	solids.append([506,120,184,200])

func furnish() -> void:
	things.clear()
	thing("bow",Vector2(492,220),func(): game.pass_to("sea",Vector2(690,606)),26)
	if game.has("pearl"): phase = "quiet"
	else: thing("rope",RAIL,_answer,22,func(): return phase=="asks")
	way("desert",Vector2(214,206))

func secrets() -> Array:
	return [RAIL] if phase=="gives" else []

## Pull, and find out how heavy he is.
func _answer() -> void:
	if phase!="asks": return
	phase = "rises"
	clock = 0
	game.stand()
	game.mode = "busy"
	world.player.turn(Vector2.UP)
	game.sfx("creak",-6,.6)
	await get_tree().create_timer(6.0).timeout
	game.mode = "play"
	game.wake(true)

func tick(delta: float) -> void:
	clock += delta
	match phase:
		"calm":
			if clock>7: _next("asks")
		"asks":
			_said -= delta
			if _said<0:
				# Less and less like a man.
				_said = lerpf(4.2,1.7,patience/18.0)
				game.sfx("call",-9,1.0-patience*.018)
				game.sfx("splash",-20,1.2)
			patience += delta*(1.6 if game.sitting else .7)
			if patience>18: _next("passes")
		"passes":
			hush = 1
			if clock>9: _next("gives")
		"gives":
			if clock<delta*2:
				drop("rope")
				game.sfx("pearl",-14,.7)
				thing("pearl",RAIL,func():
					game.take("pearl")
					drop("pearl")
					_next("quiet"),24)
		"quiet":
			# He comes when he hears the shell, and only looks.
			up = move_toward(up,1.0 if game.holding("shell") and game.sitting else 0.0,delta*.25)
			if up>.2: hush = 1

func _process(delta: float) -> void:
	super(delta)
	look.y = -52*smoothstep(.1,.8,up)
	if phase=="rises":
		hush = 1
		clock += delta
		up = clampf(clock/4.5,0,1)

func _next(to: String) -> void:
	phase = to
	clock = 0

func paint() -> void:
	var v := view()
	var drift := Vector2(fposmod(t*13,256),sin(t*.5)*4)
	draw_texture_rect(tex("dream/water"),Rect2(v.position-Vector2(256,256)+drift-Vector2(fposmod(v.position.x,256),fposmod(v.position.y,256)),Vector2(1024,900)),true,Color(.72,.78,.95))
	for i in 26:
		var p := Vector2(fposmod(i*71-t*26,760)-30,30+i*53%410)
		box(p.x,p.y+sin(t+i)*2,16+i%4*8,1,Color(.8,.9,1,.2))
	if phase=="passes":
		# It goes under the whole boat, and it is longer than the boat.
		var x := -330+clock*140
		draw_set_transform(Vector2(x,225),0,Vector2(1,.36))
		for i in 7: draw_circle(Vector2(-i*62,sin(t+i)*30),150-i*17,Color(0,.02,.06,.5))
		draw_set_transform(Vector2.ZERO)
	if up>0: _him(Vector2(330,166),up)
	elif phase=="asks" and patience<17:
		var p := Vector2(330+sin(t*.4)*30,136+sin(t*1.5)*3)
		for i in 3: draw_arc(p+Vector2(0,2),6+fmod(t*8+i*7,21),0,TAU,20,Color(.7,.9,1,.3),1)
		box(p.x-3,p.y-7,6,7,"3a2c2c")
		box(p.x-2,p.y-6,4,3,"7a5444")
		var wave := roundf(sin(t*5)*3)
		box(p.x+4,p.y-12+wave,2,12-wave,"7a5444")
		box(p.x-6,p.y-3,3,3,"7a5444")
	draw_set_transform(Vector2(0,roundf(sin(t*.8)*1.4)))
	# The deck, cut out of its sea.
	var hull := PackedVector2Array()
	var uv := PackedVector2Array()
	for p in [[36,52],[88,38],[250,38],[318,58],[367,104],[318,152],[250,176],[88,176],[36,160]]:
		hull.append(DECK+Vector2(p[0],p[1]))
		uv.append(Vector2(p[0]/384.0,p[1]/216.0))
	draw_colored_polygon(hull,Color(.86,.86,.96),uv,tex("investigation/dhow"))
	draw_set_transform(Vector2.ZERO)
	if phase=="gives":
		draw_circle(RAIL-Vector2(0,8),2.5,Color("fff8ec"))
		for i in 4: box(RAIL.x-12+i*8,RAIL.y-18,4,9,"16323c")
	elif phase in ["calm","asks"]: draw_texture(tex("furniture/rope"),RAIL-Vector2(9,14))

## Bu Darya: shoulders, a head, and hands that reach the rail before the rest of him.
func _him(at: Vector2, a: float) -> void:
	var rise_by := roundf(118*a)
	var skin := Color("12303a")
	var wet := Color("2c5a64")
	var top := at.y-rise_by
	var level := at.y-6
	for row in range(int(top),int(level),2):
		var down := row-top
		var half := 0.0
		if down<62: half = 27*sqrt(maxf(0,1-pow((down-30)/32.0,2)))
		if down>50: half = maxf(half,92*(1-exp(-(down-46)/17.0)))
		if half<=0: continue
		box(at.x-half,row,half*2,2,skin)
		box(at.x-half,row,3,2,wet)
		for s in 5: box(at.x-half+half*2*(s+.5)/5.0+sin(row*.2+s)*2,row,1,2,Color(.5,.8,.85,.22))
	if a>.35:
		for x in [-11,8]:
			box(at.x+x,top+27,5,4,Color(.85,.95,.9))
			box(at.x+x+2+signf(me().x-at.x),top+28,1,2,"0a1a20")
		box(at.x-9,top+43,18,1+roundf(7*clampf((a-.7)*3,0,1)),"050d12")
	for side in [-74,58]:
		for i in 4: box(at.x+side+i*5,level-2-minf(a*3,1)*8,4,14,skin)

func over(on: Node2D) -> void:
	var glow_at := [[me()-Vector2(0,8),110.0 if game.holding("lamp") else 64.0],[Vector2(214,190),50.0]]
	dark(on,glow_at,.44,Color(.01,.02,.09))
	var v := view()
	for i in 30: box(v.position.x+i*97%384,v.position.y+i*41%60,1,1,Color(1,1,.9,.3+.3*sin(t+i)),on)

func glow(on: Node2D) -> void:
	if phase=="gives":
		for i in 4: on.draw_circle(RAIL-Vector2(0,8),4+i*7+sin(t*2+i),Color(.9,1,1,.12))
	if up>.35 and phase!="passes":
		var top := 166-roundf(118*up)
		for x in [319,338]:
			box(x,top+27,5,4,Color(.85,.95,.9),on)
			on.draw_circle(Vector2(x+2,top+29),9,Color(.7,1,.95,.08))
