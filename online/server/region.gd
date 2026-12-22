extends Node
# Local-only region. Keep the database and the service credential off clients.
const Raid=preload("res://online/server/raid.gd")
var rooms={}
var active={}
var accounts={}
var joins={}
var host=ENetConnection.new()
var peers={}
var endpoint:String
var headers:PackedStringArray

func start(port:int):
	var secret=OS.get_environment("TN_KEY")
	var service=int(OS.get_environment("TN_PORT"))
	if secret.length()<32 or service<1 or service>65535:return ERR_UNCONFIGURED
	endpoint="http://127.0.0.1:%d"%service
	headers=PackedStringArray(["Content-Type: application/json","Authorization: Bearer "+secret])
	Engine.physics_ticks_per_second=30
	return host.create_host_bound("127.0.0.1",port,110,3)

func _physics_process(_dt):
	for key in rooms.keys():
		var room=rooms[key]
		if not room.fight:continue
		var fight=room.fight
		if fight.done!="":continue
		fight.advance()
		if fight.ticks%3==0 or fight.done!="":
			var bytes=JSON.stringify(fight.snapshot()).to_utf8_buffer()
			for id in room.ids:
				if active.has(id):active[id].send(2,bytes,0)
		if fight.done=="won":settle(key,room)
		elif fight.done=="lost":finish(key,room,{})
	for i in 256:
		var event=host.service(0)
		if event[0]==ENetConnection.EVENT_NONE:break
		var peer=event[1]
		match event[0]:
			ENetConnection.EVENT_CONNECT:
				peers[peer]={"id":Crypto.new().generate_random_bytes(16).hex_encode(),"busy":false,"ready":false}
			ENetConnection.EVENT_DISCONNECT:
				if peers.has(peer):
					var state=peers[peer]
					if state.ready and active.get(state.key)==peer:
						active.erase(state.key)
						accounts.erase(state.account)
						leave(state.key)
					forward(peer,"/close",{})
					peers.erase(peer)
			ENetConnection.EVENT_RECEIVE:
				var packet=peer.get_packet()
				if not peers.has(peer) or packet.size()>2048:continue
				var state=peers[peer]
				if state.get("revoked",false):
					send_result(peer,{"ok":false,"error":"LEASE"})
					continue
				if event[3]==0 and state.ready:
					if joins.has(state.key) and packet.size()==9:
						var fight=rooms[joins[state.key]].fight
						if fight:
							fight.input(state.key,packet.decode_u32(0),Vector2(packet.decode_s16(4),packet.decode_s16(6))/1000.,packet[8])
					continue
				if event[3]!=1:continue
				if peers[peer].busy:
					send_result(peer,{"ok":false,"error":"SERVER_BUSY"})
					continue
				var msg=JSON.parse_string(packet.get_string_from_utf8())
				if not msg is Dictionary:continue
				if state.ready and msg.get("op")=="JoinParty":join(peer,state,msg)
				elif state.ready and msg.get("op")=="LeaveParty":
					leave(state.key)
					send_result(peer,{"type":"left","ok":not joins.has(state.key)})
				elif state.ready:forward(peer,"/intent",{"cmd":msg})
				elif msg.get("v")==1 and msg.has("ticket"):forward(peer,"/enter",{"ticket":msg.ticket})

func send_result(peer,result):
	peer.send(1,JSON.stringify(result).to_utf8_buffer(),ENetPacketPeer.FLAG_RELIABLE)

func forward(peer,path,body):
	var state=peers[peer]
	state.busy=true
	body.peer=state.id
	var request=HTTPRequest.new()
	add_child(request)
	request.timeout=6.
	var result={"ok":false,"error":"SERVER_BUSY"}
	if request.request(endpoint+path,headers,HTTPClient.METHOD_POST,JSON.stringify(body))==OK:
		var response=await request.request_completed
		if response[1]==200:
			var data=JSON.parse_string(response[3].get_string_from_utf8())
			if data is Dictionary:result=data
	request.queue_free()
	if path=="/close" or not peers.has(peer):return
	state.busy=false
	if path=="/enter" and result.get("ok",false):
		var user=result.player
		result.erase("player")
		state.ready=true
		state.key=user.server+"/"+user.actor
		state.account=user.server+"/"+user.account
		state.user=user
		if accounts.has(state.account):
			var old=peers[accounts[state.account]]
			old.revoked=true
			if old.key!=state.key:
				active.erase(old.key)
				leave(old.key)
		accounts[state.account]=peer
		active[state.key]=peer
		result.actor=state.key
		if joins.has(state.key):
			var fight=rooms[joins[state.key]].fight
			if fight:
				fight.players[state.key].seq=0
				result.resume=fight.snapshot()
	send_result(peer,result)

func _exit_tree():
	host.destroy()

func leave(key):
	if not joins.has(key):return
	var code=joins[key]
	var room=rooms[code]
	if room.fight:return
	room.ids.erase(key)
	joins.erase(key)
	if room.ids.is_empty():rooms.erase(code)
	else:notify_party(room)

func notify_party(room):
	for key in room.ids:
		if active.has(key):send_result(active[key],{"type":"party","members":room.ids,"capacity":room.size})

func join(peer,state,msg):
	var raw=msg.get("size",0)
	var size=int(raw) if typeof(raw) in [TYPE_INT,TYPE_FLOAT] else 0
	var code=msg.get("code","")
	if not state.user.eligible or size!=raw or size<1 or size>5 or not code is String or not code.is_valid_identifier() or code.length()>24:
		send_result(peer,{"error":"GATE_MISSING"})
		return
	code=state.user.server+"/"+code
	if not rooms.has(code) and not joins.has(state.key):
		rooms[code]={"size":int(size),"ids":[],"fight":null,"server":state.user.server}
	if joins.has(state.key) or not rooms.has(code) or rooms[code].size!=size or rooms[code].ids.size()>=size:
		send_result(peer,{"error":"PARTY_LOCKED"})
		return
	var room=rooms[code]
	joins[state.key]=code
	room.ids.append(state.key)
	notify_party(room)
	if room.ids.size()==size and size<=3:
		var paths=[]
		for id in room.ids:paths.append(peers[active[id]].user.path)
		room.fight=Raid.new(room.ids,paths)

func settle(code,room):
	var actors=[]
	for id in room.fight.recipients():actors.append(id.get_slice("/",1))
	var body=JSON.stringify({"raid":{"server":room.server,"id":room.fight.encounter,"actors":actors}})
	var backoff=1.
	while is_inside_tree():
		var request=HTTPRequest.new()
		request.timeout=6.
		add_child(request)
		if request.request(endpoint+"/raid",headers,HTTPClient.METHOD_POST,body)==OK:
			var response=await request.request_completed
			request.queue_free()
			if response[1]==200:
				var reply=JSON.parse_string(response[3].get_string_from_utf8())
				if reply is Dictionary and reply.get("ok"):
					finish(code,room,reply.grants)
					return
		else:request.queue_free()
		await get_tree().create_timer(backoff).timeout
		backoff=minf(15.,backoff*2.)

func finish(code,room,grants):
	for key in room.ids:
		joins.erase(key)
		if not active.has(key):continue
		var grant=grants.get(key.get_slice("/",1),{})
		if grant:peers[active[key]].user.eligible=false
		send_result(active[key],{"type":"result","raid":room.fight.snapshot(),"grant":grant})
	rooms.erase(code)
