extends Node
var p={}
func _ready():
	for b in ["Music","SFX","Voice"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count-1,b)
	var st=AudioEffectStereoEnhance.new()
	AudioServer.add_bus_effect(0,st)
	Settings.changed.connect(func():
		for n in [["Master","master"],["Music","music"],["SFX","sfx"],["Voice","voice"]]:
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index(n[0]),linear_to_db(Settings.d[n[1]]))
		st.pan_pullout=0.0 if Settings.d.mono else 1.0)
	# am thanh tong hop, khong can file
	add("hum","Music",2.0,true,func(t): return sin(TAU*50*t)*0.15+sin(TAU*100*t)*0.05)
	add("fan","SFX",0.6,true,func(t): return randf_range(-.05,.05)+(randf_range(-.6,.6) if fmod(t,0.3)<0.015 else 0.0))
	add("step","SFX",0.12,false,func(t): return randf_range(-.4,.4)*exp(-t*40))
	add("knock","SFX",1.2,false,func(t): return sin(TAU*110*t)*exp(-fmod(t,0.4)*25)*0.8)
	add("tape","Voice",0.8,false,func(t): return sin(TAU*(900+600*sin(t*23))*t)*0.12)
	add("scare","SFX",1.0,false,func(t): return (randf_range(-1,1)+sin(TAU*666*t))*0.45*(1.0-t))
func add(n,bus,sec,loop,f):
	var rate=22050
	var b=PackedByteArray()
	b.resize(int(sec*rate)*2)
	for i in int(sec*rate): b.encode_s16(i*2,int(clamp(f.call(float(i)/rate),-1,1)*32000))
	var w=AudioStreamWAV.new()
	w.format=AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate=rate
	w.data=b
	if loop:
		w.loop_mode=AudioStreamWAV.LOOP_FORWARD
		w.loop_end=int(sec*rate)
	p[n]=AudioStreamPlayer.new()
	p[n].stream=w
	p[n].bus=bus
	add_child(p[n])
func play(n): p[n].play()
func stop(n): p[n].stop()
