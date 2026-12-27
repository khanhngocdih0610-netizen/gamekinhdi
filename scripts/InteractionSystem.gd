# The gioi (phong tro, nha chu tro, vuon, ngo) + cot truyen 5 chuong
extends Node3D
# [vi tri, model, muc tieu, loi ke, gio, jumpscare]
const STEPS=[
[Vector3(-5,.78,4),"diary","Tắt báo thức trên bàn","Màn hình hiện một tin nhắn từ số của chính bạn: 'Hôm nay đừng đi làm.'","04:00",false],
[Vector3(-1,0,4.5),"wardrobe","Lấy thẻ nhân viên trong tủ","Thẻ của bạn đây. Nhưng ảnh trên thẻ đang nhắm mắt.","04:10",true],
[Vector3(0,0,-5.2),"","Ra cổng chung cư","Bảo vệ không có ở đó. Sổ trực ghi: bạn đã về lúc 01:00... ngày mai.","04:25",false],
[Vector3(-4,0,-23),"table","Chấm công ở trung tâm thương mại","Máy báo: 'Nhân viên này đang trong ca'. Ai đó đã chấm công thay bạn.","05:00",false],
[Vector3(6,0,-26),"shelf","Xếp hàng lên kệ","Mỗi lần quay lưng, hàng lại bị xếp thành hình một người.","09:30",true],
[Vector3(-7,0,-31),"crate","Kiểm kho","Trong thùng là đồng phục cũ thêu tên HÀ. Vải còn ấm.","14:00",false],
[Vector3(7,.78,-33),"tv","Xem camera an ninh","Camera quay bạn đang đứng trước màn hình. Sau lưng bạn có người.","21:00",true],
[Vector3(-9,0,-24),"barrel","Cúp điện! Đến cầu dao","Cầu dao không hề gạt xuống. Đèn tắt vì có thứ che nó.","23:15",true],
[Vector3(0,.05,-34),"diary","Tìm sổ của bảo vệ ca đêm","'Chị Hà trực ca đúp, mất tích trên đường về. Từ đó đêm nào cũng có người trực thay chị.'","00:30",false],
[Vector3(0,0,-20.8),"","Tan ca, ra cửa chính","Loa phát: 'Mời nhân viên Hà ra về'. Cả tòa nhà chỉ còn bạn.","01:00",true],
[Vector3(3,0,-16),"barrel","Kiểm tra tiếng động bên đường","Một túi đồ của bạn, mất từ tuần trước. Bên trong là thẻ tên HÀ.","01:10",true],
[Vector3(-3,0,-9),"chair","Đến chỗ người đang ngồi đợi","Ghế trống, còn ấm. Tiếng thì thầm: 'Chị chỉ muốn được về nhà.'","01:25",true],
[Vector3(-3,0,-.8),"","Về căn hộ của bạn","Cửa đã mở sẵn. Bên trong, ai đó vừa tắt báo thức.","01:40",true],
[Vector3(-5,0,1.4),"bed","Lại gần giường","","01:50",false]]
const SECRETS=[[Vector3(5,.05,4),"Trang rách 1: lịch trực, tên Hà bị gạch, tên bạn viết đè lên."],
[Vector3(3,.05,-10),"Trang rách 2: biên bản tai nạn trên đường này, lúc 01:00."],
[Vector3(-9,.05,-35),"Trang rách 3: quản lý ra lệnh xóa đoạn camera đêm đó."]]
var items=[]
var doors=[]
var flicker=[]
var ghost:Node3D
var glow:=OmniLight3D.new()
var timer=15.0
var scaring=false
func model(n,pos,rot=0.0)->Node3D:
	var path="res://assets/real/%s/m.gltf"%n
	if not ResourceLoader.exists(path):
		var alt={"sofa":"bed","chair":"table","shelf":"wardrobe","crate":"table","barrel":"well","tv":"diary","plant":"tree"}
		path="res://assets/models/%s.glb"%n
		if not ResourceLoader.exists(path): path="res://assets/models/%s.glb"%alt[n]
	var m=load(path).instantiate()
	m.position=pos
	m.rotation.y=rot
	add_child(m)
	return m
func solid(pos,size):
	var b=StaticBody3D.new()
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=size
	b.add_child(c)
	b.position=pos
	add_child(b)
	return b
