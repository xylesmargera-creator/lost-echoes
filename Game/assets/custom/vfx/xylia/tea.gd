extends Control

# The C# visit owns the board. Only accepted moves drive this presentation.
const APPEAR=preload("res://assets/custom/audio/card_rewards/appear.wav")
const DEAL=preload("res://assets/custom/audio/interaction/card_release.wav")
const KEEP=preload("res://assets/custom/audio/interaction/reward.wav")
const MISS=preload("res://assets/custom/audio/interaction/ui_deny.wav")
const FINISH=preload("res://assets/custom/audio/boons/find.wav")
const stage_fx=preload("res://assets/custom/vfx/xylia/tea_stage.gdshader")
const foil=preload("res://assets/custom/vfx/xylia/foil.gdshader")
const mist=preload("res://assets/custom/vfx/xylia/steam.gdshader")
const serif=preload("res://fonts/spectral_bold.ttf")
const plain=preload("res://fonts/kreon_bold.ttf")
const INK=Color("120d37")
const PEARL=Color("fff3db")
const GOLD=Color("f9cb84")
const ROSE=Color("ff91bb")
const MINT=Color("77defd")
const C=Vector2(960,540)
const SIZE=Vector2(154,216)
var cn
var table
var entry
var panel
var beneath
var back
var bg
var faces=[]
var homes=[]
var vapor=[]
var wisp
var heart
var petal
var t=0.
var age=-1.
var held=-1
var over=-1
var limitless=false
var deals=0
var pairs=[]
var winners=[]
var remaining=3
var total=3
var spend=-10.
var finish=-1.
var finale=-1.
var fade=0.
var flash=0.
var goal=Vector2(1088,496)

func ink(c,alpha):
	return Color(c,clampf(alpha,0.,1.))

func svg(d):
	var im=Image.new()
	im.load_svg_from_string(d,2.)
	return ImageTexture.create_from_image(im)

func shader(obj,code):
	var m=ShaderMaterial.new()
	m.shader=code
	obj.material=m
	return m

func attach(root):
	cn=root
	var chest_button=root.get_node("Continue")
	chest_button.size=Vector2(686.,108.)
	chest_button.pivot_offset=Vector2.ZERO
	var cta=preload("res://assets/custom/vfx/xylia/treasure.gd").new()
	chest_button.add_child(cta)
	cta.activate()
	panel=root.get_node("MatchPanel")
	table=root.get_node("MatchBackground")
	entry=root.get_node("XyliaArt")
	bg=shader(table,stage_fx)
	bg.set_shader_parameter("table",true)
	shader(entry,stage_fx)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1920,1080)
	beneath=Control.new()
	beneath.mouse_filter=Control.MOUSE_FILTER_IGNORE
	beneath.size=size
	cn.add_child(beneath)
	cn.move_child(beneath,panel.get_index())
	beneath.draw.connect(underlay)
	var gr=Gradient.new()
	gr.offsets=PackedFloat32Array([0,.08,.28,.54,.87,1])
	gr.colors=PackedColorArray([Color.WHITE,ink(Color.WHITE,.88),ink(Color.WHITE,.47),ink(Color.WHITE,.16),ink(Color.WHITE,.015),Color.TRANSPARENT])
	wisp=GradientTexture2D.new()
	wisp.gradient=gr
	wisp.width=256
	wisp.height=256
	wisp.fill=GradientTexture2D.FILL_RADIAL
	wisp.fill_from=Vector2(.5,.5)
	wisp.fill_to=Vector2(1,.5)
	petal=svg("""<svg width="96" height="62" xmlns="http://www.w3.org/2000/svg"><defs><linearGradient id="l" x1="0" x2="1" y1="0" y2="0.7"><stop stop-color="#fff5ec"/><stop offset="0.38" stop-color="#ffceeb"/><stop offset="0.8" stop-color="#eb88c7"/><stop offset="1" stop-color="#ae62c1"/></linearGradient></defs><path fill="url(#l)" d="M3 19 Q9 0 42 6 Q74 8 93 47 Q68 41 42 53 Q8 67 5 35 L14 28 Z"/><path fill="#fff5ff" opacity="0.67" d="M6 17 Q18 -1 52 9 Q82 21 93 47 Q65 6 6 17"/><path fill="#bb5aa6" opacity=".37" d="M14 28 Q45 14 93 47 Q52 25 14 28"/></svg>""")
	heart=svg("""<svg width="80" height="80" xmlns="http://www.w3.org/2000/svg"><defs><linearGradient id="j" x1="0" x2="0.22" y1="0" y2="1"><stop stop-color="#ffdfef"/><stop offset=".36" stop-color="#ff81ab"/><stop offset=".75" stop-color="#df306a"/><stop offset="1" stop-color="#971555"/></linearGradient></defs><path fill="url(#j)" stroke="#ffd99d" stroke-width="4" d="M40 73 Q1 42 4 25 C7 3 31 5 40 20 C53 3 76 9 76 27 Q76 44 40 73Z"/><path fill="#ffb5b3" d="M40 65L13 34L31 43L40 28L53 42L68 32Z" opacity=".52"/><path fill="#fff" d="M12 30Q11 14 27 16L20 21L19 28Z"/></svg>""")
	for spot in [Vector3(1089,501,119),Vector3(427,682,114),Vector3(1257,630,99),Vector3(706,752,105),Vector3(137,610,204),Vector3(1810,373,183),Vector3(231,381,138)]:
		var steam=ColorRect.new()
		steam.mouse_filter=Control.MOUSE_FILTER_IGNORE
		steam.size=Vector2(spot.z,spot.z*1.41)
		steam.position=Vector2(spot.x-spot.z*.5,spot.y-spot.z*1.41)
		shader(steam,mist)
		beneath.add_child(steam)
		vapor.append(steam)
	for i in 16:
		var btn=panel.get_node("Card"+str(i))
		var art=btn.get_node("Back")
		back=art.texture
		homes.append(btn.position)
		faces.append({"btn":btn,"art":art,"mat":shader(art,foil),"lift":0.0,"gloss":-10.0,"click":-10.})
		btn.mouse_entered.connect(hover.bind(i))
		btn.mouse_exited.connect(leave.bind(i))
	panel.get_node("Heading").self_modulate.a=0.
	panel.get_node("Attempts").self_modulate.a=0.
	set_process(true)

