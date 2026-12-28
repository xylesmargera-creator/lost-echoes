extends Control
# The description, artwork and activation belong to the service choice.
const INK=Color("09060f")
const PAPER=Color("fff3de")
const STYLES={
	"Forge":["572118","180c13","ff9e4a","ffe4a0"],
	"Dismantle":["37313a","110e17","dfa581","ffe4b9"],
	"Enchant":["192e51","0b0b21","6feaf5","dbc8ff"],
	"Disenchant":["39244e","100b20","cf92ff","ffe1fc"],
	"Shop":["53122b","160917","ff8099","ffd583"]
}
var host:Button
var kind=""
var label=""
var subtitle=""
var texture
var ink=preload("res://fonts/kreon_bold.ttf")
var regular=preload("res://fonts/jpn/NotoSansCJKjp-Medium.otf")
var hi
var lo
var accent
var rim
var t=0.
var delay=0.
var hover=0.
var focus=false
var held=false
var age=99.
var hit=99.
var press=0.
var gleam
var icon=Vector2(83,71)
var academic=false
var smith=false

func _ready():
	host=get_parent()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(720,142)
	pivot_offset=size*.5
	label=host.get_node("Title").text
	subtitle=host.get_node("Description").text
	texture=host.get_node("ChoiceIcon").texture
	host.self_modulate=Color.TRANSPARENT
	for node in ["ParallaxChrome","Title","Description","ChoiceIcon"]:
		if host.has_node(node):host.get_node(node).hide()
	visibility_changed.connect(_refresh_visibility)
	host.button_down.connect(func():
		hit=0.
		held=true
	)
	host.button_up.connect(func():held=false)
	var grad=Gradient.new()
	grad.offsets=PackedFloat32Array([0,.15,.46,.75,1])
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.8),Color(1,1,1,.23),Color(1,1,1,.036),Color.TRANSPARENT])
	gleam=GradientTexture2D.new()
	gleam.gradient=grad
	gleam.width=192
	gleam.height=192
	gleam.fill=GradientTexture2D.FILL_RADIAL
	gleam.fill_from=Vector2(.5,.5)
	gleam.fill_to=Vector2(1,.5)

func _refresh_visibility():
	if not is_visible_in_tree():
		held=false
		t=0.
		self_modulate.a=0.

func present(key):
	kind=key
	var palette=STYLES[key]
	hi=Color(palette[0])
	lo=Color(palette[1])
	accent=Color(palette[2])
	rim=Color(palette[3])
	smith=kind in ["Forge","Dismantle"]
	academic=kind in ["Enchant","Disenchant"]
	delay=.115 if kind in ["Dismantle","Disenchant"] else 0.
	self_modulate.a=0.

func _process(dt):
	if kind=="" or not is_visible_in_tree():return
	dt=minf(dt,.064)
	t+=dt
	var over=host.is_hovered() and not host.disabled
	if over and not focus:age=0.
	focus=over
	hit+=dt
	age+=dt
	hover=move_toward(hover,1. if focus else 0.,6.*dt)
	press=move_toward(press,1. if held else 0.,dt*11.)
	var enter=smoothstep(delay,delay+.52,t)
	self_modulate.a=enter
	position=Vector2(39.*pow(1.-enter,2.)-9.*hover,3.*press)
	scale=(host.size/size)*(.97+.03*enter+.013*hover-.045*press)
	position+=(host.size-size)*.5
	queue_redraw()

func a(c,op):
	return Color(c,clampf(op,0.,1.))
func poly(ps,c):
	draw_colored_polygon(PackedVector2Array(ps),c)
func path(ps,c,width=1.8):
	draw_polyline(PackedVector2Array(ps),c,width,true)
func line(p,q,c,width=1.75):
	draw_line(p,q,c,width,true)
func halo(p,w,h,c,op):
	draw_texture_rect(gleam,Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),false,a(c,op))
func spark(p,r,c):
	if r<.2:return
	halo(p,7*r,7*r,c,.48*c.a)
	var ps=[]
	for i in 8:ps.append(p+Vector2.from_angle(PI*.25*i)*r*(.24 if i%2 else (1.43 if i%4==2 else 1.)))
	poly(ps,c)
func frame(p,x,y):
	var corner=[Vector2(37,0),Vector2(25,11),Vector2(12,11),Vector2(12,23),Vector2(0,35)]
	if academic:corner=[Vector2(51,0),Vector2(20,18),Vector2(0,58)]
	if kind=="Shop":corner=[Vector2(38,0),Vector2(24,12),Vector2(5,12),Vector2(10,32),Vector2(0,60)]
	var pts=[]
	for i in 4:
		for j in corner.size():
			var v=corner[corner.size()-1-j if i%2==0 else j]
			pts.append(p+Vector2((x-v.x)*(-1 if i in [0,3] else 1),(y-v.y)*(-1 if i<2 else 1)))
	return pts
func lettering(font,s,where,n,maxw,c,outline):
	var width=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
	if width>maxw:n=int(n*maxw/width)
	var p=where+Vector2(0,(font.get_ascent(n)-font.get_descent(n))*.5-2.)
	draw_string_outline(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,outline,INK)
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
func chip(p,rad,c,angle):
	var dx=Vector2.from_angle(angle)*rad
	var dy=dx.orthogonal()*.58
	poly([p-dx,p+dy,p+dx*.83,p-dy*1.1],c)
	line(p+dy,p+dx*.83,a(PAPER,c.a*.7),1.)