func block(pos,size,tex):
	var b=solid(pos,size)
	var m=MeshInstance3D.new()
	m.mesh=BoxMesh.new()
	m.mesh.size=size
	var mt=StandardMaterial3D.new()
	mt.albedo_texture=load("res://assets/textures/%s.png"%tex)
	mt.uv1_triplanar=true
	mt.uv1_world_triplanar=true
	mt.uv1_scale=Vector3(.5,.5,.5)
	if ResourceLoader.exists("res://assets/textures/real_%s.jpg"%tex):
		mt.albedo_texture=load("res://assets/textures/real_%s.jpg"%tex)
		mt.normal_enabled=true
		mt.normal_texture=load("res://assets/textures/real_%s_n.jpg"%tex)
	m.material_override=mt
	b.add_child(m)
func wall(x1,z1,x2,z2,h=2.8,tex="plaster"):
	block(Vector3((x1+x2)/2.0,h/2.0,(z1+z2)/2.0),Vector3(abs(x2-x1)+.2,h,abs(z2-z1)+.2),tex)
func light(pos,col,r,e=1.0)->OmniLight3D:
	var l=OmniLight3D.new()
	l.position=pos
	l.light_color=Color(col)
	l.omni_range=r
	l.light_energy=e
	add_child(l)
	return l
func _ready():
	var w=WorldEnvironment.new()
	var e=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("0b0e16")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("6c7088")
	e.ambient_light_energy=.55
	e.fog_enabled=true
	e.fog_light_color=Color("141821")
	e.fog_density=.035
	w.environment=e
	add_child(w)
	var moon=DirectionalLight3D.new()
	moon.rotation=Vector3(-.9,.5,0)
	moon.light_color=Color("8a9ac0")
	moon.light_energy=.35
	add_child(moon)
	block(Vector3(0,-.15,-.5),Vector3(12,.3,11),"tile")
	block(Vector3(0,-.15,-13),Vector3(8,.3,14),"road")
	block(Vector3(0,-.15,-28),Vector3(20,.3,16),"tile")
	block(Vector3(0,2.95,-.5),Vector3(12.4,.2,11.4),"plaster")
	block(Vector3(0,3.65,-28),Vector3(20.4,.2,16.4),"plaster")
	for s in [[-6,-6,-6,5],[6,-6,6,5],[-6,5,6,5],[-6,0,-3.6,0],[-2.4,0,6,0],[-6,-6,-.6,-6],[.6,-6,6,-6]]:
		wall(s[0],s[1],s[2],s[3])
	for s in [[-4,-6,-4,-20],[4,-6,4,-20]]:
		wall(s[0],s[1],s[2],s[3],2.4,"brick")
	for s in [[-10,-20,-.6,-20],[.6,-20,10,-20],[-10,-20,-10,-36],[10,-20,10,-36],[-10,-36,10,-36]]:
		wall(s[0],s[1],s[2],s[3],3.5)
	for d in [[Vector3(-3,0,0),1],[Vector3(0,0,-6),1],[Vector3(0,0,-20),2]]:
		var body=solid(d[0]+Vector3(0,1,0),Vector3(1.2,2,.1))
		doors.append([model("door",d[0]),body,d[1]])
	for f in [["bed",Vector3(-5,0,1.4),0.0],["table",Vector3(-5,0,4),0.0],["sofa",Vector3(4,0,2),-PI/2],["plant",Vector3(5.3,0,.6),0.0],["plant",Vector3(-5.3,0,-5.3),0.0],
	["table",Vector3(7,0,-33),0.0],["shelf",Vector3(-2,0,-28),PI/2],["shelf",Vector3(2,0,-28),PI/2],["shelf",Vector3(-2,0,-31),PI/2],["shelf",Vector3(2,0,-31),PI/2],["crate",Vector3(8.5,0,-22),0.4]]:
		model(f[0],f[1],f[2])
		solid(f[1]+Vector3(0,.5,0),Vector3(.8,1,.8))
	for z in [-8,-17]:
		model("lamppost",Vector3(-3.6,0,z))
		light(Vector3(-3,3,z),"ffb45a",7,1.1)
	light(Vector3(-2,2.5,2.5),"d8c98a",7,.8)
	light(Vector3(0,2.5,-3),"a0b0a0",6,.6)
	for x in [-6,0,6]:
		for z in [-24,-32]:
			flicker.append(light(Vector3(x,3.2,z),"e8f0ff",8,.9))
	for s in STEPS:
		if s[1]!="":
			model(s[1],s[0],PI if s[1]=="wardrobe" else 0.0)
	glow.light_color=Color("ff5030")
	glow.omni_range=1.6
	add_child(glow)
	for i in SECRETS.size():
		var m=model("diary",SECRETS[i][0],i*1.3)
		items.append(m)
		m.visible=i not in Game.data.secrets
	ghost=model("ghost",Vector3(0,-9,0))
	refresh()
	Snd.play("hum")