func hover(i):
	if !faces[i].btn.disabled:
		over=i
		faces[i].gloss=t

func leave(i):
	if over==i: over=-1

func sound(stream,gain,pitch=1.):
	var player=AudioStreamPlayer.new()
	player.bus="SFX"
	player.stream=stream
	player.volume_linear=gain
	player.pitch_scale=pitch
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()

func deal(limit):
	age=0.
	total=limit
	remaining=total
	cn.move_child(entry,table.get_index())
	entry.show()
	sound(APPEAR,.7,.85)

func settle():
	age=2.1
	entry.hide()
	deals=8
	for i in 16:
		faces[i].btn.position=homes[i]
		faces[i].btn.rotation=0.

func restore_board(limit,used,first,unlimited,done,won):
	settle()
	held=first
	over=-1
	limitless=unlimited
	total=limit
	remaining=maxi(0,limit-used)
	spend=-10.
	pairs.clear()
	winners.clear()
	for art in won:
		winners.append({"a":0,"b":0,"idx":winners.size(),"art":art,"t":t-4.})
	finish=-1.
	finale=finish
	# A restored end state must stay complete even on a newly created scene at t=0.
	if done:
		t=maxf(5.,t)
		finish=t-2.
		finale=finish
	fade=1. if done else 0.
	var cont=cn.get_node("Continue")
	cont.mouse_filter=Control.MOUSE_FILTER_STOP
	cont.modulate.a=1.

func tap(i,first,is_pair,art,used):
	if age<1.7:settle()
	faces[i].click=t
	over=-1
	held=i if first<0 else -1
	if first>=0:
		pairs.append({"a":first,"b":i,"t":t,"seen":false,"paid":false,"match":is_pair,"art":art,"left":maxi(0,total-used),"flight":false,"arrived":false})

func origin(i):
	return panel.position+homes[i]+SIZE*.5

func seat(i):
	if limitless or winners.size()>total:
		return Vector2(365.+(i%2)*120.,305.+floori(i/2.)*178.)
	var gap=minf(187.,710./maxf(1.,total-1.))
	return Vector2(422.,578.+(i-(total-1)*.5)*gap)

func quad(p1,p2,pc,v):
	return p1.lerp(pc,v).lerp(pc.lerp(p2,v),v)

func jump(p0,p1,v,side):
	return quad(p0,p1,(p1+p0)*.5+Vector2(30.*side,-210.+side*45.),v)

