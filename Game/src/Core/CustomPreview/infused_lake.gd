extends Control
# One non-interactive canvas per Lake stage. All choices, modals, timing of
# actions and rewards remain with NInfusedLakeScene and the expedition.
const MID=Vector2(960,540)
const PALE=Color("e3e3f5")
const BLUE=Color("72dbff")
const DARK=Color("03050b")
const AQUA=Color("73ecff")
const PEARL=Color("ecfaff")
const VIOLET=Color("ab90ff")
const TINT={"extra_hp":Color("ff91ca"),"card_swap":Color("b8a2ff"),"cost_efficiency":Color("6fe9ff")}
var display=preload("res://fonts/kreon_bold.ttf")
var sans=preload("res://fonts/jpn/NotoSansCJKjp-Medium.otf")
var glowtex: GradientTexture2D
var kind: String
var t=0.0
var over=0.0
var down=0.0
var bathe: Button
var hero: Texture2D
var title: String
var instruction: PackedStringArray
var accent: Color

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=MID*2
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

func shoreline(button: Button):
	bathe=button
	kind="bathe" if bathe else "narration"

func reward(key: String, icon: Texture2D, caption: String, detail: String):
	kind=key
	accent=TINT[key]
	hero=icon
	title=caption
	instruction=detail.split("\n")
	t=-.18
	self_modulate.a=0.

func _process(dt):
	if not is_visible_in_tree():return
	if hero:
		# A cold card texture upload shouldn't skip the emergence.
		t+=minf(dt,.064) if t<1.1 else dt
		self_modulate.a=e(0.,.32)
	else:
		t+=dt
	if bathe:
		over=move_toward(over,1. if bathe.is_hovered() and not bathe.disabled else 0.,dt*5.7)
		down=move_toward(down,1. if bathe.button_pressed else 0.,dt*9.5)
	queue_redraw()

func _draw():
	if hero:
		reward_stage()
		return
	water_motes()
	if bathe:
		if bathe.visible and bathe.modulate.a>.14:bath_button(bathe,over,down)
	elif kind=="narration":
		var q=Vector2(1413,608)
		spray(q,t,BLUE,1.0)
		for j in 4:ripple(q,(t-.19*j)*.4,435-j*35,AQUA,.97)

func reset():
	draw_set_transform(Vector2.ZERO)

func place(p,k=1.,angle=0.):
	draw_set_transform(p,angle,Vector2.ONE*k)

func picture(texture,p,box,alpha=1.):
	var dims=texture.get_size()
	var extent=dims*minf(box.x/dims.x,box.y/dims.y)
	draw_texture_rect(texture,Rect2(p-extent*.5,extent),false,a(Color.WHITE,alpha))

func a(c,alpha):
	return Color(c,clampf(alpha,0,1))

func halo(p,w,h,c,op):
	if op>.001 and w>0 and h>0: draw_texture_rect(glowtex,Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),false,a(c,op))

func curve01(x):
	return smoothstep(0.,1.,clampf(x,0.,1.))

func e(start,dur=.35):
	return curve01((t-start)/dur)

func peak(start,dur=.6):
	return pow(1.0-clampf((t-start)/dur,0.,1.),2) if t>=start else 0.

func wave(speed=3.,phase=0.):
	return .5+.5*sin(t*speed+phase)

func pol(p,r,an):
	return p+Vector2.from_angle(an)*r

func line(p,q,c,w=2):
	if c.a>.001: draw_line(p,q,c,w,true)

func path(ps,c,w=2):
	if c.a>.001:draw_polyline(PackedVector2Array(ps),c,w,true)

func poly(ps,c,edge=Color.TRANSPARENT,w=1.6):
	if c.a>.001: draw_colored_polygon(PackedVector2Array(ps),c)
	if edge.a>.001: path(ps+[ps[0]],edge,w)

func dot(p,r,c):
	if r>.1:draw_circle(p,r,c,true,-1,true)

func arc(p,r,ang,span,c,w=2):
	if r>.01 and abs(span)>.001:draw_arc(p,r,ang,ang+span,clampi(int(abs(span)*r/3),8,166),c,w,true)

func star(p,r,c):
	if r<1.6:return
	halo(p,r*5,r*4,c,.42*c.a)
	var ps=[]
	for i in 8:ps.append(pol(p,r*(.24 if i%2 else (1.3 if i%4==2 else 1.)),i*PI/4))
	poly(ps,c)

