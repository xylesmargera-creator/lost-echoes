extends Control
# Owned by ShopPanel. Replacements bind the new stock synchronously, with no callbacks into an old shelf.
const INK=Color("090611")
const ROSE=Color("ff759e")
const GOLD=Color("f2bb70")
const PEARL=Color("fff0da")
var face=preload("res://fonts/kreon_bold.ttf")
var sans=preload("res://fonts/jpn/NotoSansCJKjp-Medium.otf")
var glowtex
const SAVING=Color("89f7c7")
var retail=PackedInt32Array()
var rate=0
var coupon=0
var t=0.
var rows=[]
var g

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var grad=Gradient.new()
	grad.offsets=PackedFloat32Array([0,.12,.43,.75,1])
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.77),Color(1,1,1,.26),Color(1,1,1,.042),Color.TRANSPARENT])
	glowtex=GradientTexture2D.new()
	glowtex.gradient=grad
	glowtex.width=256
	glowtex.height=256
	glowtex.fill=GradientTexture2D.FILL_RADIAL
	glowtex.fill_from=Vector2(.5,.5)
	glowtex.fill_to=Vector2(1,.5)

func shown(i):
	return rows[i].price

func _draw():
	if rate==0 and coupon==0:return
	g=self
	var p=Vector2(1152,67)
	var appear=smoothstep(.03,.46,t)
	modulate.a=appear
	var m=p+Vector2(0,7.*(1.-appear))
	halo(m,937,133,INK,.94)
	halo(m,470,91,Color("224334"),.65)
	for side in [-1,1]:
		var start=m+Vector2(216*side,0)
		line(start,start+Vector2(152*side,0),a(GOLD,.61),1.6)
		line(start+Vector2(0,5),start+Vector2(54*side,5),a(GOLD,.58),1.)
		glint(start+Vector2(116*side*smoothstep(.2,1.3,t),0),3.+4.*(1.-appear),GOLD)
	if coupon:
		var extra="Merchant's Grace  -"+str(rate)+"%    +    " if rate else ""
		words(extra+"Next purchase  -"+str(coupon)+" Gold",m,34,face,SAVING,420.)
	else:
		words("Merchant's Grace",m-Vector2(51,0),38,face,PEARL,300.)
		words("-"+str(rate)+"%",m+Vector2(147,0),41,face,SAVING,107.)

func painted():
	return rows.size()