func arrive(i):
	var u=clampf((age-.12-i*.047)/.74,0.,1.)
	return 1.-pow(1.-u,3.)+sin(PI*u)*.077

func _process(delta):
	if !cn:return
	t+=delta
	flash=0.
	if age>=0.:
		var prev=age
		age+=delta
		if prev<1.70 and age>=1.70:settle()
		if deals<8 and age>.21+deals*.093:
			sound(DEAL,.19,.86+deals*.045)
			deals+=1
		if age<.87:
			entry.material.set_shader_parameter("curtain",age/.86)
			entry.material.set_shader_parameter("shine",1.-smoothstep(.0,.71,age))
		else: entry.hide()
	if entry.visible: entry.material.set_shader_parameter("time",t)
	for i in vapor.size():
		var v=vapor[i]
		var alpha=(1.-smoothstep(.0,.30,age)) if i<4 else smoothstep(.3,1.,age)
		v.visible=alpha>.01
		v.modulate.a=alpha
		if v.visible:v.material.set_shader_parameter("time",t+i*6.12)
	if age<0.:
		beneath.queue_redraw()
		queue_redraw()
		return
	if !panel.visible and finale<0.:finale=t
	if finale>=0.:
		var wait=1.17 if !winners.is_empty() else .10
		if t-finale>=wait and finish<0.:
			finish=t
			if winners.size()>0:sound(FINISH,.34)
		if finish>=0.:fade=smoothstep(.04,.77,t-finish)
		var cont=cn.get_node("Continue")
		cont.modulate.a=smoothstep(.71,1.12,t-finale-wait)
		cont.mouse_filter=Control.MOUSE_FILTER_IGNORE if cont.modulate.a<.6 else Control.MOUSE_FILTER_STOP
	for p in pairs:
		var d=t-p.t
		if d>.225 and !p.seen:
			p.seen=true
		if d>.35 and !p.paid:
			p.paid=true
			spend=t
			remaining=p.left
			if !p.match:sound(MISS,.32,.81)
		if d>.68 and p.match and !p.flight:
			p.flight=true
			p.idx=winners.size()
			winners.append(p)
			sound(APPEAR,.31,.8)
		if d>1.49 and p.match and !p.arrived:
			p.arrived=true
			sound(KEEP,.35)
		if p.match:
			flash=maxf(flash,smoothstep(.25,.68,d)*(1.-smoothstep(.72,1.30,d)))
	while !pairs.is_empty() and t-pairs[0].t>1.6:pairs.pop_front()
	bg.set_shader_parameter("time",age)
	bg.set_shader_parameter("shine",flash*.57)
	bg.set_shader_parameter("finish",fade)
	for i in 16:
		var b=faces[i]
		var btn=b.btn
		if !btn.visible: continue
		var art=b.art
		var u=arrive(i)
		var lif=1. if i==over or i==held else 0.
		var yes=0.
		var no=0.
		var d=t-b.click
		for p in pairs:
			if p.a!=i and p.b!=i:continue
			var dt=t-p.t
			if dt>1.15:continue
			if p.match:
				yes=smoothstep(.26,.65,dt)
				lif=1.
			else:
				no=smoothstep(.32,.44,dt)*(1.-smoothstep(.59,.87,dt))
		b.lift=lerpf(b.lift,lif,1.-exp(-delta*17.))
		var bounce=sin(PI*clampf(d/.37,0.,1.))
		var tilt=1.-btn.scale.x
		var turn=tilt*(-1. if art.texture==back else 1.)
		btn.z_index=4 if b.lift>.12 else 0
		art.pivot_offset=SIZE*.5
		var h=b.lift
		art.position=Vector2(sin(53.*t)*no*7.,-h*6.-bounce*9.)
		art.rotation=.036*no*sin(41.*t)+.052*turn-.033*h
		art.scale=Vector2.ONE*(1.+h*.061+bounce*.084)
		var shine=maxf(t-b.gloss,0.)
		var gleam=-1.
		if shine<.59: gleam=shine*3.-.22
		if d<.65: gleam=d*2.9-.48
		var da=age-1.09-(i%4)*.078-floori(i/4.)*.071
		if da>=0. and da<.51:gleam=da*3.4-.23
		if age<1.70:
			var start=goal+Vector2(0.,14.)
			var dest=origin(i)
			var ang=(1.-u)*(3.22+i*.247)
			var midway=start.lerp(dest,u)+Vector2.from_angle(ang)*sin(u*PI)*310.
			btn.position=midway-panel.position-SIZE*.5
			btn.rotation=(1.-u)*(-2.85+.22*(i%4))
			var sc=maxf(.01,u)
			art.scale*=Vector2(sc*maxf(.07,absf(cos(ang))),sc)
			turn=sin(ang)
			if age>1.66:btn.position=homes[i];btn.rotation=0.
		b.mat.set_shader_parameter("front",art.texture!=back)
		b.mat.set_shader_parameter("roll",turn)
		b.mat.set_shader_parameter("active",h)
		b.mat.set_shader_parameter("yes",yes)
		b.mat.set_shader_parameter("miss",no)
		b.mat.set_shader_parameter("gleam",gleam)
		b.mat.set_shader_parameter("fade",smoothstep(.01,.37,u))
	beneath.queue_redraw()
	queue_redraw()

