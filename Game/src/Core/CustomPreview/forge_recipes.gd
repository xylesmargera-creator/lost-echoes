extends Control
# The Blacksmith replaces the recipe buttons on each selection. Follow the
# current native controls, including saved layout edits, without consuming input.
const INK=Color("09060e")
const BONE=Color("fff3dc")
const GOLD=Color("f2bb75")
const LOCK=Color("8b8b99")
const TIERS=["Common","Uncommon","Rare","Epic"]
var face=preload("res://fonts/kreon_bold.ttf")
var brush
var selected=-1
var timer=0.
var age=99.
var old=-1
var over=[0.,0.,0.,0.]
var down=[0.,0.,0.,0.]
var buttons=[]

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=get_parent().size
	var grad=Gradient.new()
	grad.offsets=PackedFloat32Array([0,.12,.45,.75,1])
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.75),Color(1,1,1,.23),Color(1,1,1,.044),Color.TRANSPARENT])
	brush=GradientTexture2D.new()
	brush.gradient=grad
	brush.width=256
	brush.height=256
	brush.fill=GradientTexture2D.FILL_RADIAL
	brush.fill_from=Vector2(.5,.5)
	brush.fill_to=Vector2(1,.5)

func clear_choices():
	buttons.clear()
	selected=-1
	old=-1
	hide()
	set_process(false)

func show_choices(stage,choice):
	var enter=buttons.is_empty()
	if enter:
		timer=0.
		age=99.
		old=-1
		over.fill(0.)
		down.fill(0.)
	elif selected!=choice:
		old=selected
		age=0.
	selected=choice
	buttons.clear()
	for key in TIERS:
		var b=stage.get_node("Recipe"+key)
		buttons.append(b)
		b.self_modulate=Color.TRANSPARENT
		b.get_node("ParallaxChrome").hide()
	show()
	set_process(true)
	queue_redraw()

func _process(dt):
	if not is_visible_in_tree() or buttons.is_empty():return
	dt=minf(dt,.07)
	timer+=dt
	age+=dt
	for i in buttons.size():
		var b=buttons[i]
		var active=not b.disabled and b.is_hovered()
		over[i]=move_toward(over[i],1. if active else 0.,dt*6.6)
		down[i]=move_toward(down[i],1. if active and b.get_draw_mode()==BaseButton.DRAW_PRESSED else 0.,dt*12.)
	queue_redraw()

func a(c,opacity):
	return Color(c,clampf(opacity,0.,1.))
func poly(ps,c,edge=Color.TRANSPARENT,width=1.6):
	draw_colored_polygon(PackedVector2Array(ps),c)
	if edge.a>.001:path(ps+[ps[0]],edge,width)
func path(ps,c,width=1.6):
	draw_polyline(PackedVector2Array(ps),c,width,true)
func line(p,q,c,width=1.55):
	draw_line(p,q,c,width,true)
func halo(p,w,h,c,op):
	draw_texture_rect(brush,Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),false,a(c,op))
func spark(p,r,c):
	if r<.25:return
	var pts=[]
	halo(p,r*7.,r*7.,c,.57*c.a)
	for i in 8:
		pts.append(p+Vector2.from_angle(PI*.25*i)*r*(.21 if i%2 else (1.42 if i%4==2 else 1.)))
	poly(pts,c)
func plate(x,y):
	var pts=[]
	var cut=[Vector2(30,0),Vector2(22,7),Vector2(11,7),Vector2(11,15),Vector2(0,24)]
	for i in 4:
		for j in cut.size():
			var v=cut[cut.size()-1-j if i%2==0 else j]
			pts.append(Vector2((x-v.x)*(-1 if i in [0,3] else 1),(y-v.y)*(-1 if i<2 else 1)))
	return pts

