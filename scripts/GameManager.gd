# StateMachine + Quest/Clue + Ending
extends Node
signal say(t)
signal ended(t)
enum S{MENU,PLAY,PAUSE,END}
var state=S.MENU
var data={}
func new_game(from={}):
	data={"sanity":100.0,"battery":100.0,"step":0,"secrets":[],"pos":[-3,0,2.5],"yaw":0.0}
	data.merge(from,true)
	data.step=int(data.step)
	data.secrets=data.secrets.map(func(i): return int(i))
func end(kind):
	if state==S.END: return
	state=S.END
	ended.emit({"am":"KẾT 1 – ÁM ẢNH\nBáo thức lại reo lúc 04:00. Ca trực này không bao giờ hết.",
	"thoat":"KẾT 2 – THOÁT THÂN\nBạn nghỉ việc và dọn đi. Đôi khi máy vẫn báo bạn đã chấm công.",
	"phoi":"KẾT 3 – PHƠI BÀY\nBa trang rách đủ làm bằng chứng. Đoạn camera được khôi phục. Chị Hà cuối cùng đã được về nhà."}[kind])