func glow(layer,p,wh,col,k):
	if k>0.001:layer.draw_texture_rect(wisp,Rect2(p-wh*.5,wh),false,ink(col,k))

func halo(p,w,h,col,k):
	glow(self,p,Vector2(w,h),col,k)

func twinkle(p,r,k,col):
	if k<.003 or r<1.6:return
	halo(p,7*r,7*r,col,k*.53)
	for q in [0.,PI*.5]:
		var axis=Vector2.from_angle(q)*r
		var m=axis.orthogonal()*.115
		draw_colored_polygon(PackedVector2Array([p+axis,p+m,p-axis,p-m]),ink(PEARL,k))
	draw_circle(p,maxf(.7,.14*r),ink(Color.WHITE,k))

func gem(p,r,k,col):
	var dx=Vector2(r,0)
	var dy=Vector2(0,1.36*r)
	draw_colored_polygon(PackedVector2Array([p-dx,p-dy,p+dx,p+dy]),ink(col,k))
	draw_colored_polygon(PackedVector2Array([p-dx,p-dy,p+dx,p]),ink(PEARL,k*.86))

func legend(p,msg,f,sz,c,k):
	if k<=0.:return
	var pt=p-Vector2(550.,-sz*.32)
	draw_string_outline(f,pt,msg,HORIZONTAL_ALIGNMENT_CENTER,1100.,sz,5,ink(INK,k*.85))
	draw_string(f,pt,msg,HORIZONTAL_ALIGNMENT_CENTER,1100.,sz,ink(c,k))

func filigree(p,space,w,k):
	for side in [-1,1]:
		var a=p+Vector2(space*side,0)
		var b=a+Vector2(w*side,0)
		var points=PackedVector2Array()
		for j in 35:
			var u=float(j)/34.
			points.append(a.lerp(b,u)+Vector2(0.,sin(u*TAU)*sin(u*PI)*7.))
		draw_polyline(points,ink(GOLD,k*.77),1.7,true)
		draw_line(a,b,ink(PEARL,k*.68),1.1,true)
		gem(a,4.,k,GOLD)
		gem(b,3.,k,GOLD)
		twinkle(a.lerp(b,.5+.47*sin(t*1.4)),10.,k*.93,GOLD)

func underlay():
	if age<0.:return
	for i in 16:
		var b=faces[i]
		if !panel.visible or !b.btn.visible:continue
		var pos=panel.position+b.btn.position+SIZE*.5
		var a=smoothstep(.15,.55,arrive(i))
		var boost=b.lift
		glow(beneath,pos+Vector2(0,10.),Vector2(306.,373.),Color("050725"),a*.9)
		glow(beneath,pos,Vector2(335.,380.),GOLD,(boost*.8+flash*.18)*a)
		if a>.6 and age<1.53:
			glow(beneath,pos,Vector2(320.,355.),MINT,maxf(0.,1.-arrive(i))*.7)
		if b.lift>.01:
			glow(beneath,pos+Vector2(0,103.),Vector2(206.,45.),GOLD,boost*.93)
	if age<1.37:
		glow(beneath,goal,Vector2(620.,620.),PEARL,1.-smoothstep(.0,1.21,age))

func fall(p,rad,ang,k,col,lit):
	if k<.01 or rad<.9:return
	draw_set_transform(p,ang,Vector2(rad*.0208,rad*.02*(.1+.9*absf(sin(ang*1.64)))))
	draw_texture(petal,Vector2(-48,-31),ink(col,k))
	draw_set_transform(Vector2.ZERO)
	if lit:halo(p,rad*5,rad*4,ROSE,.25*k)

