extends Node
func path(i): return "user://story3_%d.json"%i
func write(i,data): FileAccess.open(path(i),FileAccess.WRITE).store_string(JSON.stringify(data))
func read(i)->Dictionary:
	if not FileAccess.file_exists(path(i)): return {}
	var j=JSON.parse_string(FileAccess.get_file_as_string(path(i)))
	return j if j is Dictionary else {}
func any()->bool:
	return range(4).any(func(i): return not read(i).is_empty())
