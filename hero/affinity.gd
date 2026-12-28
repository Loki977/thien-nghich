extends RefCounted

# Save keys stay independent of NPC names and translated text.
const CAST={
	"dao":{"face":2,"run":"garden","item":"flowers","cost":2,"reward":{"gather":3},
		"title":"Mẻ thuốc của mẹ","request":"Mẹ ta để dành thuốc cho trẻ nhỏ.","goal":"Giữ ít nhất 3 luống ở Dược Viên.","ending":"Mẹ ta đã tự tay sắc thuốc rồi."},
	"van":{"face":1,"run":"forge","item":"ore","cost":2,"reward":{"forge":5},
		"title":"Búa cũ sân đình","request":"Con lấy lại búa rèn giúp ta nhé.","goal":"Hạ Thợ Rèn tại Luyện Khí Phường.","ending":"Con nghe tiếng búa ở sân đình chứ?"},
	"lyra":{"face":3,"run":"scroll","item":"seeds","cost":2,"reward":{"pages":3},
		"title":"Lời khắc trên bia","request":"Ta cần bản dập khế ước cũ.","goal":"Giải ấn và vượt Tàng Kinh Các.","ending":"Khế ước đã về với dân Vân Khê."}
}
const MATERIALS={"ore":2,"flowers":4}
const SECONDS=3600

static func give(g,d,key):
	if g.lv<20 or key not in CAST:return "Nhân duyên mở ở cấp 20"
	var npc=CAST[key]
	var bonds=d.get("bonds",{})
	var old=bonds.get(key,{})
	var count=int(old.get("count",0))
	if count>=3:return "Đã đạt đủ hảo cảm"
	if old.get("day","")>=d.day:return "Hôm nay đã tặng quà"
	if g.get(npc.item)<npc.cost:return "Chưa đủ nguyên liệu tặng quà"
	g.set(npc.item,g.get(npc.item)-npc.cost)
	bonds[key]={"day":d.day,"count":count+1}
	d.bonds=bonds
	if not g.save_state():
		g.set(npc.item,g.get(npc.item)+npc.cost)
		if old:bonds[key]=old
		else:bonds.erase(key)
		return "Chưa lưu được · Đã trả quà"
	if count==2:return "Đã mở nhiệm vụ  ·  "+npc.title
	return "%s nhận quà  ·  Hảo cảm %d/3"%[g.Zones.PEOPLE[npc.face],count+1]

static func finish(daily,d,run,plants):
	for key in d.get("bonds",{}):
		if key not in CAST:continue
		var npc=CAST[key]
		var bond=d.bonds[key]
		if npc.run!=run or bond.count<3 or bond.get("done",false):continue
		if run=="garden" and plants<3:return ""
		bond.done=true
		daily.send(d,npc.title,npc.reward)
		return npc.title
	return ""

static func dispatch(g,d,now):
	if g.cultivation.realm<8:return "Cần đạt Nguyên Anh"
	if d.get("due",0)>0 or d.get("sent","")>=d.day:return "Hôm nay đã phái Nguyên Anh"
	var previous=d.get("sent","")
	d.sent=d.day
	d.due=now+SECONDS
	if not g.save_state():
		d.sent=previous
		d.due=0
		return "Chưa lưu được · Chưa phái Nguyên Anh"
	return "Nguyên Anh đã lên đường · Sau 1 giờ nhận nguyên liệu qua thư"