func garden():
	var fade_in=1.-smoothstep(.0,.68,age)
	for i in 13:
		var a=i*77.319
		var u=fposmod(t*(.062+.011*(i%7))+a,1.)
		var x=fposmod(a*667.-u*472.+sin(a+u*7.)*94.,2070.)-75.
		var ang=a+u*(8.+fmod(a,7.))
		var p=Vector2(x,u*1250.-98.+43.*sin(ang))
		var k=lerpf(smoothstep(593.,682.,absf(x-965.))*.68,.95,fade_in)
		if age<0. and p.distance_to(Vector2(843,425))<165.:k*=.08
		fall(p,5.+float(i%5)*3.15,ang,.90*k,Color("d4d7ff") if i%3==0 else Color.WHITE,i%6==0)
	if fade_in>.01:
		for pt in [Vector2(1088,501),Vector2(1134,498),Vector2(708,750),Vector2(1690,311),Vector2(1124,536),Vector2(1380,828),Vector2(1178,712)]:
			var lit=pow(maxf(.0,sin(t*3.4+pt.x*.19)),8.)
			twinkle(pt,(6.+12.*lit)*(.32 if pt.y<410 and pt.x<1000 else 1.),lit*fade_in,GOLD)
	if age<0.:return
	for i in 15:
		var arg=i*17.134
		var u=clampf((age-.025*i)/1.17,0.,1.)
		var r=62.+1260.*pow(u,.93)
		var v=Vector2.from_angle(arg-u*2.7)
		var p=goal+v*Vector2(1.,.80)*r
		fall(p,9.+u*float(i%7)*7.,arg-9.*u,sin(u*PI),Color.WHITE,true)
	for i in 17:
		var theta=i*2.311+t*.057
		var w=sin(i*66.34+t*1.57)
		var pt=C+Vector2.from_angle(theta)*Vector2(430.+(i%9)*84.,514.+(i%7)*44.)
		twinkle(pt,4.+(i%5)*2.,pow(maxf(0.,w),3.)*.86*smoothstep(.28,1.,age),MINT if i%2 else ROSE)

func watch(k):
	var p=Vector2(1491.,486. if total>3 else 548.)
	var beat=maxf(.0,1.-(t-spend)/.52)
	var z=1.+.069*sin(beat*PI)
	var r=105.*z
	halo(p,453.,427.,Color("090625"),k*.87)
	halo(p,382.,368.,ROSE,k*(.22+beat*.55))
	draw_arc(p+Vector2(0.,-r-18.),17.,0.,TAU,50,ink(GOLD,k),3.,true)
	draw_circle(p,r+5.,ink(INK,k*.93))
	for q in [[r+4.,3.,GOLD],[r-2.,1.4,PEARL],[r-21.,1.,GOLD],[r-25.,1.,GOLD]]:
		draw_arc(p,q[0],0.,TAU,130,ink(q[2],k*.88),q[1],true)
	for i in 60:
		var dir=Vector2.from_angle(i*TAU/60.-PI*.5)
		draw_line(p+dir*(r-7.),p+dir*(r-(18. if i%5==0 else 12.)),ink(GOLD,k*(.97 if i%5==0 else .44)),2.3 if i%5==0 else 1.4,true)
	var f=(float(remaining)+smoothstep(.0,.88,beat))/maxi(total,1)
	if f>.001:
		draw_arc(p,r-14.,-PI*.5,TAU*f-PI*.5,128,ink(ROSE,.49*k),9.,true)
		draw_arc(p,r-14.,-PI*.5,TAU*f-PI*.5,128,ink(PEARL,.86*k),1.9,true)
		twinkle(p+Vector2.from_angle(TAU*f-PI*.5)*(r-14.),14.,k,ROSE)
	legend(p+Vector2(0,-17.),str(remaining),serif,int(72.*z),PEARL,k)
	legend(p+Vector2(0,32.),"TRY LEFT" if remaining==1 else "TRIES LEFT",plain,20,GOLD,k)
	if total>3:
		var sigil=p+Vector2(0.,228.)
		halo(sigil,322.,155.,INK,k*.84)
		legend(sigil+Vector2(0.,-13.),"Wonder’s Favor",plain,26,PEARL,k)
		legend(sigil+Vector2(0.,21.),"+1 TRY" if total==4 else "+2 TRIES",plain,20,GOLD,k)
		filigree(sigil+Vector2(0.,20.),48.,40.,k)
	for j in total:
		var pt=p+Vector2((j-(total-1)*.5)*39.,141.)
		var alive=j<remaining
		var gone=beat if j==remaining else 0.
		var s=Vector2.ONE*(37.+18.*sin(PI*gone))
		if alive or gone>0.:halo(pt,87,77,ROSE,k*(.58+gone*.4))
		draw_texture_rect(heart,Rect2(pt-s*.5,s),false,ink(Color.WHITE if alive or gone>.24 else Color("777bb0"),k*(1. if alive else .46+.54*gone)))
		if gone>0.:
			for m in 8:
				var pos=pt+Vector2.from_angle(m*.785)*67.*(1.-gone)
				twinkle(pos,9.*gone,k*gone,ROSE)

