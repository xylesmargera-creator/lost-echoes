extends Control
# The event retains the real Button and calls present with its event ID.
const DARK=Color("050512")
const PEARL=Color("fff4df")
const GOLD=Color("ffc769")
const WHITE=Color("f1f8ff")
const PALE=WHITE
const PALETTE={
	"unknown_goddess":["b473ff","f2dcff","3c1b59","100a22"],
	"last_encore":["ff65ce","89eaff","51235c","130a28"],
	"blacksmith":["ffa554","fff298","572024","130d17"],
	"researcher":["77e7ff","c69aff","182a54","0a0920"],
	"merchant":["ff77b0","ffd17a","52142e","150817"],
	"end_of_journey":["afd18a","ffdc8c","213b33","081311"],
	"alyanra":["ffd578","fffac3","64412c","1e1122"],
	"xylia":["ffa3d8","89faff","48204a","181335"],
	"fractured_mirror":["979394","fff9ef","191718","030304"]
}
var display=preload("res://fonts/kreon_bold.ttf")
var glowtex
var host: Button
var kind=""
var t=0.
var h=0.
var hit=0.
var hover_age=99.
var impact=99.
var hot=false
var held=false
var tone
var light
var high
var low
var w=0.
var z=0.
var mark
var end
var half=53.

func _ready():
	host=get_parent()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	host.self_modulate=Color.TRANSPARENT
	var chrome=host.get_node_or_null("ParallaxChrome")
	if chrome:chrome.hide()
	var origin=host.position+host.size*.5
	host.size.y=94. if host.size.x<400. else 108.
	host.position=origin-host.size*.5
	size=host.size
	pivot_offset=size*.5
	visibility_changed.connect(_refresh_visibility)
	host.button_down.connect(func():
		impact=0.
		held=true
	)
	host.button_up.connect(func():held=false)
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

func _refresh_visibility():
	if not is_visible_in_tree():
		held=false
		t=0.
		self_modulate.a=0.

func present(key):
	kind=key
	var palette=PALETTE[key]
	tone=Color(palette[0])
	light=Color(palette[1])
	high=Color(palette[2])
	low=Color(palette[3])
	host.resized.connect(_resize_face)
	_resize_face()

func _resize_face():
	size=host.size
	pivot_offset=size*.5
	w=size.x
	z=w*.5
	half=size.y*.5
	mark=Vector2(w*.195,half)
	end=Vector2(w*.86,half)

func _process(dt):
	if kind=="" or not is_visible_in_tree():return
	dt=minf(dt,.064)
	t+=dt
	var now=host.is_hovered() and not host.disabled
	if now and not hot:hover_age=0.
	hot=now
	h=move_toward(h,1. if hot else 0.,dt*5.4)
	hit=move_toward(hit,1. if held else 0.,dt*10.)
	impact+=dt
	hover_age+=dt
	scale=Vector2.ONE*(.93+.07*e(0,.42)+.026*h-.059*hit+.019*peak(.34,.41))
	position.y=14.*(1.-e(0,.55))+.75*sin(t*2.7)-2.*h+4.*hit
	self_modulate.a=e(0,.26)*(.52 if host.disabled else 1.)
	queue_redraw()

func local(p,angle=0.,scale_factor=1.):
	draw_set_transform(p,angle,Vector2.ONE*scale_factor)
func reset():
	draw_set_transform(Vector2.ZERO)
func a(c,opacity):
	return Color(c,clampf(opacity,0.,1.))
func e(start,dur):
	return smoothstep(start,start+dur,t)
func peak(start,dur):
	return pow(1.-clampf((t-start)/dur,0.,1.),2.) if t>=start else 0.
func wave(speed=3.,phase=0.):
	return .5+.5*sin(t*speed+phase)
func pol(p,r,an):
	return p+Vector2.from_angle(an)*r
func halo(p,wid,hei,c,op):
	if op>.001:draw_texture_rect(glowtex,Rect2(p-Vector2(wid,hei)*.5,Vector2(wid,hei)),false,a(c,op))
func dot(p,r,c):
	if r>.1:draw_circle(p,r,c,true,-1,true)
func arc(p,r,ang,span,c,b=1.6):
	if r>.1 and abs(span)>.001:draw_arc(p,r,ang,ang+span,clampi(int(abs(span)*r/3),8,166),c,b,true)