func sword(p,angle,factor,col,alpha):
	var axis=Vector2.from_angle(angle)
	var along=Vector2(-axis.y,axis.x)
	var edge=col.lerp(BONE,.52)
	var dark=col.darkened(.73)
	var tip=p-along*24.*factor
	var heel=p+along*6.*factor
	var hilt=p+along*18.*factor
	var v=axis*factor
	var back=along*factor
	# Split blade, brass guard and wrapped hilt.
	poly([tip,tip+v*5.+back*9.,heel+v*4.,heel-v*4.,tip-v*5.+back*9.],a(col.darkened(.48),alpha),a(edge,alpha),1.45)
	poly([tip,heel,heel-v*3.6,tip-v*4.+back*9.],a(edge,alpha))
	line(heel,hilt,a(dark,alpha),7.*factor)
	line(heel,hilt,a(col,alpha),3.7*factor)
	for j in 2:
		line(heel+back*(5.+4*j)-v*2.,heel+back*(4.+4*j)+v*2.,a(INK,alpha),1.1)
	path([heel-v*10.-back*3.,heel-v*7.,heel+v*7.,heel+v*10.-back*3.],a(INK,alpha),5.*factor)
	path([heel-v*10.-back*3.,heel-v*7.,heel+v*7.,heel+v*10.-back*3.],a(GOLD.lerp(edge,.4),alpha),2.65*factor)
	draw_circle(hilt,3.55*factor,a(GOLD.lerp(edge,.5),alpha))
func emblem(p,i,c,bloom,alpha):
	halo(p,111,85,c,(.28+.5*bloom)*alpha)
	var pale=c.lerp(BONE,.57)
	if i>=2:
		for side in [-1,1]:
			for j in 3:
				var x=Vector2(side,0)
				var tip=p+x*(31.-5.*j+3.*bloom)+Vector2(0,-17.+j*10.)
				var foot=p+x*8.+Vector2(0,j*7.-4.)
				poly([foot,tip,tip-x*8.+Vector2(0,9),foot+Vector2(0,6)],a(c.darkened(.34),alpha),a(c,alpha),1.3)
	if i==1 or i==3:
		sword(p+Vector2(0,3),-.77-.1*bloom,.88 if i==1 else .78,c.darkened(.1),alpha)
		sword(p+Vector2(0,3),.77+.1*bloom,.88 if i==1 else .78,c,alpha)
	if i!=1:sword(p+Vector2(0,1.8-2.*bloom),.46-.18*bloom if i==0 else 0.,1.08,pale,alpha)
	if i==3:
		for side in [-1,1]:
			spark(p+Vector2(14*side,-18),2.5+1.6*bloom,a(BONE,alpha))
	if bloom>.01:spark(p+Vector2(1,-19),4.8*bloom,a(BONE,alpha))
func padlock(p,c,opacity):
	draw_arc(p-Vector2(0,2),8.,PI,TAU,22,a(c,opacity),3.25,true)
	var pts=[p+Vector2(-12,-2),p+Vector2(12,-2),p+Vector2(12,9),p+Vector2(8,13),p+Vector2(-8,13),p+Vector2(-12,9)]
	poly(pts,a(c,opacity))
	draw_circle(p+Vector2(0,4),2.6,a(INK,opacity))
	line(p+Vector2(0,5),p+Vector2(0,9),a(INK,opacity),2.3)