func bind_stock(original,sold_flags,discount,entering,savings=0):
	coupon=savings
	retail=original
	rate=discount
	t=0. if entering else 2.
	var panel=get_parent()
	for i in retail.size():
		var tile=panel.get_node("Offer"+str(i))
		var art=tile.get_node_or_null("ItemSlot")
		var card=tile.get_node_or_null("CardPreview")
		var rating=tile.get_node("Kind").text
		var sold=sold_flags[i]!=0
		var gold=tile.get_node("PriceIcon")
		var cost=tile.get_node("Price").text
		var key=rating.get_slice(" ",0).to_lower()
		var tint={"common":Color("cfbdd4"),"uncommon":Color("80e6bc"),"rare":Color("76bcff"),"epic":Color("c89aff"),"attribute":Color("fda187"),"basic":Color("efa6a2")}.get(key,Color("d4b8ff"))
		var layer=tile.get_node("Surface")
		layer.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		for s in ["Name","Kind","Price"]:tile.get_node(s).hide()
		var price_w=face.get_string_size(cost,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
		gold.size=Vector2(39,39)
		gold.position=Vector2(160.-25.-price_w*.5+(35. if rate or (coupon and not sold) else 0.),288.)
		if art:
			art.position=Vector2(101,122)
			art.pivot_offset=art.size*.5
			var backing=art.get_node_or_null("ParallaxChrome")
			if backing:backing.hide()
			art.self_modulate=Color.TRANSPARENT
			var well=art.get_node_or_null("ItemWell")
			if well:well.hide()
			var rarity=art.get_node_or_null("RarityBackground")
			if rarity:rarity.hide()
		if card:card.position=Vector2(160,184)
		var row={"tile":tile,"art":art,"card":card,"layer":layer,"id":rows.size(),"name":tile.get_node("Name").text,
			"kind":rating,"price":cost,"tint":tint,"sold":sold,"hover":0.0,"button":tile.get_node("Buy"),
			"inspect":tile.get_node("Inspect"),"coin":gold}
		rows.append(row)
		layer.draw.connect(paint.bind(row))
	update_shelf(0.)
	queue_redraw()

func _process(dt):
	if not is_visible_in_tree():return
	update_shelf(dt)
	if (rate or coupon) and t<1.6:queue_redraw()

func update_shelf(dt):
	t+=minf(dt,.07) if t<1.6 else dt
	for r in rows:
		var tile=r.tile
		if not is_instance_valid(tile):continue
		var focus=(r.button.is_hovered() or tile.get_viewport().gui_get_hovered_control()==r.inspect) and not r.sold
		r.hover=move_toward(r.hover,1. if focus else 0.,dt*5.7)
		var enter=smoothstep(.015+r.id*.042,.45+r.id*.042,t)
		var lift=sin(2.2*t+r.id*1.72)
		tile.modulate=Color(1,1,1,enter) if not r.sold else Color(.63,.59,.65,.82*enter)
		var grow=.87+.13*enter+.046*r.hover
		if r.art:
			r.art.scale=Vector2.ONE*1.28*grow
			r.art.position.y=122.+(0. if r.sold else lift*2.7-r.hover*6.)+14.*(1.-enter)
		if r.card:
			r.card.scale=Vector2.ONE*0.396*grow
			r.card.position.y=184.+5.*(1.-enter)
		r.coin.modulate=Color.WHITE.lerp(Color("ffde89"),r.hover*.54)
		if not r.sold or t<1.6 or dt==0.:r.layer.queue_redraw()

func a(c,opacity):
	return Color(c,clampf(opacity,0.,1.))
func halo(p,w,h,c,op):
	g.draw_texture_rect(glowtex,Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),false,a(c,op))
func path(pts,c,w=1.6):
	g.draw_polyline(PackedVector2Array(pts),c,w,true)
func line(p,q,c,w=1.6):
	g.draw_line(p,q,c,w,true)
func poly(pts,c,rim=Color.TRANSPARENT,w=1.5):
	g.draw_colored_polygon(PackedVector2Array(pts),c)
	if rim.a>0:path(pts+[pts[0]],rim,w)
func glint(p,s,c):
	halo(p,7*s,7*s,c,.49)
	var pts=[]
	for i in 8:pts.push_back(p+Vector2.from_angle(PI*i/4.)*s*(.22 if i%2 else 1.))
	poly(pts,c)
func plate(p,w,h,k,hi,lo,edge,stroke=1.6):
	var x=w/2.
	var y=h/2.
	var pts=[p+Vector2(-x+k,-y),p+Vector2(x-k,-y),p+Vector2(x,-y+k),p+Vector2(x,y-k),
		p+Vector2(x-k,y),p+Vector2(-x+k,y),p+Vector2(-x,y-k),p+Vector2(-x,-y+k)]
	g.draw_polygon(PackedVector2Array(pts),PackedColorArray([hi,hi,hi,lo,lo,lo,lo,hi]))
	path(pts+[pts[0]],edge,stroke)
func words(s,p,sz,font,c,maxw):
	var width=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	if width>maxw:sz=maxi(12,int(sz*maxw/width))
	var n=sz*2
	var x=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
	var pos=Vector2(-x*.5,(font.get_ascent(n)-font.get_descent(n))*.5-1.)
	g.draw_set_transform(p,0.,Vector2(.5,.5))
	g.draw_string_outline(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,4,INK)
	g.draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
	g.draw_set_transform(Vector2.ZERO)