func coin(p,turn):
	var x=4.+8.*abs(cos(turn))
	draw_set_transform(p,-.13,Vector2(x/12.,1.))
	draw_circle(Vector2.ZERO,12.,Color("b76627"))
	draw_circle(Vector2(0,-2),11.,Color("ffe798"))
	draw_circle(Vector2(0,-2),8.,Color("e49225"))
	chip(Vector2(0,-2),6.,PAPER,PI/2.)
	draw_set_transform(Vector2.ZERO)

func emblem():
	var power=hover*.68+.32
	var phase=fposmod(t,1.37)
	if focus:phase=fposmod(age+.12,1.07)
	if held:phase=hit+.35
	var impact=smoothstep(.22,.38,phase)*(1.-smoothstep(.41,.78,phase))
	var lift=sin(t*2.7)*2.-hover*3.
	var rot=0.
	if smith:
		lift=impact*5.-3.*hover
		rot=.027*impact
	else:rot=.038*sin(t*2.)*power
	var pos=icon+Vector2(0,lift)
	halo(pos,196,171,accent,.43+.25*hover)
	if academic:
		for i in 3:
			var r=56.+4.*i
			var turn=t*(.42+.2*i)+i*2.1
			if kind=="Disenchant":turn=-turn
			draw_arc(pos,r,turn,turn+1.6,52,a(accent,.68),1.55,true)
			spark(pos+Vector2.from_angle(turn)*r,3.+hover*2.,PAPER)
	if kind=="Shop":
		var flight=fposmod((t if not focus else age)*.85,1.)
		var coin_pos=pos+Vector2(-19+flight*45,-20.-45.*sin(PI*flight))
		coin(coin_pos,t*6.8)
	var sz=texture.get_size()*(113./maxf(texture.get_width(),texture.get_height()))
	draw_set_transform(pos,rot,Vector2.ONE*(1.+.065*hover-.057*press))
	draw_texture_rect(texture,Rect2(-sz*.5,sz),false)
	draw_set_transform(Vector2.ZERO)
	if smith:
		var dt=phase-.37
		if dt>0. and dt<.64:
			var f=dt/.64
			var center=pos+Vector2(0,-4)
			halo(center,130,85,accent,(1.-f)*.85)
			spark(center,14.*(1.-f),rim)
			for i in 14:
				var vel=Vector2(88.*cos(i*2.4),-27.-65.*fmod(i*.61,1.))
				var point=center+vel*f+Vector2(0,81*f*f)
				if kind=="Forge":line(point,point+vel*.084,a(rim if i%2 else accent,1.-f),2.3)
				else:chip(point,5.-3.*f,a(rim if i%2 else Color("8c8585"),1.-f),i+.7*t)
	if academic:
		for i in 7:
			var u=fposmod(i*.39+.55*t,1.)
			var vec=Vector2.from_angle(i*2.4+t*.66)
			var r=68.-u*65. if kind=="Enchant" else 7.+61.*u
			spark(pos+vec*r,(2.3+3.*power)*sin(PI*u),PAPER if i%2 else accent)
	if kind=="Shop":spark(pos+Vector2(-4,-13),4.+3.*sin(6.*t),rim)

func _draw():
	if kind=="":return
	var p=size*.5
	var pulse=1.-smoothstep(0.,.39,hit)
	var edge=accent.lerp(rim,.36+.61*hover)
	halo(p,1080,330,INK,.98)
	halo(p,999,265,accent,.17+.18*hover)
	var base=frame(p,362,73)
	poly(base,INK)
	path(base+[base[0]],a(edge,.86),2.)
	var middle=frame(p,355,66)
	var colors=PackedColorArray()
	for pt in middle:
		var color=hi.lerp(lo,clampf((pt.y+pt.x*.042)/142.,0.,1.))
		colors.append(color.lerp(accent,.065*hover+.095*pulse))
	draw_polygon(PackedVector2Array(middle),colors)
	path(middle+[middle[0]],a(edge,.67),1.55)
	var bar=Vector2(160,71)
	for side in [-1,1]:
		var y=side*66.+71.
		line(Vector2(145,y),Vector2(568,y),a(edge,.47),1.5)
		var scan=fposmod(.37*t+side*.22,1.)
		if age<.87:scan=smoothstep(0.,.87,age)
		spark(Vector2(113+scan*538.,y),sin(PI*scan)*(3.+3.*hover),PAPER)
		if smith:
			for x in [30.,690.]:
				var pin=Vector2(x,71+side*38)
				draw_circle(pin,5.,INK)
				draw_circle(pin,3.,edge)
		var end=bar+Vector2(-8,side*52)
		path([bar+Vector2(2,0),end,end+Vector2(14,side*10)],a(edge,.81),1.7)
		var tip=Vector2(650,y)
		path([tip,tip+Vector2(-26,-side*10),tip+Vector2(-108,-side*10)],a(edge,.46),1.35)
	halo(bar,42,124,accent,.19+.14*hover)
	emblem()
	lettering(ink,label,Vector2(187,46),43,438,PAPER.lerp(rim,.45*hover),3)
	lettering(regular,subtitle,Vector2(187,99),24,445,Color("f2e7df"),2)
	for i in 2:
		var pt=Vector2(649+i*12+hover*11.+2.*sin(t*3.),71)
		path([pt+Vector2(-5,-12),pt+Vector2(6,0),pt+Vector2(-5,12)],a(edge,.95-.48*i),3.)
	if pulse>0.:halo(p,800,230,accent,.34*pulse)
