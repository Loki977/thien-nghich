extends SceneTree
var clients=[]
var done=0

func _initialize():
	call_deferred("run")

func run():
	var port=int(OS.get_environment("TN_PROXY_PORT"))
	var i=0
	for ticket in OS.get_environment("TN_TICKETS").split(","):
		i+=1
		var host=ENetConnection.new()
		if host.create_host(1,3)!=OK:quit(1);return
		host.connect_to_host("127.0.0.1",port,3)
		clients.append({"host":host,"ticket":ticket,"state":0,"request":"00000000-0000-4000-8000-%012d"%i})
	var deadline=Time.get_ticks_msec()+9000
	Engine.max_fps=90
	while done<10 and Time.get_ticks_msec()<deadline:
		await process_frame
		for client in clients:
			var event=client.host.service(0)
			var peer=event[1]
			if event[0]==ENetConnection.EVENT_CONNECT:
				client.peer=peer
				send(peer,{"v":1,"ticket":client.ticket})
			elif event[0]==ENetConnection.EVENT_RECEIVE:
				var reply=JSON.parse_string(peer.get_packet().get_string_from_utf8())
				if client.state==0:
					if not reply.ok or reply.guide.quest!="3.8":quit(2);return
					send(peer,{"op":"GrantItem"})
				elif client.state==1:
					if reply.get("error")!="INTENT":quit(3);return
					send(peer,{"op":"BuyMissing","key":"ore","target":1,"revision":"0","request":client.request})
				elif client.state==2:
					if reply.get("error")!="INSUFFICIENT_FUNDS":quit(4);return
					if client==clients[0]:
						var other=ENetConnection.new()
						if other.create_host(1,3)!=OK:quit(6);return
						other.connect_to_host("127.0.0.1",port,3)
						clients.append({"host":other,"ticket":OS.get_environment("TN_REJOIN"),"state":4,"request":client.request})
					else:done+=1
				elif client.state==4:
					if not reply.ok or reply.revision!="0":quit(7);return
					send(clients[0].peer,{"op":"BuyMissing","key":"ore","target":1,"revision":"0","request":client.request})
				elif client.state==3:
					if reply.get("error")!="LEASE":quit(8);return
					send(clients.back().peer,{"op":"BuyMissing","key":"ore","target":1,"revision":"0","request":client.request})
				elif client.state==5:
					if reply.get("error")!="INSUFFICIENT_FUNDS":quit(9);return
					done+=1
				client.state+=1
	print("ENet to economy ",done,"/10")
	if done==10:
		clients[0].host.destroy()
		clients[0]=clients.pop_back()
		if not await raids():quit(11);return
	for client in clients:client.host.destroy()
	quit(0 if done==10 else 5)

func send(peer,msg):
	peer.send(1,JSON.stringify(msg).to_utf8_buffer(),ENetPacketPeer.FLAG_RELIABLE)
const InputWire=preload("res://online/client/input.gd")
const Raid=preload("res://online/server/raid.gd")

func raids():
	var won=0
	var full=0
	var left=0
	var ids={}
	var deadline=Time.get_ticks_msec()+330000
	for i in clients.size():
		var c=clients[i]
		c.id="1/"+str(i+1)
		c.seq=0
		c.last=0
		send(c.peer,{"op":"JoinParty","size":5,"code":"party"+str(i/5)})
	while won<10 and Time.get_ticks_msec()<deadline:
		await process_frame
		for i in clients.size():
			var c=clients[i]
			var event=c.host.service(0)
			if event[0]!=ENetConnection.EVENT_RECEIVE:continue
			var msg=JSON.parse_string(event[1].get_packet().get_string_from_utf8())
			match msg.get("type",""):
				"party":
					if msg.members.size()==5:
						full+=1
						if full==10:
							print("2 parties of five ready")
							for client in clients:send(client.peer,{"op":"LeaveParty"})
				"left":
					if not msg.ok:return false
					left+=1
					if left==10:
						for j in 10:send(clients[j].peer,{"op":"JoinParty","size":3 if j<9 else 1,"code":"raid"+str(j/3)})
				"raid":
					if msg.tick<=c.last:continue
					c.last=msg.tick
					var row=msg.players[c.id]
					var pos=Vector2(row[0],row[1])
					var ids_in_order=msg.order
					var index=ids_in_order.find(c.id)
					var dest=Raid.SPAWN[index]
					if msg.need and index==(ids_in_order.find(msg.mark)+1)%3:dest=Raid.SEALS[int(msg.seal)]
					elif msg.warning>0 and pos.distance_to(Vector2(msg.x,msg.y))<110.:dest=pos+pos.orthogonal().normalized()*110.
					c.seq+=1
					InputWire.send(c.peer,c.seq,(dest-pos).limit_length(34.)/34.,2)
				"result":
					if msg.raid.done!="won" or msg.raid.seal!=2 or msg.grant.get("shards")!=5 or msg.grant.guide.quest!="3.9":
						print("FAIL ",c.id," ",msg)
						return false
					ids[msg.raid.id]=msg.raid.tick
					won+=1
				_:
					print("unexpected ",msg)
					return false
	print("10 players, victories ",won," encounters ticks ",ids.values())
	return won==10 and ids.size()==4 and full==10
