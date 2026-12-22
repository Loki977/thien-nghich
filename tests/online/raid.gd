extends SceneTree
const Raid=preload("res://online/server/raid.gd")

func _initialize():
	call_deferred("verify")

func verify():
	var raid=Raid.new(["1","2","3"],["immortal","divine","immortal"])
	var first=raid.players["1"]
	raid.input("1",1,Vector2(5,0),1)
	raid.input("1",1,Vector2.LEFT,2)
	raid.advance()
	if first.pos.x<=-90 or first.pos.x> -80 or first.seq!=1:quit(1);return
	var solo=Raid.new(["1"],["divine"])
	for i in 12000:
		if solo.done!="":break
		solo.input("1",i+1,solo.pilot("1"),2)
		solo.advance()
	if solo.done!="won" or solo.seals!=2 or solo.recipients()!=["1"]:
		print(solo.snapshot())
		quit(2)
		return
	print("solo + two NPCs ",solo.ticks," ticks")
	for path in ["immortal","divine"]:
		for target in ["single","five","armor"]:
			benchmark(path,target)
	for n in [10,30,60,100]:
		if not await load_region(n):quit(3);return
	quit(0)

# Repeatable combat fixtures use the same tick, hit, cooldown, MP, armor and dodge logic.
func benchmark(path,target):
	var times=[]
	var wins=0
	var total=0.
	var mana=0.
	var seconds=0.
	var stun_ticks=0
	for sample in 30:
		var rng=RandomNumberGenerator.new()
		rng.seed=38000+sample
		var battle=Raid.new(["1"],[path])
		battle.players["npc1"].hp=0
		battle.players["npc2"].hp=0
		battle.seals=2
		var remaining=5 if target=="five" else 1
		var life=2350 if target=="armor" else 92
		battle.hp=life
		battle.maximum=life
		if target!="armor":battle.armor=0
		var player=battle.players["1"]
		var delay=rng.randi_range(1,10)
		while battle.done=="":
			var avoid=battle.warning>0 and battle.warning<24
			if battle.ticks>=delay:
				var axis=Vector2.DOWN if avoid else (Raid.SPAWN[0]-player.pos).limit_length(8.)/8.
				battle.input("1",battle.ticks+1,axis,2)
			var mp=mini(100,player.mp+(4 if battle.ticks%30==0 else 0))
			battle.advance()
			mana+=mp-player.mp
			if battle.stunned>0:stun_ticks+=1
			if battle.done=="won" and remaining>1:
				remaining-=1
				battle.hp=life
				battle.done=""
				delay=battle.ticks+rng.randi_range(20,40)
				player.button=0
		if battle.done=="won":
			wins+=1
			times.append(battle.ticks/30.)
		total+=player.damage
		seconds+=battle.ticks/30.
	times.sort()
	print("%s %s wins=%d/30 dps=%.2f dmg/mp=%.2f ttk50=%.2f ttk90=%.2f stun=%.2f"%[path,target,wins,total/seconds,total/maxf(1.,mana),times[14] if wins>=15 else -1.,times[26] if wins>=27 else -1.,stun_ticks/900.])

# Real loopback ENet transport, pre-authenticated synthetic sessions, no DB grants.
func load_region(n):
	Engine.physics_ticks_per_second=30
	var server=preload("res://online/server/region.gd").new()
	if server.host.create_host_bound("127.0.0.1",0,110,3)!=OK:return false
	var clients=[]
	var port=server.host.get_local_port()
	for i in n:
		var host=ENetConnection.new()
		if host.create_host(1,3)!=OK:return false
		var peer=host.connect_to_host("127.0.0.1",port,3,i+1)
		clients.append([host,peer,0])
	var deadline=Time.get_ticks_msec()+5000
	var connected=0
	while connected<n and Time.get_ticks_msec()<deadline:
		for client in clients:client[0].service(0)
		for i in 256:
			var event=server.host.service(0)
			if event[0]==ENetConnection.EVENT_NONE:break
			if event[0]!=ENetConnection.EVENT_CONNECT:continue
			var key="bench/"+str(event[2])
			server.peers[event[1]]={"ready":true,"busy":false,"key":key}
			server.active[key]=event[1]
			connected+=1
		await process_frame
	if connected!=n:return false
	for i in range(0,n,3):
		var ids=[]
		var paths=[]
		for j in mini(3,n-i):
			var key="bench/"+str(i+j+1)
			ids.append(key)
			server.joins[key]=i
			paths.append("immortal" if j%2 else "divine")
		server.rooms[i]={"ids":ids,"fight":Raid.new(ids,paths)}
	var samples=[]
	var payload=0
	for tick in 120:
		for client in clients:
			for j in 8:
				var event=client[0].service(0)
				if event[0]==ENetConnection.EVENT_NONE:break
				if event[0]==ENetConnection.EVENT_RECEIVE:
					payload+=event[1].get_packet().size()
					client[2]+=1
			preload("res://online/client/input.gd").send(client[1],tick+1,Vector2.ZERO,2)
			client[0].flush()
		var start=Time.get_ticks_usec()
		server._physics_process(1./30.)
		server.host.flush()
		samples.append(Time.get_ticks_usec()-start)
		await physics_frame
	var ok=true
	for i in n:
		var id="bench/"+str(i+1)
		var p=server.rooms[server.joins[id]].fight.players[id]
		if clients[i][2]<30 or p.seq<110:ok=false
		clients[i][0].destroy()
	server.host.destroy()
	server.free()
	samples.sort()
	print("ENet n=%d p95=%.3fms payload=%.1fKB/s/person delivered=%s"%[n,samples[113]*.001,payload/4000./n,ok])
	return ok and samples[113]<25000
