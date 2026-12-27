extends Node
const Player=preload("res://scripts/PlayerController.gd")
const Room=preload("res://scripts/InteractionSystem.gd")
const Hud=preload("res://scripts/InputController.gd")
var ui=CanvasLayer.new()
var hud=Hud.new()
var panel:VBoxContainer
var sub=Label.new()
var fx=ColorRect.new()
var room
var player
var last=""
func full(c):
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
func _ready():
	add_child(ui)
	full(hud)
	ui.add_child(hud)
	hud.act.connect(on_act)
	hud.hide()
	var top=CanvasLayer.new()
	top.layer=5
	add_child(top)
	full(fx)
	fx.material=ShaderMaterial.new()
	fx.material.shader=preload("res://shaders/vhs.gdshader")
	top.add_child(fx)
	sub.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	sub.offset_top=-60
	sub.offset_left=320
	sub.offset_right=-320
	sub.autowrap_mode=TextServer.AUTOWRAP_WORD
	sub.grow_vertical=Control.GROW_DIRECTION_BEGIN
	ui.add_child(sub)
	Settings.changed.connect(func():
		for k in ["grain","crt","vhs"]: fx.material.set_shader_parameter(k,Settings.d[k] if Settings.d.fx else 0.0))
	Game.say.connect(func(t):
		last=t
		sub.text=t
		get_tree().create_timer(5).timeout.connect(func(): if sub.text==t: sub.text=""))
	Game.ended.connect(func(t):
		hud.hide()
		Snd.play("scare")
		page(t,[["Về Menu",menu]]))
	intro()
func page(title,buttons=[]):
	if panel: panel.get_parent().queue_free()
	var s=ScrollContainer.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.offset_left=340
	s.offset_right=-340
	s.offset_top=40
	s.offset_bottom=-40
	ui.add_child(s)
	panel=VBoxContainer.new()
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	s.add_child(panel)
	var l=Label.new()
	l.text=title
	l.autowrap_mode=TextServer.AUTOWRAP_WORD
	panel.add_child(l)
	for b in buttons:
		var x=Button.new()
		x.text=b[0]
		x.custom_minimum_size.y=56
		x.disabled=b.size()>2 and b[2]
		x.pressed.connect(b[1])
		panel.add_child(x)
func close():
	if panel: panel.get_parent().queue_free()
	panel=null
func intro():
	page("HÃNG BĂNG TỪ SAO ĐÊM (giả lập)\n\nCẢNH BÁO: có hình ảnh nhấp nháy, nhiễu và âm thanh đột ngột.",[["Bỏ qua",menu]])
	Snd.play("tape")
	var mine=panel
	mine.modulate.a=0
	create_tween().tween_property(mine,"modulate:a",1.0,1.5)
	get_tree().create_timer(6).timeout.connect(func(): if panel==mine: menu())
func menu():
	Game.state=Game.S.MENU
	hud.hide()
	sub.text=""
	if room:
		room.queue_free()
		player.queue_free()
		room=null
	Snd.stop("fan")
	page("ĐÊM 11 THÁNG 12",[["Chơi mới",start.bind({})],["Tiếp tục",slots.bind(false),not Save.any()],["Cài đặt",options.bind(menu)],
	["Tín dụng",func(): page("Ý tưởng: bạn. Godot 4. Model/texture: Powered by Poly Haven (CC0).",[["Quay lại",menu]])],
	["Đóng",quit_app]])
func quit_app():
	if OS.get_name()=="iOS": page("Vuốt lên để đóng ứng dụng.",[["Quay lại",menu]])
	else: get_tree().quit()
func start(from):
	close()
	if room:
		room.free()
		player.free()
	Game.new_game(from)
	room=Room.new()
	add_child(room)
	player=Player.new()
	var p=Game.data.pos
	player.position=Vector3(p[0],p[1],p[2])
	player.rotation.y=Game.data.yaw
	add_child(player)
	hud.player=player
	hud.room=room
	hud.run_lock=false
	resume()
	if from.is_empty(): Game.say.emit("4 giờ sáng, căn hộ chung cư. Báo thức reo. Hôm nay trực ca đúp đến đêm.")
func resume():
	close()
	hud.release()
	hud.show()
	Game.state=Game.S.PLAY
func slots(saving):
	var l=[]
	for i in range(1 if saving else 0,4):
		var d=Save.read(i)
		var title=("Tự động" if i==0 else "Ô %d"%i)+(" (trống)" if d.is_empty() else "")
		l.append([title,pick.bind(i,saving),not saving and d.is_empty()])
	l.append(["Quay lại",pause if saving else menu])
	page("Lưu" if saving else "Tải",l)
func pick(i,saving):
	if saving:
		store(i)
		pause()
	else: start(Save.read(i))
func store(i):
	var p=player.position
	Game.data.pos=[p.x,p.y,p.z]
	Game.data.yaw=player.rotation.y
	Save.write(i,Game.data)
func pause():
	Game.state=Game.S.PAUSE
	hud.hide()
	page("TẠM DỪNG",[["Tiếp tục",resume],["Cài đặt",options.bind(pause)],["Lưu nhanh",slots.bind(true)],["Về Menu",menu]])
func options(back):
	page("CÀI ĐẶT",[["Quay lại",back]])
	var names={"quality":["Đồ họa",[["Low",0],["Medium",1],["High",2]]],"fps":["FPS",[["30",30],["60",60],["120",120]]]}
	var ranges={"fov":["FOV",55,95],"grain":["Grain",0,1],"crt":["CRT",0,1],"vhs":["VHS",0,1],"master":["Master",0,1],"music":["Nhạc/Ambience",0,1],
	"sfx":["SFX",0,1],"voice":["Thoại",0,1],"sens":["Độ nhạy",0.3,3],"joy":["Cỡ joystick",70,170]}
	var checks={"fx":"Hiệu ứng băng","dynres":"Độ phân giải động","mono":"Mono","inv_x":"Đảo ngang","inv_y":"Đảo dọc","haptic":"Rung"}
	for k in names:
		var o=OptionButton.new()
		for it in names[k][1]:
			o.add_item(names[k][0]+": "+it[0],it[1])
		o.select(o.get_item_index(int(Settings.d[k])))
		o.item_selected.connect(func(i): Settings.put(k,o.get_item_id(i)))
		panel.add_child(o)
	for k in ranges:
		var l=Label.new()
		l.text=ranges[k][0]
		var s=HSlider.new()
		s.min_value=ranges[k][1]
		s.max_value=ranges[k][2]
		s.step=0.05
		s.value=Settings.d[k]
		s.custom_minimum_size.y=40
		s.value_changed.connect(func(v): Settings.put(k,v))
		panel.add_child(l)
		panel.add_child(s)
	for k in checks:
		var c=CheckButton.new()
		c.text=checks[k]
		c.button_pressed=Settings.d[k]
		c.toggled.connect(func(v): Settings.put(k,v))
		panel.add_child(c)
func on_act(a):
	match a:
		"pause": pause()
		"light":
			player.torch.visible=not player.torch.visible
			Settings.buzz()
		"replay":
			Snd.play("tape")
			Game.say.emit(last)
		"notes":
			Game.state=Game.S.PAUSE
			hud.hide()
			var done=room.STEPS.slice(0,Game.data.step).map(func(x): return "• "+x[3])
			page("MỤC TIÊU: %s\nTrang rách: %d/3\n\n%s"%[room.objective(),Game.data.secrets.size(),"\n".join(done)],[["Đóng",resume]])
		"use":
			room.use(player.cam.global_position,-player.cam.global_basis.z)
