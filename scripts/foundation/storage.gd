extends RefCounted
## Authored item registry; contents begin empty and never imply carried inventory.
signal changed
var definitions: Dictionary = {}
var quantities: Dictionary = {}

func add(id: String, quantity := 1) -> bool:
	if not definitions.has(id) or quantity<=0: return false
	var item: Dictionary = definitions[id]
	if not item.has("name") or not item.has("description") or not item.has("icon"): return false
	if not item.name is String or not item.description is String or not item.icon is String: return false
	quantities[id] = int(quantities.get(id,0))+quantity
	changed.emit()
	return true

func valid(contents: Dictionary) -> bool:
	for id: String in contents:
		if not definitions.has(id) or not (contents[id] is int or contents[id] is float): return false
		if contents[id]<=0 or contents[id]!=int(contents[id]): return false
	return true
