# HUD cam ung da diem
extends Control
signal act(a)
var player
var room
var joy_id=-1
var look_id=-1
var run_lock=false
var origin=Vector2.ZERO
var knob=Vector2.ZERO
const B={"use":["TƯƠNG TÁC",Vector2(-150,-170)],"run":["CHẠY",Vector2(-290,-110)],"light":["ĐÈN",Vector2(-120,-310)],
"notes":["NHẬT KÝ",Vector2(-390,60)],"replay":["NGHE LẠI",Vector2(-240,60)],"pause":["II",Vector2(-80,60)]}
func spot(k):
	var p=B[k][1]
	return Vector2(size.x+p.x, p.y if p.y>0 else size.y+p.y)
func release():
	joy_id=-1
	look_id=-1
	knob=Vector2.ZERO
	if player:
		player.move=Vector2.ZERO
		player.run=run_lock
func _input(e):
	if not visible or Game.state!=Game.S.PLAY: return
	var r=Settings.d.joy
	if e is InputEventScreenTouch:
		var pos=make_input_local(e).position
		if e.pressed:
			for k in B:
				if pos.distance_to(spot(k))<62:
					if k=="run":
						run_lock=not run_lock
						player.run=run_lock
					else: act.emit(k)
					return
			if pos.x<size.x*.45 and joy_id<0:
				joy_id=e.index
				origin=pos
			elif pos.x>=size.x*.45 and look_id<0: look_id=e.index
		elif e.index==joy_id:
			joy_id=-1
			knob=Vector2.ZERO
			player.move=Vector2.ZERO
		elif e.index==look_id: look_id=-1
	elif e is InputEventScreenDrag:
		if e.index==joy_id:
			knob=(make_input_local(e).position-origin).limit_length(r)
			player.move=knob/r
		elif e.index==look_id: player.look(e.relative)
func _process(_t): queue_redraw()
func _draw():
	if not player: return
	var f=get_theme_default_font()
	var c=origin if joy_id>=0 else Vector2(180,size.y-180)
	draw_circle(c,Settings.d.joy,Color(1,1,1,.08))
	draw_circle(c+knob,45,Color(1,1,1,.3))
	for k in B:
		draw_circle(spot(k),58,Color(.8,.2,.1,.4) if k=="run" and run_lock else Color(0,0,0,.4))
		draw_string(f,spot(k)+Vector2(-58,6),B[k][0],HORIZONTAL_ALIGNMENT_CENTER,116,18)
	draw_string(f,Vector2(30,40),"Tỉnh táo %d  Thể lực %d  Pin %d"%[Game.data.sanity,player.stamina,Game.data.battery])
	draw_circle(size/2,3,Color(1,1,1,.5))
	if is_instance_valid(room): draw_string(f,Vector2(30,100),"▶ "+room.objective())
	if player.stamina<25: draw_string(f,Vector2(30,70),"*thở dốc*")
