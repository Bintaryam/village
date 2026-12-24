extends Control
const CLOCK := preload("res://scripts/foundation/clock.gd")
## Chronological parchment viewport. Only witnessed entries are supplied by game state.
var entries: Array = []
var scroll := 0.0
var content_height := 0.0
var _font: Font = ThemeDB.fallback_font

var selected := 0

func select_filter(index: int) -> void:
	selected = index
	scroll = 0
	queue_redraw()

func refresh(observations: Array) -> void:
	entries = observations
	select_filter(0)
	queue_redraw()

func scroll_by(amount: float) -> void:
	scroll = clampf(scroll+amount,0,maxf(0,content_height-size.y))
	queue_redraw()

func _draw() -> void:
	var ink := Color("4d3e36")
	var y := 14.0-scroll
	var drawn := false
	var known := {}
	for item: Dictionary in entries: known[item.id] = true
	for entry: Dictionary in entries:
		var kind: String = entry.get("kind","observation")
		if selected and kind != ["","observation","lead","encounter"][selected]: continue
		var resolved := false
		for outcome in entry.get("resolved_by",[]):
			if known.has(outcome): resolved = true
		if entry.id == "aisha_shovel" and resolved and selected == 0: continue
		drawn = true
		draw_string(_font,Vector2(205,y),kind.capitalize()+(" · resolved" if resolved else ""),HORIZONTAL_ALIGNMENT_LEFT,103,10,Color("934c34"))
		var stamp = entry.get("game_time")
		var when: String = "Earlier observation | time unrecorded" if stamp==null else CLOCK.format_stamp(stamp)
		draw_string(_font,Vector2(5,y),when,HORIZONTAL_ALIGNMENT_LEFT,302,10,Color("82634a"))
		y += 18
		var title := "%02d   %s" % [int(entry.sequence),entry.title]
		draw_string(_font,Vector2(5,y),title,HORIZONTAL_ALIGNMENT_LEFT,302,12,ink)
		y += 19
		var summary: String = entry.summary
		draw_multiline_string(_font,Vector2(5,y),summary,HORIZONTAL_ALIGNMENT_LEFT,302,12,-1,ink)
		y += _font.get_multiline_string_size(summary,HORIZONTAL_ALIGNMENT_LEFT,302,12).y+10
		if entry.get("location","") != "":
			draw_string(_font,Vector2(5,y),entry.location,HORIZONTAL_ALIGNMENT_LEFT,302,10,Color("82634a"))
			y += 16
		draw_line(Vector2(5,y),Vector2(302,y),Color("b89870"),1)
		y += 23
	if not drawn:
		var empty: String = ["Your observations will be kept here.","No observations yet.","No leads yet.","No encounters yet."][selected]
		draw_string(_font,Vector2(5,20),empty,HORIZONTAL_ALIGNMENT_LEFT,302,12,ink)
	content_height = y+scroll
	if content_height>size.y:
		var top := scroll/content_height*size.y
		var length := size.y/content_height*size.y
		draw_rect(Rect2(size.x-5,top,3,length),Color("a37d60"))
