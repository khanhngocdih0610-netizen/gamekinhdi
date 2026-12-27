extends CharacterBody3D
var cam:=Camera3D.new()
var torch:=SpotLight3D.new()
var move=Vector2.ZERO
var run=false
var stamina=100.0
var bob=0.0
func _ready():
	var c=CollisionShape3D.new()
	c.shape=CapsuleShape3D.new()
	c.shape.radius=0.25
	c.shape.height=1.6
	c.position.y=0.8
	add_child(c)
	cam.position.y=1.5
	add_child(cam)
	torch.spot_range=7
	torch.spot_angle=28
	torch.visible=false
	cam.add_child(torch)
func look(rel):
	var k=0.004*Settings.d.sens
	rotation.y-=rel.x*k*(-1 if Settings.d.inv_x else 1)
	cam.rotation.x=clamp(cam.rotation.x-rel.y*k*(-1 if Settings.d.inv_y else 1),-1.3,1.3)
func _physics_process(t):
	if Game.state!=Game.S.PLAY: return
	var sprint=run and stamina>1 and move.length()>0.1
	stamina=clamp(stamina+(-25 if sprint else 12)*t,0,100)
	var v=transform.basis*Vector3(move.x,0,move.y)*(3.2 if sprint else 1.6)
	velocity=Vector3(v.x,-2,v.z)
	move_and_slide()
	cam.fov=Settings.d.fov
	if move.length()>0.1:
		var last=sin(bob)
		bob+=t*(13 if sprint else 8)
		if last>0 and sin(bob)<=0: Snd.play("step")
	cam.position.y=1.5+sin(bob)*(0.06 if sprint else 0.02)
	if torch.visible:
		Game.data.battery=max(0.0,Game.data.battery-t*0.6)
		torch.light_energy=0.0 if Game.data.battery<=0 or (Game.data.battery<20 and randf()<0.15) else 1.4
