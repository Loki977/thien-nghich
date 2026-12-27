extends "res://tools/CanhSac/play.gd"

const Pixel=preload("res://tools/CanhSac/Pixel/actor.gd")
var count=0
var failures=0
func check(ok,label):
	if not ok:
		failures+=1
		push_error(str(label))

func start():
	if not "test" in OS.get_cmdline_user_args():quit(1);return
	var g=test_game()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.music.muted=true
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.016)
	var view=g.scene.region.player
	var actor=view[1]
	var m=g.hero
	var kit=g.gear.kit
	var live=DisplayServer.get_name()!="headless"
	var proof=Image.create(512*3,448*2,false,Image.FORMAT_RGBA8)
	proof.fill(Color("354253"))
	for sex in 2:
		m.female=sex==1
		g.hunts.starter_hair=36 if sex else 15
		g.boutique.shop.update(g)
		check(m.song_hanh,"starter selection")
		var bank=Pixel.Song.get_set(m.female)
		var joints=actor.pixel_actor.robes.skeleton(m.female).rows
		var motion=actor.pixel_actor.robes.motion
		check(bank.avatar().get_size()==Vector2(256,256),"avatar")
		for key in bank.clips:
			var views=bank.clips[key]
			check(views.size()==8,key)
			for row_set in views:
				for row in row_set:
					motion.select(m.female,row)
					check(motion.point(motion.HAND).distance_to(Vector2(row[6],row[7]))<1.,[key,"grip",row[0]])
					var joint=joints.get(str(int(row[0])),[])
					check(joint.size()==10 and joint[9]>=0 and joint[9]<8,[key,"head joint",row[0]])
					var a=Pixel.Song.point(row,4)*actor.scale+actor.position
					var b=a+Vector2(row[2],row[3])*Pixel.Song.SCALE*actor.scale
					check(a.x>=0 and a.y>=0 and b.x<view[2].size.x and b.y<view[2].size.y,[key,a,b])
					count+=1
		for weapon in [-1,0,7]:
			m.reset_motion()
			var it=Vector2i(weapon,kit.pack(4,6,true)+2000*8) if weapon>=0 else Vector2i.ZERO
			kit.set_worn(0,it)
			m.equip(kit)
			check(kit.worn(0)==it and m.weapon==weapon and (weapon<0 or m.enhancement==8),"weapon round trip")
			for i in 8:
				m.turn(Vector2.DOWN.rotated(-PI/4.*i),0.)
				m.phase=.24
				m.swing=0.
				m.gait.amount=0.
				actor.pose()
				var suffix=["","_sword","_spear"][[ -1,0,7].find(weapon)]
				var initial=actor.pixel_actor.row
				check(initial==bank.frame("idle"+suffix,i,.24),"idle weapon")
				for slot in [1,2,3]:
					kit.set_worn(slot,Vector2i(slot,1+sex+i%4))
				m.equip(kit)
				check(m.crown_grade==0 and m.coat_grade==m.path_dye and m.pants_grade==0,"armor dyes")
				actor.pose()
				check(actor.pixel_actor.row==initial,"equipment changed appearance")
				for j in 2:
					m.gait.amount=1.
					m.gait.blend=float(j)
					m.sprite_phase=.38
					actor.pose()
					check(actor.pixel_actor.row==bank.frame(("walk" if not j else "run")+suffix,i,.38),"moving weapon")
				for action in [&"dash",&"roll",&"cut",&"thrust",&"rise",&"summon",&"sunder",&"formation"]:
					m.begin(action,1.,m.direction)
					m.swing=.5
					actor.pose()
					check(actor.pixel_actor.tip.is_finite() and actor.pixel_actor.grip.is_finite(),action)
		for j in 3:
			m.reset_motion()
			m.turn(Vector2.DOWN if j==2 else Vector2(-1,1),0.)
			m.weapon=[0,7,-1][j]
			m.meditating=j==2
			m.phase=.19
			actor.queue_redraw()
			if live:
				await RenderingServer.frame_post_draw
				var image=view[2].get_texture().get_image()
				check(image.get_used_rect().size.y>120,"live draw")
				proof.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(j*512,sex*448))
			else:
				var row=bank.frame("sit",0,.2)
				check(bank.image(row).get_used_rect().size.y>80,"sit image")
			if j==2 and live:check(actor.pixel_actor.row==bank.frame("sit",0,.19/2.8),"sit pose")
	if live and not "memory" in OS.get_cmdline_user_args():proof.save_png("res://.godot/song_live.png")
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.26).timeout
	g.queue_free()
	await process_frame
	print("SONG_RUNTIME frames=",count," failures=",failures," live=",live)
	quit(int(failures!=0))