func refresh():
	for d in doors:
		var open=Game.data.step>d[2]
		d[0].visible=not open
		d[1].process_mode=Node.PROCESS_MODE_DISABLED if open else Node.PROCESS_MODE_INHERIT
	if Game.data.step<STEPS.size():
		glow.position=STEPS[Game.data.step][0]+Vector3(0,1.3,.2)
func objective()->String:
	var s=STEPS[min(Game.data.step,STEPS.size()-1)]
	return "%s · %s"%[s[4],s[2]]
func use(from:Vector3,dir:Vector3):
	var d=Game.data
	for i in SECRETS.size():
		if i not in d.secrets and aimed(from,dir,SECRETS[i][0]):
			d.secrets.append(i)
			items[i].hide()
			Snd.play("tape")
			Game.say.emit(SECRETS[i][1])
			return
	var s=STEPS[d.step]
	if not aimed(from,dir,s[0]+Vector3(0,.7 if s[0].y<.5 else 0.0,0)):
		Game.say.emit("Chưa có gì ở đây. Việc cần làm: "+s[2])
		return
	Settings.buzz()
	if d.step==STEPS.size()-1:
		Game.end("phoi" if d.secrets.size()==3 else "thoat")
		return
	d.step+=1
	d.pos=[from.x,0,from.z]
	d.sanity=min(100.0,d.sanity+8)
	Snd.play("tape")
	Game.say.emit(s[3])
	Save.write(0,d)
	refresh()
	if s[5]: jumpscare()
func jumpscare():
	var cam=get_viewport().get_camera_3d()
	var f=-cam.global_basis.z
	f.y=0
	var p=cam.global_position+f.normalized()*.7
	ghost.position=Vector3(p.x,cam.global_position.y-1.55,p.z)
	ghost.look_at(Vector3(cam.global_position.x,ghost.position.y,cam.global_position.z))
	scaring=true
	Snd.play("scare")
	Settings.buzz(400)
	var layer=CanvasLayer.new()
	var flash=ColorRect.new()
	flash.color=Color(.5,0,0,.55)
	flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(flash)
	add_child(layer)
	create_tween().tween_property(flash,"color:a",0.0,.6)
	await get_tree().create_timer(.7).timeout
	layer.queue_free()
	ghost.position.y=-9
	scaring=false
func aimed(from,dir,target)->bool:
	var v=target-from
	var flat=Vector2(v.x,v.z)
	return flat.length()<2.4 and Vector2(dir.x,dir.z).normalized().dot(flat.normalized())>.7
func _process(t):
	if Game.state!=Game.S.PLAY: return
	for l in flicker:
		if Game.data.step>6: l.light_energy=0.05 if randf()<.04 else .7
	Game.data.sanity-=t*.07
	glow.light_energy=.6+sin(Time.get_ticks_msec()*.004)*.4
	var cam=get_viewport().get_camera_3d()
	if ghost.position.y>-1 and not scaring:
		ghost.look_at(Vector3(cam.global_position.x,0,cam.global_position.z))
		if ghost.position.distance_to(cam.global_position)<4:
			ghost.position.y=-9
			Game.data.sanity-=12
			Snd.play("scare")
			Settings.buzz(250)
	timer-=t
	if timer<0:
		timer=randf_range(15,30)
		if Game.data.step>2 and randf()<.6:
			var p=cam.global_position-cam.global_basis.z*8
			ghost.position=Vector3(clamp(p.x,-3.5,3.5),0,clamp(p.z,-34,-7))
		else:
			Snd.play("knock")
			Game.say.emit("Một... hai... ba...")
	if Game.data.sanity<=0: Game.end("am")