func magic_thread(p,d):
	var a=origin(p.a)
	var b=origin(p.b)
	if !p.match:
		var miss=smoothstep(.32,.43,d)*(1.-smoothstep(.47,.91,d))
		for q in [a,b]:
			halo(q,278,318,Color("fd458d"),miss*.31)
			for j in 5:
				var dir=Vector2.from_angle(j*TAU*.2+.44)
				var pt=q+dir*Vector2(104.,141.)*(.92+.84*(d-.35))
				fall(pt,11.,j*1.6+d*7.,miss,ROSE,true)
		return
	var alpha=smoothstep(.21,.41,d)*(1.-smoothstep(.71,1.,d))
	if alpha<.01:return
	var center=(a+b)*.5
	var mid=center+(a-b).normalized().orthogonal()*minf(125.,a.distance_to(b)*.36)
	var u=smoothstep(.25,.68,d)
	for side in [a,b]:
		var start=side.lerp(center,.025)
		for j in 2:
			var arc=mid.lerp(center,2.*j)
			var pts=PackedVector2Array()
			for m in 41:
				var f=.5*u*float(m)/40.
				pts.append(quad(start,b if side==a else a,arc,f))
			if u>.02:
				draw_polyline(pts,ink(GOLD,.12*alpha),12.,true)
				draw_polyline(pts,ink(GOLD,.61*alpha),4.,true)
				draw_polyline(pts,ink(PEARL,.96*alpha),1.7,true)
				twinkle(pts[-1],18.+9.*u,alpha,GOLD)
		halo(side,284.,338.,GOLD,alpha*.16)
		for n in 9:
			var q=side+Vector2.from_angle(n*TAU/9.+d*1.1)*Vector2(96.,131.)
			twinkle(q,7.+n*.88,alpha,GOLD)

func souvenir(tex,p,sc,angle,k,glint):
	halo(p+Vector2(1,13),312*sc,337*sc,INK,k)
	halo(p,339*sc,355*sc,GOLD,k*(.32+.43*glint))
	draw_set_transform(p,angle,Vector2.ONE*sc)
	draw_texture_rect(tex,Rect2(-SIZE*.5,SIZE),false,ink(Color.WHITE,k))
	draw_set_transform(Vector2.ZERO)
	twinkle(p+Vector2(62,-91).rotated(angle)*sc,16.*sc,k*(.65+.35*sin(t*4.)),GOLD)

