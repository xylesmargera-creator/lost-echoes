extends "res://src/Core/CustomPreview/event_interact.gd"

# Match the original Wonderland metalwork. Draw the existing chest inside it.
const SEALED=preload("res://assets/custom/loot/treasure_remake_20261103/treasure_00.png")
const AJAR=preload("res://assets/custom/loot/treasure_remake_20261103/treasure_01.png")
const OPEN=preload("res://assets/custom/loot/treasure_remake_20261103/treasure_02.png")
const AMBER=Color("ffba50")
var entered=false
var open_amt=0.

func activate():
	present("xylia")
	high=Color("54274e")
	low=Color("19123d")
	tone=Color("f7c581")
	light=Color("ffecca")
	host.mouse_entered.connect(_enter)
	host.mouse_exited.connect(_leave)
	end.x=w*.90
	mark.x=w*.174

func _enter():
	entered=true
	hover_age=0.
func _leave():
	entered=false

func _process(dt):
	if kind=="" or !is_visible_in_tree():return
	dt=minf(dt,.06)
	t+=dt
	impact+=dt
	if entered:hover_age+=dt
	h=move_toward(h,1. if entered else 0.,dt*4.3)
	hit=move_toward(hit,1. if held else 0.,dt*12.5)
	open_amt=smoothstep(.03,.94,h)
	var intro=smoothstep(0.,.32,t)
	scale=Vector2.ONE*(.93+.07*intro+.027*h-.068*hit)
	position=Vector2(0.,14.*(1.-intro)-3.*h+5.*hit)
	self_modulate.a=intro
	queue_redraw()

func face(s,p,n,col=PALE,stroke=2):
	var sz=35
	while display.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w*.505 and sz>23:sz-=1
	super.face(s,Vector2(w*.59,p.y),sz,PEARL.lerp(light,h),3)

# Coordinates in the original treasure scene, expressed relative to the chest.
func cutout(tex,contour,p,k):
	var coords=PackedVector2Array()
	var uv=PackedVector2Array()
	for i in range(0,contour.size(),2):
		var q=Vector2(contour[i],contour[i+1])
		coords.append(p+(q-Vector2(180.,197.))*k)
		uv.append((Vector2(536.,284.)+q/.60)/Vector2(1672.,941.))
	draw_polygon(coords,PackedColorArray([Color.WHITE]),uv,tex)

func _draw():
	if kind=="":return
	frame(size*.5)
	var p=mark+Vector2(0.,-3.-h*3.+4.*hit+.98*sin(t*3.1))
	var scale_factor=.315+.012*h+.011*sin(PI*h)
	var pulse=.55+.35*wave(4.)
	halo(p,230.,143.,AMBER,.24+.43*h)
	halo(p+Vector2(0.,35.),156.,37.,DARK,.88)
	if open_amt<.12:
		cutout(SEALED,[17,220,17,198,20,196,20,171,24,154,33,134,46,119,63,109,74,101,99,100,106,104,255,104,261,100,285,101,297,108,313,119,327,138,336,159,340,175,340,198,344,199,343,221,339,223,334,292,337,295,336,308,321,308,320,315,285,315,280,309,80,309,75,315,39,315,38,309,23,308,24,294,27,292,22,222],p,scale_factor)
	elif open_amt<.74:
		cutout(AJAR,[18,221,17,199,37,191,18,177,20,142,24,126,37,103,54,90,68,81,91,78,100,79,103,84,255,84,263,78,286,80,297,88,316,100,328,119,337,140,342,176,323,192,344,200,342,220,338,222,333,293,336,307,321,308,320,315,284,315,279,308,81,308,74,315,39,315,38,309,23,308,26,292,22,222],p,scale_factor)
	else:
		cutout(OPEN,[17,221,18,205,56,169,85,169,85,164,54,165,14,97,16,85,20,82,24,64,32,49,47,35,63,27,69,21,91,19,100,24,259,24,268,19,290,20,301,29,318,40,331,57,338,83,345,96,303,165,275,165,275,169,305,170,341,205,341,221,338,223,334,292,337,308,321,308,319,315,284,315,280,309,80,309,74,315,39,315,38,308,23,308,26,292,22,222],p,scale_factor)
	var seam=p+Vector2(0.,6.-10.*open_amt)
	halo(seam,144.,35.,AMBER,.15*pulse+.65*open_amt)
	twinkle_gold(p+Vector2(-39.,-24.-24.*open_amt),5.+4.*wave(3.4),light)
	twinkle_gold(p+Vector2(38.,22.),3.+3.*wave(3.,1.),GOLD)
	if open_amt>.01:
		for i in 9:
			var v=Vector2.from_angle(-PI*.5+float(i-4)*.17)
			var tip=seam+v*(36.+36.*wave(4.,i*22.))*open_amt
			var axis=v.orthogonal()*(3.+i%3)
			poly([seam+Vector2((i-4.)*6.,1.),tip-axis,tip+axis],a(AMBER,.17*open_amt))
		halo(seam-Vector2(0.,12.),105.,93.,GOLD,.83*open_amt)
		halo(seam,90.,23.,WHITE,.94*open_amt)
		for j in 10:
			var u=fposmod(hover_age*1.07+j*.364,1.)
			var q=seam+Vector2(sin(j*2.39+u)*45.,-81.*u)
			twinkle_gold(q,1.+5.*sin(PI*u),a(PEARL,sin(PI*u)*open_amt))
	if impact<.4:
		halo(size*.5,w*1.25,130.,GOLD,.43*(1.-impact/.4))
		halo(seam,172.,143.,PEARL,.81*(1.-impact/.4))

func twinkle_gold(p,r,c):
	if r<1.6:return
	star(p,r,c)
