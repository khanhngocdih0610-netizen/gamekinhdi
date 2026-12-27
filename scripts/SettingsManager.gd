extends Node
signal changed
const PATH="user://settings.json"
var d={"quality":1,"fov":70.0,"grain":0.5,"crt":0.4,"vhs":0.4,"fx":true,"stamp":true,"fps":60,"dynres":true,
"master":0.8,"music":0.7,"sfx":0.8,"voice":0.8,"mono":false,"sens":1.0,"inv_x":false,"inv_y":false,"joy":110.0,"haptic":true}
func _ready():
	if FileAccess.file_exists(PATH):
		var j=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary: d.merge(j,true)
	apply.call_deferred()
func put(k,v):
	d[k]=v
	FileAccess.open(PATH,FileAccess.WRITE).store_string(JSON.stringify(d))
	apply()
func apply():
	Engine.max_fps=int(d.fps)
	get_viewport().scaling_3d_scale=[0.6,0.8,1.0][int(d.quality)]
	changed.emit()
func buzz(ms=40):
	if d.haptic: Input.vibrate_handheld(ms)
func _process(_t):
	# do phan giai dong
	if d.dynres and Engine.get_process_frames()%60==0:
		var v=get_viewport()
		var top=[0.6,0.8,1.0][int(d.quality)]
		var step=-0.05 if Engine.get_frames_per_second()<min(d.fps,60)*0.85 else 0.05
		v.scaling_3d_scale=clamp(v.scaling_3d_scale+step,0.5,top)
