extends RefCounted

const SURF=Color("42deff")
const FOAM=Color("e5ffff")
const BLUE=Color("1267d9")
const Project=preload("res://shock/fireball_fx.gd")
const DROP=28
const SPINE=29
const RIPPLE=30
const CROWN=31

func drop(v,p,r,d,a):
	if r<.07 or a<.03:return
	var side=d.orthogonal()*r
	v.draw_colored_polygon([p+side,p-d*2.3*r,p-side],Color(SURF,.81*a))
	v.draw_circle(p,r,Color(SURF,a),true,-1.,true)
	v.draw_circle(p-Vector2.ONE*r*.22,r*.61,Color(FOAM,a))

# A curved strip with continuous UVs. The margins leave room for the shader
# to move the silhouette. Every pair of vertices shares one water cross-section.
func ribbon(v,path,xs,width,ink):
	if path.size()<2:return
	var verts=PackedVector2Array()
	var uv=PackedVector2Array()
	var triangles=PackedInt32Array()
	for i in path.size():
		var tangent=path[maxi(0,i-1)].direction_to(path[mini(i+1,path.size()-1)])
		var n=-tangent.orthogonal()*width*1.45
		verts.append(path[i]-n)
		verts.append(path[i]+n)
		uv.append(Vector2(xs[i],-1.45))
		uv.append(Vector2(xs[i],1.45))
		if i:
			var k=i*2
			triangles.append_array([k-2,k-1,k,k,k-1,k+1])
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),triangles,verts,PackedColorArray([ink]),uv)

# Measure the wake in orb radii along its projected flight path. This lets a
# short wake stretch directly out of the condensing sphere at launch.
func liquid(v,p,r,axis,trail,t):
	if r<.45:return
	var path=PackedVector2Array([p])
	var xs=PackedFloat32Array([0.])
	var length=0.
	for j in range(trail.size()-2,-1,-1):
		var pt=trail[j]
		var q=Project.project(v,pt[0],pt[1])
		var segment=path[-1].distance_to(q)/r
		if segment<.03:continue
		if path.size()==1:axis=q.direction_to(p)
		length+=segment
		path.append(q)
		xs.append(-length)
		if length>=5.:break
	var wake=minf(1.,length/5.)
	var tail=path[-1].direction_to(path[-2]) if path.size()>1 else axis
	path.append(path[-1]-tail*r*1.26)
	xs.append(-length-1.26)
	path.reverse()
	xs.reverse()
	path.append(p+axis*r*1.26)
	xs.append(1.26)
	v.light(p,r*2.5,SURF,.4)
	ribbon(v,path,xs,r,Color(DROP/255.,0.,wake,1.))
	# A few drops separate from the surface and fall away from the jet.
	if wake<.22:return
	for j in 7:
		var u=fposmod(t*3.8+j*.618,1.)
		var s=lerpf(1.,path.size()-2.,u)
		var i=int(s)
		var q=path[i].lerp(path[i+1],s-i)
		var side=axis.orthogonal()*(1. if j%2 else -1.)
		q+=r*(side*(.55+u*.7)+Vector2.DOWN*u*u*.85)
		drop(v,q,r*(.07+.033*(j%3)),axis,wake*sin(PI*u))

func orb(v,b,merge):
	var p=Project.project(v,b.at,b.height)
	var z=v.g.scene.region.pixel_scale(b.at)*v.SIZE
	var t=b.age
	var r=z*b.radius*smoothstep(.03,.47,t)
	var axis=(b.axis*Vector2(1.,v.pitch)).normalized()
	if b.index==2:r*=1.+merge*.92
	else:r*=1.-merge*.85
	if not b.flying:
		Project.gather_arc(v,b,p,z,SURF)
		for j in 14:
			var u=fposmod(t*1.9+j*.618,1.)
			var d=Vector2.from_angle(j*2.4+u*u*2.2+b.index)
			var q=p+d*(r*.7+z*(1.-u)*(54.+20.*sin(j*8.)))
			drop(v,q,z*(1.5+j%3*.67),d.rotated(2.42),sin(PI*u)*(1.-merge*.74))
	liquid(v,p,r,axis,b.trail,t)

# Rounded, tapered sheets of water for short crests and jets.
func curl(v,p0,p1,p2,p3,width,tint,alpha):
	var points=PackedVector2Array()
	var indices=PackedInt32Array()
	var colors=PackedColorArray()
	for j in 13:
		var u=j/12.
		var p=p0.bezier_interpolate(p1,p2,p3,u)
		var n=p0.bezier_derivative(p1,p2,p3,u).normalized().orthogonal()
		var w=width*(.13+.87*sin(PI*pow(u,.73)))
		var k=points.size()
		points.append_array([p-n*w,p-n*w*.5,p+n*w*.48,p+n*w*.78,p+n*w])
		colors.append_array([Color(BLUE,.53*alpha),Color(tint,.82*alpha),Color(tint,alpha),Color(FOAM,alpha),Color(SURF,.62*alpha)])
		if j:
			for m in range(k,k+4):indices.append_array([m-5,m-4,m,m,m-4,m+1])
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),indices,points,colors)

