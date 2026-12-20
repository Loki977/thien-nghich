extends RefCounted
# Retarget the vertical recovery of a captured ankle to a paw. Stance
# duration, step order and reach belong to the species, not the human rig.
const Track=preload("res://hero/gait_data.gd")
const TROT=[0.,.5,.5,0.]
const CRAWL=[0.,.5,.25,.75]

static func sample(phase: float, channel: int, run: bool=false) -> float:
	var f:=fposmod(phase,1.)*Track.COUNT
	var i:=floori(f)
	var table:=Track.RUN if run else Track.WALK
	return lerpf(table[i*Track.WIDTH+channel],table[(i+1)%Track.COUNT*Track.WIDTH+channel],f-i)

static func paw(u: float, stance: float, reach: float, height: float, run: bool) -> Vector2:
	var swing:=clampf((u-stance)/(1.-stance),0.,1.)
	var x:=1.-2.*minf(1.,u/stance)+2.*smoothstep(0.,1.,swing)
	var lift:=0.
	if swing>0.:
		var clip:=lerpf(.235 if run else .47,1.,swing)
		lift=sample(clip,Track.LIFT,run)/(19. if run else 10.)
		lift*=smoothstep(0.,.09,swing)*(1.-smoothstep(.91,1.,swing))
	return Vector2(x*reach,-lift*height)

static func stride_length(kind: int) -> float:
	match kind:
		6:return 26.
		14:return 15.
		11,12,15:return 23.
		_:return 20.

# Keep the grid orientation when a paw crosses a neighbouring leg.
# Each edge advances by at least 46% of a cell on its own axis and
# shears by at most 40% on the other. Both triangles keep positive area.
static func keep_mesh_open(skin_points: PackedVector2Array, grid: Vector2i, span: Vector2):
	var row:=grid.x+1
	var cell:=span/Vector2(grid)
	var shear:=cell*.4
	var gap:=cell*.46
	for i in skin_points.size():
		var p:=skin_points[i]
		if i>=row:
			var up:=skin_points[i-row]
			p.x=clampf(p.x,up.x-shear.x,up.x+shear.x)
			p.y=maxf(p.y,up.y+gap.y)
		if i%row!=0:
			var prev:=skin_points[i-1]
			p.x=maxf(p.x,prev.x+gap.x)
			p.y=clampf(p.y,prev.y-shear.y,prev.y+shear.y)
		skin_points[i]=p