func line(p,q,c,b=1.65):
	draw_line(p,q,c,b,true)
func path(ps,c,b=1.7):
	draw_polyline(PackedVector2Array(ps),c,b,true)
func poly(ps,c,edge=Color.TRANSPARENT,b=1.35):
	draw_colored_polygon(PackedVector2Array(ps),c)
	if edge.a>.001:path(ps+[ps[0]],edge,b)
func star(p,r,c):
	if r<.75:return
	halo(p,r*6,r*5,c,.55*c.a)
	var ps=[]
	for i in 8:ps.append(pol(p,r*(.22 if i%2 else (1.35 if i%4==2 else 1.)),i*PI/4))
	poly(ps,c)
func gem(p,r,c,sy=1.35):
	var x=Vector2(r,0)
	var y=Vector2(0,r*sy)
	poly([p-y,p+x,p+y,p-x],c,a(c.lightened(.42),c.a))
	poly([p-y,p,p-x],a(WHITE,c.a*.59))
	poly([p+y,p,p+x],a(DARK,c.a*.62))
func burst(p,age,rad,n,c):
	if age>=.65 or age<0:return
	var f=age/.65
	for i in n:
		var q=pol(p,(.24+.76*(1.-pow(1.-f,3.)))*rad*(.74+.26*sin(4.4*i)),2.399*i)
		q.y+=26.*f*f
		star(q,(1.-f)*(3.+i%5),a(c,1.-f))
func arrow(p,dir,col,sz=8,b=2):
	path([p-Vector2(dir*sz*.46,sz),p+Vector2(dir*sz*.46,0),p+Vector2(-dir*sz*.46,sz)],col,b)