func draw_choice(i):
	var btn=buttons[i]
	var locked=btn.disabled
	var ink=LOCK if locked else btn.get_theme_color("font_color")
	var active=i==selected
	var h=over[i]
	var held=down[i]
	var focus=(1.-smoothstep(0.,.32,age) if i==old else 0.)
	if active:focus=smoothstep(.0,.24,age)
	var enter=smoothstep(.075*i,.38+.075*i,timer)
	if enter<=.001:return
	var alpha=enter*(.91 if locked else 1.)
	var heat=1.-smoothstep(.0,.6,age) if active else 0.
	var bright=ink.lerp(BONE,.44)
	var light=minf(1.,.55*h+focus+.32*heat)
	var body=Color("18141d").lerp(ink,.072+.19*light+.12*heat if not locked else .024)
	var outer=Color("695052").lerp(ink,.31+.57*light) if not locked else Color("524851")
	var rim=outer.lerp(bright,.06+.33*light)
	var shade=Color("0c0910").lerp(ink,.06*light)
	var pos=get_global_transform().affine_inverse()*btn.get_global_rect().get_center()
	pos+=Vector2(-36.*(1.-enter)+12.*h+19.*focus,2.*held)
	draw_set_transform(pos,0.,btn.size/Vector2(500.,70.)*(1.-.04*held+.014*h+.016*heat))
	halo(Vector2(0,7),762,157,INK,.98*alpha)
	if light>.01:halo(Vector2.ZERO,648,129,ink,.5*light*alpha)
	poly(plate(250.,35.),a(INK,alpha),a(outer,alpha),2.)
	var ps=plate(245.,30.)
	var colors=PackedColorArray()
	for point in ps:
		colors.append(a(body.lerp(shade,smoothstep(-30,30,point.y)),alpha))
	draw_polygon(PackedVector2Array(ps),colors)
	path(ps+[ps[0]],a(rim,(.6+.24*light)*alpha),1.47)
	var mark=Vector2(-188,0)
	for side in [-1,1]:
		var y=side*30.
		var v=Vector2(-138,side*1.)
		path([v,Vector2(-148,side*22.),Vector2(-133,y)],a(rim,alpha*.85),1.8)
		line(Vector2(-202,y),Vector2(-117,y),a(ink,alpha*(.53+.25*light)),1.6)
		line(Vector2(136,y),Vector2(201,y),a(ink,alpha*(.38+.37*light)),1.6)
		var pin=Vector2(-226,side*10.)
		draw_circle(pin,3.95,a(INK,alpha))
		draw_circle(pin,2.1,a(rim,alpha))
		if active or h>0.:
			var u=smoothstep(0.,.73,age) if active and age<.73 else fposmod(timer*.53,.999)
			spark(Vector2(-189+379.*u,y),5.*light*sin(PI*u),a(bright,alpha))
	emblem(mark,i,ink,light,alpha*(.62 if locked else 1.))
	var label=btn.text
	var n=36
	var width=face.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
	var point=Vector2(-width*.5+5.,(face.get_ascent(n)-face.get_descent(n))*.5-1.)
	halo(Vector2(0,1),316,77,ink,.25*light*alpha)
	draw_string_outline(face,point,label,HORIZONTAL_ALIGNMENT_LEFT,-1,n,4,a(INK,alpha))
	draw_string(face,point,label,HORIZONTAL_ALIGNMENT_LEFT,-1,n,a(ink.lerp(BONE,.21*light),alpha))
	var end=Vector2(195,0)
	if locked:
		padlock(end,LOCK,alpha)
	elif active:
		halo(end,96,79,ink,.61*alpha)
		var check=smoothstep(0.,.25,age)
		var middle=end+Vector2(-4,7)
		var start=end+Vector2(-13,-2)
		line(start,start.lerp(middle,minf(1.,check*2.7)),a(bright,alpha),4.8)
		if check>.37:line(middle,middle.lerp(end+Vector2(14,-11),(check-.37)/.63),a(bright,alpha),4.8)
		if age<.75:
			var u=age/.75
			for j in 15:
				var delta=Vector2(cos(j*2.4)*67.,-18.-62.*fmod(j*.63,1.))
				var p=mark+delta*u+Vector2(0,54.*u*u)
				line(p,p+delta*.075,a(bright if j%2 else ink,alpha*(1.-u)),2.)
	else:
		for j in 2:
			var v=end+Vector2(j*11.-6.+4.*h,0)
			path([v+Vector2(-5,-10),v+Vector2(4,0),v+Vector2(-5,10)],a(rim,alpha*(.89-.42*j)),2.55)
	draw_set_transform(Vector2.ZERO)

func _draw():
	if not is_visible_in_tree() or buttons.is_empty():return
	for i in buttons.size():
		draw_choice(i)