func gem(p,r,c,sy=1.3):
	if r<1.0:return
	var m=Vector2(r,0)
	var n=Vector2(0,r*sy)
	poly([p-n,p+m,p+n,p-m],c,a(c.lightened(.5),c.a),1.)
	poly([p-n,p,p-m],a(Color.WHITE,c.a*.45))
	poly([p+n,p,p+m],a(DARK,c.a*.65))

func cut(p,w,h,k):
	var x=w/2.
	var y=h/2.
	return [p+Vector2(-x+k,-y),p+Vector2(x-k,-y),p+Vector2(x,-y+k),p+Vector2(x,y-k),p+Vector2(x-k,y),p+Vector2(-x+k,y),p+Vector2(-x,y-k),p+Vector2(-x,-y+k)]

func txt(s,p,n,col):
	var font=sans
	var sz=int(n*2)
	var len=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var pos=Vector2(-len*.5,(font.get_ascent(sz)-font.get_descent(sz))*.5-1)
	draw_set_transform(p,0,Vector2(.5,.5))
	draw_string(font,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
	draw_set_transform(Vector2.ZERO)

func part(p,n,c,rad,dt,life=.7):
	if dt<0 or dt>=life:return
	var v=dt/life
	for i in n:
		var b=i*2.399
		var q=pol(p,rad*(.18+.82*(1-pow(1-v,3)))*(.6+.4*sin(i*8.15)),b)+Vector2(0,23*v*v)
		star(q,(1-v)*(3+i%5),a(c,1-v))

func drift(p,w,h,c,count,speed=1.,op=.8):
	for i in count:
		var f=fposmod(t*speed*(.25+.13*sin(i*4.4))+i*.618,1)
		var q=p+Vector2((sin(i*7.7)*.46+sin(i+5*f)*.04)*w,(.5-f)*h)
		dot(q,1.+i%3,a(c,sin(f*PI)*op))
		halo(q,16,13,c,sin(f*PI)*op*.4)

func arrow(p,dir,col,sz=8,w=2):
	path([p-Vector2(dir*sz*.46,sz),p+Vector2(dir*sz*.46,0),p+Vector2(-dir*sz*.46,sz)],col,w)

func face(s,p,n,col=PALE,stroke=2):
	var sz=int(n*2)
	var z=display.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz)
	var pos=Vector2(-z.x*.5,(display.get_ascent(sz)-display.get_descent(sz))*.5-2)
	draw_set_transform(p,0,Vector2(.5,.5))
	if stroke:draw_string_outline(display,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,stroke*2,a(DARK,col.a*.87))
	draw_string(display,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
	draw_set_transform(Vector2.ZERO)

func ellipse(p,rx,ry,col,width=1.5,ang=0.,span=TAU):
	if rx<1 or ry<.3 or col.a<.004:return
	var pts=PackedVector2Array()
	var steps=clampi(int(span*rx*.15),16,165)
	for j in steps+1:
		var b=ang+span*j/steps
		pts.append(p+Vector2(rx*cos(b),ry*sin(b)))
	draw_polyline(pts,col,width,true)

func ripple(p,amount,rad,col,force):
	if amount<=0. or amount>=1.:return
	var f=1.-pow(1.-amount,2.)
	var r=rad*f
	var op=force*pow(1-amount,1.3)*clamp(amount*18.,0.,1.)
	ellipse(p,r,.205*r,a(col,op*.16),10.)
	ellipse(p,r,.205*r,a(col,op*.54),2.)
	for i in [0.,PI]:
		ellipse(p,r*.91,.184*r,a(PEARL,op*.72),1.6,i+.32+amount,1.65)
		ellipse(p,r*1.04,.214*r,a(AQUA,op*.62),1.4,i+1.6-.61*amount,.98)
	halo(p,r*2.15,r*.56,col,op*.38)

func water_motes():
	for i in 41:
		var j=fposmod(i*.618+t*(.073+.025*sin(i*1.8)),1.)
		var p=Vector2(350+fmod(i*759.,1524.)+sin(i+5*j)*26,680+sin(7.7*i)*210-j*116)
		var c=AQUA.lerp(VIOLET,wave(.8,i))
		var l=sin(j*PI)*(.4+.49*wave(2.6,i*5.2))
		halo(p,32,28,c,l*.62)
		dot(p,1.+i%3*.55,a(PEARL,l))
	for i in 6:
		var p=Vector2(460+fmod(i*887,1339),647+fmod(i*73,360))
		ripple(p,fposmod(.38*t+i*.61,1.),118.+sin(i)*33,AQUA,.47)

func fall(p,k,c,light):
	# A split blue, violet and moonlit tear suspended above the waterline.
	var b=p+Vector2(0,6)*k
	var q=p+Vector2(0,-29)*k
	var left=p+Vector2(-16,3)*k
	var right=p+Vector2(16,3)*k
	var bottom=p+Vector2(0,23)*k
	var l=p+Vector2(-13,15)*k
	var r=p+Vector2(13,15)*k
	halo(p,90*k,104*k,c,.56*light)
	poly([q,right,r,bottom,l,left],Color("14335e"),a(c,.86*light),1.9)
	poly([q,left,b],a(Color("7adfff"),.94*light))
	poly([q,b,right],a(Color("318bff"),.95*light))
	poly([left,l,bottom,b],a(Color("499cff"),.91*light))
	poly([b,bottom,r,right],a(Color("995bfc"),light))
	poly([q,q.lerp(left,.74),b-Vector2(2,5)*k],a(Color.WHITE,.79*light))
	path([left,l,bottom,r,right],a(c,light),1.7)
	star(q.lerp(left,.61),5*k,a(PEARL,light))

func bath_button(b,h,hit):
	var center=b.position+b.size*.5
	var z=(1.+.018*h-.065*hit)*(.94+.06*e(1.47,.47))
	var p=center+Vector2(0,20*(1.-e(1.45,.49)))
	var width=b.size.x*z
	var col=AQUA.lerp(PEARL,.12+.5*h)
	halo(p,775,300,DARK,.87)
	halo(p,545,164,BLUE,.14+.23*h)
	var frame=cut(p,width+15,122*z,26)
	poly(frame,Color("060d1ae8"),a(VIOLET,.64+.17*h),1.6)
	var pts=cut(p,width,107*z,21)
	var hi=Color("142843").lerp(Color("214267"),h)
	var lo=Color("060d20")
	draw_polygon(PackedVector2Array(pts),PackedColorArray([hi,hi,hi,lo,lo,lo,lo,hi]))
	path(pts+[pts[0]],a(col,.83),1.7)
	for s in [-1,1]:
		var anchor=p+Vector2(s*(width*.5-5),0)
		for j in [-1,1]:
			var vertex=anchor-Vector2(s*20,j*(53*z-5))
			path([anchor-Vector2(0,j*26),vertex,vertex-Vector2(s*(32+60*h),0)],a(col,.88),2.)
			gem(vertex-Vector2(s*(42+60*h),0),3.7,col,1.)
		gem(anchor+Vector2(5*s,0),6.4,col)
		var w=p+Vector2(0,s*53*z)
		halo(w,275,14,AQUA,.19+.25*h)
		star(w+Vector2(s*(-118+236*wave(1.94)),0),2.+3*h,PEARL)
	var mark=p-Vector2(114,1)
	var dy=sin(3*t)*2.1-h*5+hit*6
	for i in 2:
		ellipse(mark+Vector2(0,25),39-i*10,8-i*2,a(AQUA,.55-.18*i),1.65)
	ripple(mark+Vector2(0,25),fposmod(t*.88,1.),54,AQUA,.78)
	fall(mark+Vector2(0,-6+dy),1.02+.11*h,col,1.)
	line(p+Vector2(-51,-31),p+Vector2(-51,31),a(BLUE,.42),1.2)
	face("Bathe",p+Vector2(45,0),50*z,PEARL.lerp(col,h*.69),3)
	for j in 2:arrow(p+Vector2(153+j*12+h*6,0),1,a(col,.9-j*.42),12,2.7)

func spray(p,dt,c,speed):
	if dt<0 or dt>1.45:return
	for i in 55:
		var life=.5+.76*fmod(i*.618,1.)
		var f=dt/life
		if f>=1.:continue
		var side=-1. if i%2==0 else 1.
		var v=(.17+.83*fmod(i*.723,1.))
		var q=p+Vector2(side*f*233*v,-(123.+158.*sin(i*4.4))*(4.*f*(1.-f)))*speed
		var r=(1-f)*(.8+3.6*fmod(i*.763,1.))
		halo(q,r*7,r*7,c,.56*(1.-f))
		dot(q,r,a(c.lerp(PEARL,v),1.-f))
		if i%6==0:star(q,r*2.4,PEARL)

func reward_stage():
	var shade=e(0,.45)
	var reveal=e(.12,.89)
	var intro=1.-reveal
	var shine=peak(.52,1.3)
	var c=accent
	# Leave the existing action bounds clear. Continue sits below the HP panel.
	var health=kind=="extra_hp"
	var half_height=284. if health else 329.
	var p=Vector2(960,(538. if health else 503.)+intro*22.)
	draw_rect(Rect2(Vector2.ZERO,MID*2),a(Color("030716"),shade*.46))
	halo(p,1658,1211,DARK,.96)
	var w=876.
	poly(cut(p,w+16,half_height*2.+16.,46),Color("040815ad"),a(c,.28),1.2)
	var pts=cut(p,w,half_height*2.,41)
	var high=Color("111930ef").lerp(a(c,.94),.038)
	var low=Color("050715f8")
	draw_polygon(PackedVector2Array(pts),PackedColorArray([high,high,high,low,low,low,low,high]))
	path(pts+[pts[0]],Color("425275"),1.45)
	for x in [-1,1]:
		for y in [-1,1]:
			var q=p+Vector2(x*431,y*(half_height-7.))
			var n=q-Vector2(39*x,0)
			path([n-Vector2(x*(60.+64.*reveal),0),n,q-Vector2(0,39*y),q-Vector2(0,104*y)],a(c,.75),1.85)
			gem(q-Vector2(30*x,30*y),5.5,c,1.)
			gem(q-Vector2(39*x,39*y),2.6,c,1.)
	var at=p-Vector2(0,102. if health else 139.)
	var surface=at+Vector2(0,134)
	halo(at,824,492,c,.14+.04*wave(2.6)+.45*shine)
	drift(at,604,278,c,43,.74,.72)
	for s in [-1,1]:
		var radius=158.+6.*wave(2.2,s)
		var rot=0. if s==1 else PI
		arc(at,radius,rot-.69,.98,a(c,.37),1.35)
		for j in 3:
			var aa=rot+.32+j*.103
			gem(pol(at,radius,aa),5.-j,a(c,.86-j*.18),1.)
		for j in 2:
			var b=rot-.72+j*.15
			star(pol(at,radius,b),4.+3.*wave(4.,j*PI),a(PEARL,.87))
	ripple(surface,t*.56,289,c,1.)
	ripple(surface,(t-.32)*.49,303,BLUE,.95)
	for i in 2:ripple(surface,fposmod(.41*t+.5*i,1.),179,c,.54)
	spray(surface,t-.135,c,.79)
	var bounce=peak(.43,1.04)*sin((t-.43)*12.)
	var hero_pos=at+Vector2(0,112.*intro-14.*bounce+3.*sin(2.7*t))
	var zoom=(.43+.57*reveal+.11*bounce)
	var spin=0.
	if kind=="extra_hp":
		for when in [.74,1.18,2.52,2.96]:
			zoom+=.108*peak(when,.41)
			var pct=(t-when)/.76
			if pct>=0 and pct<1.:
				ellipse(at,100+pct*143,84+pct*108,a(c,(1.-pct)*.66),1.6)
				halo(at,406,341,c,.36*peak(when,.48))
	elif kind=="card_swap":
		spin=-.43*intro+.047*sin(2.61*t)
		for side in [0.,PI]:
			var ang=side+4.1*reveal+.46*t
			var col=VIOLET if side==0. else AQUA
			for i in 15:
				var pos=pol(at,132.+61.*intro,ang-i*.068)
				dot(pos,4.2-i*.23,a(col,1.-i*.059))
				if i==0:star(pos,8.,PEARL)
	else:
		for i in 3:
			var u=fposmod(t*.6+i*.333,1.)
			var q=at+Vector2(100.*sin(5.*u+i*2.9)*(1.-u),115.-232.*u)
			halo(q,49,60,BLUE,.6)
			gem(q,3.+4.*u,AQUA,1.6)
		star(at-Vector2(0,104),13*wave(4.5),Color.WHITE)
	place(hero_pos,zoom,spin)
	picture(hero,Vector2.ZERO,Vector2(262,237),e(.08,.38))
	reset()
	part(at,42,c,226,t-.55,1.15)
	star(hero_pos+Vector2(62,-77),4.+9.*pow(wave(4.),4.),a(PEARL,reveal))
	var h=p+Vector2(0,(90. if health else 53.)+14*(1.-reveal))
	var space=display.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,53).x*.5+44
	for s in [-1,1]:
		var edge=h+Vector2(s*space,0)
		line(edge,h+Vector2(s*354,0),a(c,.51),1.3)
		gem(edge,5.3,c,1.)
	face(title,h,53,a(PEARL,e(.23,.44)),3)
	var info=p+Vector2(0,169. if health else 132.)
	if kind=="extra_hp":
		face(instruction[0],info,39,a(c,e(.38,.47)),2)
	else:
		for i in instruction.size():
			txt(instruction[i],info+Vector2(0,38*i-19),26,a(PALE,e(.38+.06*i,.47)))