func face(s,p,n,col=PALE,stroke=2):
	var sz=int(n*2)
	var extent=display.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz)
	var pos=Vector2(-extent.x*.5,(display.get_ascent(sz)-display.get_descent(sz))*.5-2)
	local(p,0,.5)
	if stroke:draw_string_outline(display,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,stroke*2,a(DARK,col.a*.87))
	draw_string(display,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
	reset()

# Each metalwork pattern is mirrored across its long axis.
func outline(p,x,y):
	var corner=[]
	match kind:
		"last_encore":corner=[Vector2(42,0),Vector2(23,16),Vector2(14,16),Vector2(0,y)]
		"blacksmith":corner=[Vector2(34,0),Vector2(25,9),Vector2(11,9),Vector2(11,22),Vector2(0,32)]
		"researcher":corner=[Vector2(40,0),Vector2(19,15),Vector2(0,y)]
		"merchant":corner=[Vector2(41,0),Vector2(22,12),Vector2(7,12),Vector2(12,25),Vector2(0,y)]
		"end_of_journey":corner=[Vector2(23,0),Vector2(7,16),Vector2(0,y)]
		"alyanra":corner=[Vector2(43,0),Vector2(30,11),Vector2(18,11),Vector2(0,y)]
		"xylia":corner=[Vector2(32,0),Vector2(27,8),Vector2(11,14),Vector2(5,28),Vector2(0,y)]
		_:corner=[Vector2(34,0),Vector2(0,27)]
	var pts=[]
	for i in 4:
		for j in corner.size():
			var v=corner[corner.size()-1-j if i%2==0 else j]
			var q=p+Vector2((x-v.x)*(-1 if i in [0,3] else 1),(y-v.y)*(-1 if i<2 else 1))
			if pts.is_empty() or pts[-1]!=q:pts.append(q)
	if pts[0]==pts[-1]:pts.pop_back()
	return pts

func frame(p):
	var k=half-4.
	var c=tone.lerp(light,.25+.48*h)
	var pulse=maxf(0.,1.-impact*3.1)
	halo(p,w*1.72,283,DARK,.96)
	halo(p,w*1.43,190,tone,.06+.08*h if kind=="fractured_mirror" else .25+.27*h)
	var outer=outline(p,z+6,k+10.)
	poly(outer,low.darkened(.29),a(tone,.79),1.85)
	var body=outline(p,z,k+3.)
	var top=high.lerp(tone,.045+.075*h+.17*pulse) if kind!="fractured_mirror" else Color("100f10").lerp(Color("302d2e"),.6*h+.23*pulse)
	var bot=low.lerp(high,.29*h+.17*pulse)
	var cs=PackedColorArray()
	for q in body:cs.append(top.lerp(bot,smoothstep(0,half*1.6,q.y)))
	draw_polygon(PackedVector2Array(body),cs)
	path(body+[body[0]],a(c,.83),1.9)
	var trim=outline(p,z-6,k-3.)
	path(trim+[trim[0]],a(c,.22+.17*h),1.2)
	halo(mark,162,117,tone,.27+.16*h+.3*pulse)
	for side in [-1,1]:
		var q=p+Vector2(0,side*(half-1))
		halo(q,w*.78,15.,tone,.2+.18*h)
		var scan=sin(t*1.87)*.5+.5
		if hover_age<.72:scan=smoothstep(0,.72,hover_age)
		star(q+Vector2((w-108.)*(scan-.5)*side,0),3.+2.7*h+3.*pulse,PEARL)
		var x=p.x+(z-18)*side
		var m=Vector2(x,p.y)
		match kind:
			"blacksmith":
				for i in [-1,1]:
					dot(m+Vector2(0,i*17),4.6,low)
					dot(m+Vector2(0,i*17-1),2.65,c)
				for i in 3:
					var v=Vector2(p.x+side*(z-51-i*12),half)
					path([v+Vector2(7*side,-20),v-Vector2(3*side,0),v+Vector2(7*side,20)],a(tone,.26+.36*h),3)
			"researcher":
				gem(m,7,c,1.85)
				for j in 3:
					dot(m-Vector2(side*(13+5*j),0),1.8,a(light,.8))
			"merchant":
				for j in [-1,1]:
					var anchor=m+Vector2(0,j*26)
					poly([anchor,anchor-Vector2(side*16,-j*8),anchor-Vector2(side*46,j*8),anchor-Vector2(side*14,0)],a(c,.84))
				gem(m,6,tone,1.7)
			"alyanra":
				dot(m-Vector2(5*side,0),3.,light)
			"xylia":
				for j in 3:gem(m+Vector2(0,15*j-15),5.-abs(j-1),tone if j!=1 else light)
			"end_of_journey":
				gem(m,4.3,light,2.1)
				for v in [-1,1]:
					var root=m+Vector2(-side*4,v*21)
					var b=root+Vector2(-side*73,v*22)
					path([root,root+Vector2(-side*15,v*18),b],a(tone,.82),1.5)
					for i in 4:
						var pos=root.lerp(b,(i+1)*.18)+Vector2(0,v*9)
						leaf(pos,Vector2(-side*12,v*(-6 if i%2 else 9)),tone.lerp(light,.29+.3*wave(4.,i)))
	var split=Vector2(w*.315,half)
	line(split-Vector2(0,27),split+Vector2(0,27),a(c,.48),1.4)
	gem(split,3.7,c,1.64)
	face(host.text,p+Vector2(w*.061,hit*2.),46. if w>400 else 38.,PEARL.lerp(light,h*.62),3)
	for j in 2:
		arrow(end+Vector2(j*11+6.*h+2.*wave(3.),0),1,a(c,.93-.41*j),10 if w>400 else 8,2.7)

func leaf(p,d,c):
	var b=d.orthogonal()*.26
	poly([p,p+.36*d+b,p+d,p+.64*d-b],a(c,.97),a(c.lightened(.35),.86),.85)
	line(p,p+d,a(DARK,.63),1.)

# Riko: heat on the anvil, with a descending hammer and a shower of sparks.
func forge(p):
	var fire=Color("ff652b")
	var iron=Color("292029")
	var steel=Color("a7a5a9")
	var hot_edge=Color("ffd487")
	var heat=Vector2(-10,12)
	var phase=fposmod(t,1.58)
	if hot:phase=fposmod(hover_age+.14,1.02)
	if held:phase=impact+.46
	var drop=pow(smoothstep(.19,.51,phase),1.68)*(1.-smoothstep(.565,.98,phase))
	local(p)
	# Tapered horn and stepped foot, with a bright billet at the contact point.
	halo(heat,134,59,fire,.43+.28*drop)
	poly([Vector2(-41,16),Vector2(-19,16),Vector2(-16,14),Vector2(22,14),Vector2(22,21),Vector2(11,24),Vector2(8,31),Vector2(18,34),Vector2(18,38),Vector2(-21,38),Vector2(-21,34),Vector2(-10,30),Vector2(-14,24),Vector2(-30,22)],iron,hot_edge,1.55)
	poly([Vector2(-33,18),Vector2(19,17),Vector2(6,23),Vector2(-12,23)],Color("807278"))
	line(Vector2(-20,34),Vector2(13,34),steel,1.65)
	line(Vector2(-20,13),Vector2(7,13),fire,6.)
	line(Vector2(-20,11),Vector2(6,11),light,2.4)
	reset()
	# The eye of the head is perpendicular to a 44 unit ash handle. Rotate
	# around the leather grip until the flat face lies against the billet.
	var grip=p+Vector2(33.-drop,10.-21.*drop)
	var rot=lerpf(-.72+.05*sin(t*4.1),-PI*.5,drop)
	var eye=grip-Vector2(0,44).rotated(rot)
	local(eye,rot)
	line(Vector2(0,-11),Vector2(0,46),DARK,13.)
	line(Vector2(0,-10),Vector2(0,46),Color("ad5724"),10.)
	line(Vector2(-3,6),Vector2(-3,45),Color("ffd487"),2.6)
	line(Vector2(1,11),Vector2(1,44),Color("e88f46"),3.3)
	for j in 4:
		line(Vector2(-4,28+4*j),Vector2(4,31+4*j),Color("572c24"),3.)
	line(Vector2(-6,45),Vector2(6,45),GOLD,4.)
	# Widen the two striking faces at either end of the forged steel head.
	var ps=[Vector2(-22,-9),Vector2(-18,-12),Vector2(-13,-12),Vector2(-10,-8),Vector2(10,-8),Vector2(14,-12),Vector2(19,-12),Vector2(22,-9),Vector2(22,9),Vector2(18,12),Vector2(13,12),Vector2(10,8),Vector2(-10,8),Vector2(-14,12),Vector2(-19,12),Vector2(-22,9)]
	poly(ps,Color("554e55"),PEARL,2.)
	poly([Vector2(-20,-8),Vector2(-17,-10),Vector2(-14,-10),Vector2(-10,-6),Vector2(11,-6),Vector2(15,-10),Vector2(20,-9),Vector2(20,-3),Vector2(-20,-1)],steel)
	line(Vector2(-17,-10),Vector2(-17,10),Color("eee3cf"),4.)
	line(Vector2(17,-10),Vector2(17,10),Color("ccc8bd"),3.8)
	for side in [-1,1]:
		line(Vector2(7*side,-8),Vector2(7*side,8),GOLD,2.2)
	dot(Vector2.ZERO,4.7,iron)
	dot(Vector2.ZERO,2.6,hot_edge)
	reset()
	var u=(phase-.50)/.49
	if u>=0. and u<1.:
		halo(p+heat,159,86,fire,.97*(1.-u))
		star(p+heat,15.*(1.-u),light)
		for j in 17:
			var dir=Vector2(cos(j*2.39)*(57.+17.*h),-30.-63.*fmod(j*.63,1.))
			var v=p+heat+u*dir+Vector2(0,67*u*u)
			line(v,v+dir*.076,a(light if j%2 else fire,1.-u),2.)
			halo(v,19,17,fire,.74*(1.-u))
	for i in 9:
		var s=fposmod(t*.59+i*.61,1.)
		var b=p+Vector2(35.*sin(i*4.2+s),34.-55.*s)
		dot(b,1.+i%2,a(tone,sin(PI*s)*.8))

# Keiko: the illuminated pages of a grimoire turn as its crystal levitates.
func scholar(p):
	var cyan=Color("7cfcff")
	var lilac=Color("9d79ff")
	var gap=wave(2.9)
	var hover=wave(3.7)
	local(p+Vector2(0,1.8*gap))
	for side in [-1,1]:
		var far=Vector2(side*(29.+3.*h),-3.-5.*h)
		var spine=Vector2(0,11)
		var base=Vector2(0,30)
		var heel=far+Vector2(0,23)
		var upper=far.lerp(spine,.47)-Vector2(0,5)
		poly([spine,upper,far,heel,base],Color("264579"),tone,2.)
		poly([spine,upper,far,far+Vector2(0,7),spine+Vector2(0,6)],Color("c4e7ff"))
		path([base+Vector2(0,4),heel+Vector2(side*5,4),far+Vector2(side*5,3)],light,2.)
		for i in 2:
			line(spine+Vector2(5*side,9+4*i),far+Vector2(-4*side,10+4*i),a(tone,.74),1.3)
	gem(Vector2(0,28),5,light)
	var turn=smoothstep(.04,.97,fposmod(.53*t+.35*h,1.))
	var top=Vector2(cos(turn*PI)*26.,5-22.*sin(turn*PI))
	poly([Vector2(0,10),top,top+Vector2(0,11),Vector2(0,21)],a(WHITE,.74),a(light,.73))
	var at=Vector2(0,-16.-9.*hover-h*5+hit*7)
	halo(at,103,87,cyan,.52+.24*h)
	for i in [-1,1]:
		arc(at,20.,(PI if i==1 else 0)+t*.91,.72,a(light,.77),1.45)
		star(pol(at,20.,(PI if i==1 else 0)+t*.91),3.7,WHITE)
	gem(at,11.,cyan,1.45)
	gem(at,6.,lilac,1.42)
	star(at+Vector2(-5,-6),4.+3.*gap,WHITE)
	reset()
	burst(p-Vector2(0,21),hover_age,51.,12,cyan)

# Kiku: a coin flips above the purse with curved magenta talons.
func trade(p):
	var brass=Color("ffbd51")
	var rose=Color("ff579e")
	local(p)
	halo(Vector2.ZERO,111,85,rose,.55)
	for j in 3:
		for i in [-1,1]:
			var q=Vector2(i*(31.+5.*h-j*3.),-15.+11.*j)
			var tip=q+Vector2(-i*(12.+j*3),-17.+j*3.)
			poly([tip,q+Vector2(i*5,3),Vector2(17*i,23),Vector2(i*6,27),q+Vector2(-i*3,3)],Color("73163d"),a(tone,.9),1.4)
			line(tip,q+Vector2(i*4,2),a(PEARL,.67),1.45)
	for j in 3:
		var base=Vector2(0,29.-5*j)
		line(base-Vector2(15,0),base+Vector2(15,0),Color("9c4620"),5)
		line(base-Vector2(15,1),base+Vector2(15,1),brass,2.)
	gem(Vector2(0,22),6,rose)
	reset()
	var f=smoothstep(0.,.86,fposmod(t*.46,1.))
	if hot:f=smoothstep(.01,.94,fposmod(hover_age,1.36))
	var at=p+Vector2(0,-6.-13.*sin(f*PI)-5*h+hit*8)
	halo(at,83,74,brass,.55)
	draw_set_transform(at,.12*sin(t*3.),Vector2(.16+.84*abs(cos(f*PI)),1.))
	dot(Vector2(2,2),20.,Color("b54d22"))
	dot(Vector2.ZERO,20.,brass)
	arc(Vector2.ZERO,19,0,TAU,PEARL,2)
	dot(Vector2.ZERO,15,Color("62203b"))
	arc(Vector2.ZERO,14,0,TAU,Color("e27b36"),2.)
	gem(Vector2.ZERO,8.,light,1.26)
	reset()
	star(at+Vector2(-13,-14),4.+5.*wave(6.6),WHITE)
	burst(at,hover_age,55.,14,light)

# Highruin Forest: an abandoned sword framed with growing shoots and fireflies.
func relic(p):
	var yellow=Color("fff1a7")
	var steel=Color("8abdd4")
	local(p,-.37+.07*h,.91)
	var point=Vector2(0,36)
	var left=Vector2(-7,-12)
	var right=Vector2(7,-12)
	poly([point,left,right],steel,PEARL,2.)
	poly([point,left,Vector2(0,-12)],Color("40618b"))
	line(Vector2(0,-32),Vector2(0,-15),Color("6d3e2f"),7.)
	line(Vector2(-2,-30),Vector2(-2,-15),light,2.)
	path([Vector2(-18,-18),Vector2(-11,-13),Vector2(11,-13),Vector2(18,-18)],GOLD,4.)
	gem(Vector2(0,-36),5,light)
	gem(Vector2(0,-13),6,tone)
	var mark_y=-10.+39.*wave(2.4)
	star(Vector2(4,mark_y),3.+3*h,PEARL)
	reset()
	for s in [-1,1]:
		var last=p+Vector2(-8*s,29)
		for j in 5:
			var u=(j+1)*.19
			var q=p+Vector2(s*(30.*sin(u*1.67)-5),29.-u*u*(38.+12*h))
			line(last,q,a(tone,.85),1.6)
			var f=sin(t*3.1+j*.74)*2
			var dir=Vector2(s*(9. if j%2==0 else -12.),-7.+f)*(.76+.4*h)
			leaf(q,dir,tone.lerp(light,.25+.25*wave(4.,j)))
			last=q
	for i in 9:
		var u=fposmod(t*.32+i*.62,1.)
		var q=p+Vector2(sin(i*3.7+u)*42.,33.-u*82)
		halo(q,16,14,yellow,.52*sin(PI*u))
		dot(q,1.9,a(yellow,sin(PI*u)))
	burst(p,hover_age,45,9,light)

# Sanctuary: a miniature version of the living sun.
func sun(p):
	var fire=Color("ff942c")
	var f=wave(2.8)
	var r=15.+2*f+h*3.
	halo(p,152,115,fire,.55+.23*h)
	for j in 12:
		var b=j*TAU/12.+.23*t+.45*h
		var point=pol(p,(35 if j%3==0 else 28)+3.*f+4.*h,b)
		poly([pol(p,r+4,b-.104),point,pol(p,r+4,b+.104)],light,a(tone,.82),1.)
		if j%3==0:star(point,3.+1.9*h,PEARL)
	arc(p,r+3,0,TAU,light,1.8)
	dot(p,r,fire)
	dot(p,r-3,tone)
	dot(p-Vector2(1,1),r-7,light)
	star(p,10.+6.*f,WHITE)
	for i in 2:
		var u=fposmod(t*.44+.5*i,1.)
		arc(p,r+3.+23.*u,0,TAU,a(tone,.47*(1.-u)),1.6)
	burst(p,hover_age,72.,18,light)

func heart(p,r,c):
	var points=[]
	for i in 26:
		var u=TAU*i/26.
		points.append(p+Vector2(16*pow(sin(u),3),-13*cos(u)+5*cos(2*u)+2*cos(3*u)+cos(4*u))*r/16.)
	poly(points,c,Color("ffeaea"),1.)

# Xylia: a porcelain tea cup with a rose heart and two wisps of steam.
func tea(p):
	var pink=Color("ed5994")
	var aqua=Color("63e8ef")
	var move=sin(t*3.4)
	var offset=Vector2(-3,4.+3.*move-4.*h+5.*hit)
	local(p+offset,-.12+.05*move+.21*h)
	arc(Vector2(22,0),10,-PI*.61,PI*1.41,PEARL,4.)
	var pts=[Vector2(-25,-8),Vector2(23,-8),Vector2(21,3),Vector2(13,15),Vector2(5,18),Vector2(-9,18),Vector2(-19,12),Vector2(-23,2)]
	poly(pts,Color("ffe6f4"),WHITE,1.6)
	poly([pts[0],pts[7],pts[6],pts[5],pts[4],pts[3],Vector2(7,12),Vector2(-11,9)],Color("c585bd"))
	path([Vector2(-20,-2),Vector2(-17,5),Vector2(-12,10)],Color("fff7ff"),2.9)
	line(Vector2(-26,-8),Vector2(24,-8),GOLD,3.8)
	line(Vector2(-9,18),Vector2(9,18),GOLD,3.)
	heart(Vector2(1,4),7.,pink)
	reset()
	poly([p+Vector2(-31,29),p+Vector2(32,29),p+Vector2(14,35),p+Vector2(-14,35)],Color("ebcdfa"),GOLD)
	for i in 2:
		var v=p+offset+Vector2(-9+15*i,-15)
		for j in 13:
			var u=(j+1.)/13
			var q=p+offset+Vector2(-9.+15*i+5.*sin(t*4.-7.*u+3*i),-15-23*u)
			line(v,q,a(light if i==0 else tone,.96*(1.-u)),2.35)
			v=q
	for i in 3:
		var u=fposmod(t*.67+i*.33,1.)
		var b=p+Vector2(-23.+i*22.+5.*sin(u*5.+i),-9.-u*36.)
		var r=sin(PI*u)*(4.1+2.7*h)
		if r>1.3:heart(b,r,pink if i%2==0 else aqua)
	star(p+Vector2(24,-10),4.+3.*wave(3.),PEARL)

# Mirror: separate facets drift apart, with a reflection passing through them.
func mirror(p):
	var pieces=[
		[Vector2(0,-37),Vector2(-5,-1),Vector2(-24,-8)],
		[Vector2(0,-37),Vector2(21,-10),Vector2(-5,-1)],
		[Vector2(-24,-8),Vector2(-5,-1),Vector2(-15,18)],
		[Vector2(-15,18),Vector2(-5,-1),Vector2(0,37)],
		[Vector2(0,37),Vector2(-5,-1),Vector2(20,12)],
		[Vector2(20,12),Vector2(-5,-1),Vector2(21,-10)]]
	var cols=[Color("b1acab"),Color("373336"),Color("131313"),Color("eae4dc"),Color("686367"),Color("211d21")]
	var f=wave(2.8)
	var apart=1.+1.7*f+5.*h+8.*hit
	var sweep=fposmod(t*.53,1.)
	if hot:sweep=fposmod(hover_age*.87,1.)
	halo(p,90,90,light,.17+.18*h)
	for i in pieces.size():
		var piece=pieces[i]
		var mid=(piece[0]+piece[1]+piece[2])/3.
		var v=p+mid.normalized()*apart
		var shine=pow(maxf(0.,1.-abs((mid.y+mid.x*.35+40.)/80.-sweep)*4.7),2)
		local(v,.07*sin(2.3*t)+sin(4.4*i)*.062*h)
		poly(piece,cols[i].lerp(WHITE,shine*.92),light.lerp(tone,i*.16),1.35)
		line(piece[0],piece[1],a(WHITE,.77),1.65)
	reset()

	star(p-Vector2(4,1),3.+6.*wave(5.),WHITE)
	burst(p,hover_age,52,15,light)

func microphone(p):
	# A live mic and five little meter bars echo the rig at stage left.
	halo(p,102,105,tone,.32+.24*h)
	for i in 5:
		var x=p.x+11.+i*5.
		var r=4.+(4.+7.*h)*wave(6.+i,i*1.35)
		line(Vector2(x,p.y+18.-r),Vector2(x,p.y+18.+r),tone.lerp(light,i*.25),3.)
	local(p+Vector2(-5,-1),.68+.06*sin(3.*t)-.14*h)
	poly([Vector2(-9,-7),Vector2(9,-7),Vector2(5,37),Vector2(-5,37)],DARK,light,2.)
	line(Vector2(-4,1),Vector2(-2,33),tone,3.)
	line(Vector2(-6,6),Vector2(6,6),PEARL,2.)
	dot(Vector2(0,-17),18,light)
	dot(Vector2(0,-17),16,high)
	for i in range(-2,3):
		var r=sqrt(225.-i*i*25.)
		line(Vector2(i*5.,-17.-r),Vector2(i*5.,-17.+r),tone,1.35)
		line(Vector2(-r,-17.+i*5.),Vector2(r,-17.+i*5.),light,1.35)
	line(Vector2(-18,-16),Vector2(18,-16),DARK,5)
	line(Vector2(-18,-17),Vector2(18,-17),WHITE,2.)
	reset()
	star(p+Vector2(4,-30),4.+3.*wave(4.),WHITE)
	burst(p,hover_age,57,14,light)

func _draw():
	if kind=="":return
	frame(size*.5)
	var p=mark+Vector2(0,4.*hit)
	match kind:
		"last_encore":microphone(p)
		"blacksmith":forge(p)
		"researcher":scholar(p)
		"merchant":trade(p)
		"end_of_journey":relic(p)
		"alyanra":sun(p)
		"xylia":tea(p)
		"fractured_mirror":mirror(p)
		"unknown_goddess":
			halo(p,80,74,tone,.45)
			for side in [-1,1]:
				var wisp=[]
				for i in 25:
					var f=i/24.
					wisp.append(p+Vector2(side*13.*sin(PI*f)+5.*sin(6.*f+t*2.),24.-48.*f))
				path(wisp,tone,5.)
				path(wisp,light,2.)
	burst(mark,impact,76.,20,light)
	if impact<.4:
		halo(size*.5,w*1.25,146,tone,.28*(1.-impact/.4))
