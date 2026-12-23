extends RefCounted

# World-space samples keep the trail attached over slopes and during zoom.
static func paint(sky,g,w):
	if g.dash_zone!=g.z or g.dash_path.size()<2:return
	var decay=clampf((g.clock-g.dash_end)/.24,0.,1.)
	if decay>=1.:return
	var fade=1.-smoothstep(.0,1.,decay)
	var points=PackedVector2Array()
	var zoom=w.region.pixel_scale(g.p)
	for pos in g.dash_path:
		var pt=w.camera.unproject_position(w.region.actor_point(pos,g.hero.ride+g.hero.elevation)/8.)+g.cam
		pt.y-=31.*w.region.pixel_scale(pos)
		if points.is_empty() or points[-1].distance_squared_to(pt)>1.:points.append(pt)
	if points.size()<2:return
	var curve=Curve2D.new()
	for pt in points:curve.add_point(pt)
	var length=curve.get_baked_length()
	if length<4.:return
	if points[0].distance_squared_to(points[-1])<16.:return
	var side=points[0].direction_to(points[-1]).orthogonal()
	var time=g.clock*12.
	var width=zoom*minf(1.,length/60.)*fade
	var edges=[18.,9.,3.8,1.45]
	var colors=[Color("276de6",.16),Color("11cfdc",.35),Color("67fbff",.78),Color("f1fff2",.94)]
	var spine=PackedVector2Array()
	var ramps=PackedFloat32Array()
	for i in 27:
		var u=i/26.
		var t=lerpf(decay*.73,1.,u)
		var taper=sqrt(u)*smoothstep(0.,.14,1.-u)
		var point=curve.sample_baked(length*t)+side*width*sin(6.*u+time)*3.*(1.-u)
		spine.append(point)
		ramps.append(taper)
	# A short or bent path can fold onto itself. Join each adjacent pair
	# directly instead of triangulating the entire outline as one polygon.
	var indices=PackedInt32Array()
	for i in 26:
		indices.append_array(PackedInt32Array([i,53-i,i+1,i+1,53-i,52-i]))
	for n in edges.size():
		var contour=PackedVector2Array()
		var shades=PackedColorArray()
		for j in 54:
			var i=j if j<27 else 53-j
			contour.append(spine[i]+side*edges[n]*width*ramps[i]*(1. if j<27 else -1.))
			shades.append(Color(colors[n],colors[n].a*fade*sqrt(i/26.)))
		RenderingServer.canvas_item_add_triangle_array(sky.get_canvas_item(),indices,contour,shades)
	for sign_x in [-1,1]:
		var silk=PackedVector2Array()
		for i in range(3,26):
			var offset=sin(i*.22+sign_x*.74+time*.44)
			silk.append(spine[i]+side*sign_x*width*(11.+offset*7.)*sin(i*PI/26.))
		sky.draw_polyline(silk,Color("acfffa",fade*.8),1.25*zoom,true)
		for j in 6:
			var ix=2+j*4
			var q=spine[ix]+side*sign_x*zoom*(6.+fmod(j*13.,19.)+decay*20.)
			var r=fade*(1.1+.65*sin(time+j))*zoom
			sky.draw_circle(q,r,Color("d0fff6",fade))
			sky.draw_line(q,q-side.orthogonal()*r*4.,Color("76edff",fade*.72),.9,true)
	sky.glow(spine[21],34.*width,Color("49e9ff",fade*.45))
