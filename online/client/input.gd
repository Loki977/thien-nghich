extends RefCounted

static func send(peer,seq:int,axis:Vector2,button:int):
	var packet=PackedByteArray()
	packet.resize(9)
	packet.encode_u32(0,seq)
	packet.encode_s16(4,roundi(axis.x*1000.))
	packet.encode_s16(6,roundi(axis.y*1000.))
	packet[8]=button
	peer.send(0,packet,0)

static func reliable(peer,msg):
	peer.send(1,JSON.stringify(msg).to_utf8_buffer(),ENetPacketPeer.FLAG_RELIABLE)
