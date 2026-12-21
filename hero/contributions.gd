extends RefCounted

func hit(e,id,label,amount):
	if amount<=0:return
	if not e.has("damage_rows"):e.damage_rows={}
	var rows=e.damage_rows
	if not rows.has(id):rows[id]={"id":id,"amount":0,"order":rows.size()}
	var row=rows[id]
	row.label=label
	row.active=true
	row.amount+=amount

func top(e):
	var rows=e.get("damage_rows",{}).values()
	rows.sort_custom(func(a,b):return a.amount>b.amount if a.amount!=b.amount else a.order<b.order)
	return rows.slice(0,10)

func owner(e):
	var rows=top(e)
	return rows[0].id if rows and rows[0].active else ""

func release(g,id):
	for drop in g.field_loot.items:
		if drop.get("owner","")==id:drop.owner=""
	for e in g.foes:
		if e.get("damage_rows",{}).has(id):e.damage_rows[id].active=false
	if g.guardian and g.guardian.previous_hits.has(id):g.guardian.previous_hits[id].active=false

func draw(h,e):
	var rows=top(e)
	if rows.is_empty():return
	h.box(1148,412,276,42+26*rows.size(),.9)
	h.tx(1286,438,"TOP 10   ·   SÁT THƯƠNG",17,Color("ffda88"),1,h.bold)
	for i in rows.size():
		var r=rows[i]
		var y=465+i*26
		var tint=Color("79eee0" if r.id==h.g.save_path else "ffe5ae")
		h.draw_rect(Rect2(1158,y-18,256.*r.amount/rows[0].amount,22),Color(tint,.12))
		h.tx(1163,y,"%02d  %s"%[i+1,r.label.left(14)],15,tint)
		h.tx(1410,y,str(int(r.amount)),15,tint,2)