func splash(v,f):
	var u=f.age/.54
	var z=v.g.scene.region.pixel_scale(f.at)*v.SIZE
	var base=v.point(f.at)
	var p=Project.project(v,f.at,f.height*pow(1.-u,3.))
	var r=f.radius*z
	var a=1.-smoothstep(.42,1.,u)
	var reach=1.-pow(1.-u,3.)
	var phase=f.at.x*.113+f.at.y*.09
	v.brush(RIPPLE,base,Vector2(1.,v.pitch)*r*reach*2.22,a,0.,u)
	v.light(p,r*.9,SURF,a*.52)
	if u>.001 and u<.72:
		var rise=sin(PI*u/.72)
		var span=Vector2(r*1.59*reach,r*1.14*rise)
		v.brush(CROWN,p+Vector2.UP*span.y*.28,span,.9*rise,0.,u)
	for j in 23:
		var d=Vector2.from_angle(j*2.4+phase)
		var height=r*(.18+.62*absf(sin(j*3.7+phase)))
		var lateral=d*Vector2(1.,v.pitch)*r*(.5+.52*absf(cos(j*5.2)))
		var q=p+lateral*reach-Vector2.DOWN*height*4.*u*(1.-u)
		if j%5==0 and u>.002 and u<.48:
			var foot=p+lateral*.26*reach
			var lip=q+Vector2.UP*height*.58*reach-lateral*.12*reach
			var w=z*(5.+j%4)*(1.-smoothstep(.09,.48,u))
			curl(v,foot,foot+Vector2.UP*height*.42*reach,lip,q,w,SURF,.88*a)
		var dir=(lateral*3.*pow(1.-u,2.)+Vector2.UP*height*4.*(1.-2.*u)).normalized()
		drop(v,q,z*(1.45+j%4*.86)*a,dir,a)

# The head is a breaking wave. Two swept crests and a split lip suggest a
# dragon without scales, claws, or a separate creature sprite.
func crest(v,p,axis,r,t,a):
	v.draw_set_transform(p,axis.angle(),Vector2.ONE*r)
	var bob=.36*sin(t*6.)
	var root=Vector2(-.68,0.)
	curl(v,root,Vector2(.4,-.65),Vector2(1.36,.12),Vector2(2.22,-.23),.79,BLUE,a*.84)
	curl(v,root,Vector2(.34,-1.64),Vector2(1.19,-.45),Vector2(2.45,-.39),.52,SURF,a)
	curl(v,Vector2(-.18,.27),Vector2(.7,.74),Vector2(1.81,1.+bob*.5),Vector2(2.23,.25),.29,SURF,a)
	for s in [-1.,1.]:
		var peak=Vector2(-2.43+bob,s*(1.85+bob))
		curl(v,Vector2(.58,s*.31),Vector2(-.35,s*1.32),Vector2(-1.43,s*.67),peak,.34,SURF,a)
		curl(v,Vector2(.29,s*.26),Vector2(-1.,s*1.52),Vector2(-1.64,s*.64),Vector2(-3.2,s*(.94-bob)),.18,SURF,a*.8)
		drop(v,peak+Vector2(-.32,s*.2),.13,Vector2(-.8,s*.6),a)
		curl(v,Vector2(1.97,s*.26),Vector2(1.44,s*(1.47-bob)),Vector2(.54,s*.85),Vector2(-.13,s*(1.98+bob)),.092,FOAM,a*.87)
	v.draw_circle(Vector2(.47,-.48),.18,Color(FOAM,a))
	v.draw_set_transform(Vector2.ZERO)

func orbit(v,water):
	var t=water.LIFE-water.dragon
	var a=smoothstep(0.,.22,t)*smoothstep(0.,.65,water.dragon)
	var region=v.g.scene.region
	var feet=region.player[0].global_position
	var z=region.scale_at(feet)*v.SIZE
	var grow=smoothstep(0.,.78,t)
	var center=region.cam.unproject_position(feet)+Vector2.UP*(48.-17.*grow)*z
	var path=PackedVector2Array()
	var xs=PackedFloat32Array()
	for i in 73:
		var u=i/72.
		var angle=water.heading+t*2.8-(1.-u)*3.55*grow
		var d=Vector2.from_angle(angle)
		# Keep the side turns round and let the long sections undulate.
		var q=center+d*Vector2(1.,v.pitch*(1.-.11*grow))*z*(66.+grow*(43.+5.*sin(t*3.+u*9.)))
		q.y+=z*grow*(4.+7.*d.y*d.y)*sin(u*10.+t*4.2)
		path.append(q)
		xs.append(u)
		if i%4==0:
			var f=fposmod(t*1.8+u*13.,1.)
			var side=1. if i%8 else -1.
			var bead=q+z*(side*d*(6.+18.*f)+Vector2.DOWN*26.*f*f)
			drop(v,bead,z*(1.3+i%3),(-d.orthogonal()+Vector2.DOWN*f).normalized(),a*sin(PI*f)*u)
	var axis=path[69].direction_to(path[-1]) if grow>.005 else Vector2.from_angle(water.heading)
	if t<.36:liquid(v,path[-1],z*24.96*(1.-smoothstep(.05,.36,t)),axis,[],t)
	if grow<.025:return
	var r=z*10.7*smoothstep(.0,.32,t)*(.72+.28*grow)
	ribbon(v,path,xs,r,Color(SPINE/255.,0.,0.,a))
	crest(v,path[-1],axis,r,t,a)

func render(v,water):
	for b in water.balls:orb(v,b,smoothstep(1.25,2.,water.held) if b.get("held",false) else 0.)
	for f in water.blasts:splash(v,f)
	if water.dragon:orbit(v,water)
