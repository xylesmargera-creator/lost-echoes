extends Control
# Only the workbench process control uses this face. Take keeps its original style.
const STYLES={
	"Ore":["52351a","130f14","edba55","fff2a1"],
	"Forge":["572118","180c13","ff9e4a","ffe4a0"],
	"Dismantle":["37313a","110e17","dfa581","ffe4b9"],
	"Enchant":["192e51","0b0b21","6feaf5","dbc8ff"],
	"Disenchant":["39244e","100b20","cf92ff","ffe1fc"]
}
const INK=Color("09060f")
const PEARL=Color("fff3de")
var host:Button
var kind=""
var icon
var smith=false
var hi
var lo
var edge
var bright
var font=preload("res://fonts/kreon_bold.ttf")
var t=0.
var age=99.
var h=0.
var held=false
var over=false
var hit=99.
var down=0.
func _ready():
	host=get_parent()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=host.size
	pivot_offset=size*.5
	host.self_modulate=Color.TRANSPARENT
	if host.has_node("ParallaxChrome"):host.get_node("ParallaxChrome").hide()
	visibility_changed.connect(_refresh_visibility)
	host.button_down.connect(func():
		held=true
		hit=0.
	)
	host.button_up.connect(func():held=false)
	self_modulate.a=0.

func _refresh_visibility():
	if not is_visible_in_tree():
		held=false
		t=0.
		self_modulate.a=0.

func present(key,art):
	kind=key
	smith=kind in ["Forge","Dismantle","Ore"]
	icon=art
	var palette=STYLES[key]
	hi=Color(palette[0])
	lo=Color(palette[1])
	edge=Color(palette[2])
	bright=Color(palette[3])

func _process(dt):
	if kind=="" or not is_visible_in_tree():return
	dt=minf(dt,.064)
	var focus=host.is_hovered() and not host.disabled
	if focus and not over:age=0.
	over=focus
	t+=dt
	age+=dt
	hit+=dt
	h=move_toward(h,1. if focus else 0.,6.*dt)
	down=move_toward(down,1. if held else 0.,dt*11.)
	scale=(host.size/size)*(.93+.07*smoothstep(0.,.31,t)+.025*h-.062*down)
	position=(host.size-size)*.5+Vector2(0,2.*down-2.*h)
	self_modulate.a=smoothstep(.02,.22,t)*(.47 if host.disabled else 1.)
	queue_redraw()

func frame(p,x,y):
	var corner=[Vector2(25,0),Vector2(17,7),Vector2(8,7),Vector2(8,16),Vector2(0,23)]
	if not smith:corner=[Vector2(30,0),Vector2(13,10),Vector2(0,25)]
	var pts=[]
	for i in 4:
		for j in corner.size():
			var v=corner[corner.size()-1-j if i%2==0 else j]
			pts.append(p+Vector2((x-v.x)*(-1 if i in [0,3] else 1),(y-v.y)*(-1 if i<2 else 1)))
	return pts
func glint(p,r,c):
	if r<.2:return
	var pts=[]
	for i in 8:pts.append(p+Vector2.from_angle(PI*i*.25)*r*(.2 if i%2 else 1.))
	draw_colored_polygon(PackedVector2Array(pts),c)
func _draw():
	if kind=="":return
	var p=size*.5
	var pulse=1.-smoothstep(.01,.43,hit)
	var rim=edge.lerp(bright,.34+.61*h)
	var outside=frame(p,p.x+2,p.y+2)
	draw_colored_polygon(PackedVector2Array(outside),INK)
	draw_polyline(PackedVector2Array(outside+[outside[0]]),rim,2.,true)
	var body=frame(p,p.x-4,p.y-4)
	var colors=PackedColorArray()
	for pt in body:colors.append(hi.lerp(lo,pt.y/size.y).lerp(edge,.07*h+.18*pulse))
	draw_polygon(PackedVector2Array(body),colors)
	draw_polyline(PackedVector2Array(body+[body[0]]),Color(rim,.63),1.6,true)
	var origin=Vector2(size.x*.174,p.y)
	var split=Vector2(size.x*.303,p.y)
	var extent=icon.get_size()*((size.y-13.)/maxf(icon.get_width(),icon.get_height()))
	var wave=sin(3.2*t)
	draw_set_transform(origin+Vector2(0,2.*wave),.044*wave,Vector2.ONE*(1.+.085*h))
	draw_texture_rect(icon,Rect2(-extent*.5,extent),false)
	draw_set_transform(Vector2.ZERO)
	var scan=smoothstep(0.,.87,age) if age<.87 else fposmod(t*.4,1.)
	for side in [-1,1]:
		var y=side*(p.y-4.)+p.y
		var pen=Color(rim,.76)
		draw_line(split,split+Vector2(-3,side*p.y*.61),pen,1.4,true)
		var pin=Vector2(size.x-22.,p.y+side*9)
		if smith:
			draw_circle(pin,3.8,INK)
			draw_circle(pin,2.1,rim)
		else:
			draw_line(pin,pin+Vector2(-9,side*9),pen,1.6,true)
		glint(Vector2(30.+(size.x-60.)*scan,y),(.3+5.*sin(PI*scan))*(.7+.3*h),PEARL)
	var fs=36 if smith else 32
	var span=font.get_string_size(host.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var base=Vector2(size.x*.606-span*.5,p.y+(font.get_ascent(fs)-font.get_descent(fs))*.5-2.)
	draw_string_outline(font,base,host.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,4,INK)
	draw_string(font,base,host.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,PEARL.lerp(bright,.35*h))
	for i in 9:
		var u=fposmod(t*.71+.61*i,1.)
		var pos=origin+Vector2.from_angle(i*2.39+t*.5)*((1.-u if kind=="Enchant" else u)*39.)
		if smith:pos=origin+Vector2(sin(i*2.4+u)*30.,25.-53.*u)
		glint(pos,(1.+2.*h)*sin(PI*u),bright)
	if hit<.38:
		var q=hit/.38
		for i in 13:
			var dir=Vector2.from_angle(i*TAU/13.)
			draw_line(origin+dir*q*49.,origin+dir*q*58.,Color(bright,1.-q),2.,true)