func paint(r):
	g=r.layer
	var h=r.hover
	var pace=t*1.72+r.id*1.34
	var sheen=sin(pace)*.5+.5
	var lin=Color("a67562").lerp(GOLD,h)
	var tint=r.tint
	var p=Vector2(160,175)
	# Slim cast-brass edging, a folded burgundy cap, and recessed dark velvet.
	halo(p+Vector2(0,22),495,551,INK,.87)
	plate(p+Vector2(0,4),320,350,21,Color("100912"),INK,Color("110811"),4.)
	plate(p,318,348,20,Color("501d2d").lerp(Color("652039"),h),Color("170e1b"),lin,2.1)
	plate(p,306,336,17,Color("2a1425"),Color("0c0b17"),a(GOLD,.3+.35*h),1.25)

	# A dark open recess for the real art. Brass follows the corners only.
	plate(Vector2(160,178),286,190,13,Color("100c19"),Color("060713"),Color("5a3540"),1.4)
	var center=Vector2(160,178)
	halo(center,312,218,tint,.24+.08*sheen+.28*h)
	halo(center,212,232,ROSE,.085+.15*h)
	for side in [-1,1]:
		for y in [-1,1]:
			var q=Vector2(160+side*137,178+y*89)
			var x=Vector2(-side,0)
			var v=Vector2(0,-y)
			path([q+x*45,q+x*11,q+v*11,q+v*47],a(lin,.72),1.65)
			path([q+x*24+v*5,q+x*14+v*5,q+x*5+v*14,q+x*5+v*22],a(lin,.49),1.4)
		var cap=Vector2(160,2)
		path([cap,cap+Vector2(133*side,0),cap+Vector2(156*side,21),cap+Vector2(156*side,54)],a(GOLD,.59+.29*h),1.8)
		line(cap+Vector2(96*side,5),cap+Vector2(128*side,5),a(GOLD,.58),1.55)
	if not r.sold:
		for i in 12:
			var u=fposmod(.21*t+i*.61+r.id*.45,1.)
			var q=center+Vector2(sin(i*2.4+r.id)*109+sin(u*6.28+i)*3,83.-u*163)
			g.draw_circle(q,1.+i%3*.55,a(tint,(.33+.36*h)*sin(PI*u)))
			if i%6==0:glint(q,1.+2.5*sin(PI*u),a(PEARL,.64))
		var scan=fposmod(.22*t-.124*r.id,1.)
		glint(Vector2(33.+scan*254.,2.),(2.+5.*h)*sin(PI*scan)+.7,PEARL)
	words(r.name,Vector2(160,31),30,face,PEARL,276.)
	words(r.kind,Vector2(160,63),20,sans,tint,272.)
	# Carry the sides of the frame down into a continuous price rail.
	var left=9.
	var right=311.
	var top=275.
	var pts=[Vector2(left,top),Vector2(right,top),Vector2(right,324),Vector2(294,341),Vector2(26,341),Vector2(left,324)]
	var discounted=rate>0 or (coupon>0 and not r.sold)
	var hi=Color("16302d") if discounted else Color("442323")
	var lo=Color("09181b") if discounted else Color("1b0e16")
	hi=hi.lerp(GOLD,.08*h)
	g.draw_polygon(PackedVector2Array(pts),PackedColorArray([hi,hi,lo,lo,lo,lo]))
	path(pts+[pts[0]],a(lin,.67),1.5)
	var ink=SAVING if discounted else Color("ffdb88")
	halo(Vector2(160,305),272,68,ink,.12+.07*h)
	var spread=109. if discounted else 72.
	for side in [-1,1]:
		var x=160.+side*spread
		line(Vector2(x,307),Vector2(160+132*side,307),a(ink,.55),2.)
		line(Vector2(x+8.*side,312),Vector2(160+122*side,312),a(ink,.36),1.35)
	if discounted:
		var old=Vector2(91,308)
		var price=str(retail[r.id])
		words(price,old,28,face,Color("ddbbaf"),62.)
		var span=face.get_string_size(price,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x*.5+5
		line(old+Vector2(-span,3),old+Vector2(span,-4),Color("5a2632"),5.)
		line(old+Vector2(-span,2),old+Vector2(span,-5),Color("ff897e"),2.8)
		var u=clampf((t-.05*r.id)*1.23,0.,1.)
		if u<1.:
			halo(Vector2(125+u*130,308),82,61,SAVING,.42*sin(PI*u))
			glint(Vector2(127+u*124,277),.2+6.*sin(PI*u),SAVING)
	words(r.price,Vector2(185+(35 if discounted else 0),308),36,face,ink,96.)
	if h>.001:
		halo(Vector2(160,349),326,36,GOLD,h*.39)
		glint(Vector2(160+h*74.,275),9*h,PEARL)