func fly(p,d):
	var a=origin(p.a)
	var b=origin(p.b)
	var target=seat(p.idx)
	var alpha=smoothstep(.67,.89,d)
	var u=smoothstep(.74,1.52,d)
	if alpha<.01:return
	if u<1.:
		for n in range(2 if u<.73 else 1):
			var source=a if n==0 else b
			var side=-1. if n==0 else 1.
			var cur=jump(source,target,u,side)
			for j in range(15,0,-1):
				var backpos=jump(source,target,maxf(.0,u-.017*j),side)
				halo(backpos,121-j*6,110-j*5,GOLD,(1.-j/16.)*.34*sin(u*PI))
				twinkle(backpos+Vector2.from_angle(j*4.21)*j*1.62,6.,sin(u*PI),GOLD)
			var k=alpha if n==0 else alpha*(1.-smoothstep(.55,.73,u))
			souvenir(p.art,cur,1.04-.29*u,-side*sin(PI*u)*.56-.036*u,k,1.)
	else:
		var index=p.idx-(winners.size()-1)*.5
		var end=C+Vector2(index*minf(322.,1300./maxf(1.,winners.size())),14.+index*index*(14. if winners.size()<=5 else 4.))
		var anim=smoothstep(.08,.98,maxf(-1.,t-finish)-p.idx*.078) if finish>=0. else 0.
		var pt=quad(target,end,(target+end)*.5-Vector2(2.,159.),anim)
		var amp=1.-smoothstep(1.46,2.1,d)
		var scale_factor=lerpf(.75,minf(1.79,6.81/winners.size()),anim)+.102*sin(amp*PI)
		var angle=lerpf(-.036+.022*p.idx,index*.092,anim)
		souvenir(p.art,pt+Vector2(0.,3.7*sin(t*2.6+p.idx)),scale_factor,angle,1.,amp+fade*.48)
		if anim>.68 and winners.size()<=5:
			var titles={"gold_30":"30 Gold","gold":"50 Gold","gold_80":"80 Gold","gem":"Attribute Gem","scroll_all":"Modifier Scroll","cards":"Card Choice"}
			var title=titles.get(p.art.resource_path.get_file().get_basename(),"")
			var op=smoothstep(.68,1.,anim)
			var pos=Vector2(end.x,810.+(1.-op)*24.)
			halo(pos,331.,126.,INK,op*.86)
			legend(pos,title,plain,35,PEARL,op)
		if amp>0.:
			halo(target,329,292,GOLD,amp*.47)
			for i in 16:
				var q=target+Vector2.from_angle(i*2.27)*Vector2(156.,207.)*(1.18-.64*amp)
				twinkle(q,14.*amp,amp,GOLD)

func _draw():
	if !cn:return
	garden()
	if age<0.:return
	var k=smoothstep(.36,1.,age)*(1.-smoothstep(.0,.356,t-finish) if finish>=0. else 1.)
	if k>.01:
		halo(Vector2(960,71),896,179,INK,k*.67)
		legend(Vector2(960,69),"Match and Keep",serif,54,PEARL,k)
		filigree(Vector2(960,70),227.,135.,k)
		if !limitless:watch(k)
		else:legend(Vector2(1483.,520.),"Unlimited",plain,30,GOLD,k)
		legend(Vector2(422,seat(0).y-113.),"KEPT",plain,28,GOLD,k)
		filigree(Vector2(422,seat(0).y-113.),49.,33.,k)
		if finale>=0. and winners.size()==(8 if limitless else total):
			var u=k*smoothstep(.32,.65,t-finale)
			halo(C,652.,280.,INK,u*.82)
			legend(C+Vector2(0.,-14.),"Perfect match!",serif,62,PEARL,u)
			filigree(C+Vector2(0.,49.),12.,120.,u)
		for i in (8 if limitless or winners.size()>total else total):
			if i<winners.size() and t-winners[i].t>1.49:continue
			var p=seat(i)
			var rect=Rect2(p-Vector2(52.,74.),Vector2(104.,148.))
			draw_rect(rect,ink(INK,.31*k))
			draw_rect(rect,ink(GOLD,k*.45),false,1.6,true)
			for n in [Vector2(-52,-74),Vector2(52,-74),Vector2(-52,74),Vector2(52,74)]:gem(p+n,3.8,k*.81,GOLD)
			gem(p,6.,k*.50,GOLD)
		if over>=0 and faces[over].btn.visible:
			var p=origin(over)
			for n in [-1.,1.]:
				var angle=(t-faces[over].gloss)*3.79
				twinkle(p+Vector2(cos(angle)*80.,sin(angle)*99.)*n,14.,faces[over].lift,GOLD)
	if fade>.0:
		legend(Vector2(960.,233.),"Matches kept" if winners.size()>0 else "No matches this time",serif,69,PEARL,fade)
		filigree(Vector2(960.,233.),260. if winners.size()>0 else 396.,166.,fade)
		filigree(Vector2(960.,968.),373.,74.,smoothstep(.86,1.35,t-finish))
		for i in 12:
			var u=clampf((t-finish-.10-.02*i)/1.45,0.,1.)
			var p=C+Vector2.from_angle(i*2.272+u*.58)*Vector2(1011.,843.)*u
			fall(p,8.+i%13,i+7.*u,sin(u*PI),Color.WHITE,true)
	for p in pairs:
		if p.seen and t-p.t<1.1:magic_thread(p,t-p.t)
	for p in winners:fly(p,t-p.t)
