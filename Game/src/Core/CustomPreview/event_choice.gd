extends "res://src/Core/CustomPreview/event_interact.gd"

# Native buttons keep their labels, hit areas, action callbacks and disabled rules.
# The large service buttons retain their imported illustrations and materials.
const TINTS={
 "Search":["a4dc97","ffdf95","305239","071716"],
 "Mine":["ffb045","ffeaac","6a381a","180e16"],
 "Negotiate":["ffd889","fff3c6","63332e","1d1020"],
 "Augmentation":["ff485e","ffcf9f","561628","0d0b1c"],
 "TakeCrate":["efad68","a2f6ff","614536","15172b"]
}
const CAPTIONS={
 "Mine":"Strike the Diarite seam",
 "Negotiate":"Sell Diarite Ore",
 "Augmentation":"Alter a card’s Energy cost"
}
var drawn_icon
var sprite
var pointed=false
var aligned=false
var entered=0.
var delay=0.
var label_x=0.

func _ready():
 var native=get_parent()
 var original=native.size
 var at=native.position
 super._ready()
 host.size=original
 host.position=at
 host.mouse_entered.connect(func():pointed=true)
 host.mouse_exited.connect(func():pointed=false)
 host.focus_entered.connect(func():aligned=true)
 host.focus_exited.connect(func():aligned=false)
 host.resized.connect(_measure)

func dress(key):
 kind=key
 var swatch=TINTS[kind]
 tone=Color(swatch[0])
 light=Color(swatch[1])
 high=Color(swatch[2])
 low=Color(swatch[3])
 delay=.11 if kind=="Negotiate" else .0
 if kind=="Search":
  sprite=preload("res://assets/custom/ui/corner_hud/inventory.png")
 elif kind=="TakeCrate":
  sprite=preload("res://assets/custom/events/drowned_caravan/crate.png")
 else:
  drawn_icon=host.get_node("ActionIcon")
  host.move_child(self,drawn_icon.get_index())
  drawn_icon.pivot_offset=drawn_icon.size*.5
  drawn_icon.self_modulate.a=0.
 _measure()
 self_modulate.a=0.

func _measure():
 _resize_face()
 mark=Vector2(82. if CAPTIONS.has(kind) else 65.,half)
 label_x=151. if CAPTIONS.has(kind) else 122.
 end=Vector2(w-57.,half)

func _refresh_visibility():
 super._refresh_visibility()
 if !is_visible_in_tree():
  pointed=false
  aligned=false
  h=0.
  hover_age=99.
  impact=99.
  if is_instance_valid(drawn_icon):drawn_icon.self_modulate.a=0.

func _process(dt):
 if kind=="" or !is_visible_in_tree():return
 dt=minf(dt,.06)
 t+=dt
 var over=(pointed or aligned) and !host.disabled
 if over and !hot:hover_age=0.
 hot=over
 h=move_toward(h,1. if hot else 0.,dt*5.8)
 hit=move_toward(hit,1. if held and !host.disabled else 0.,dt*13.)
 impact+=dt
 hover_age+=dt
 entered=smoothstep(delay,delay+.43,t)
 var weight=1.-entered
 position=Vector2(18.*weight*weight if is_instance_valid(drawn_icon) else .0,9.*weight-2.6*h+4.*hit)
 scale=Vector2.ONE*(.96+.04*entered+.023*h-.052*hit)
 self_modulate.a=entered*(.56 if host.disabled else 1.)
 if drawn_icon:
  # The existing Augmenter shader still desaturates her tool when it is spent.
  var p=mark+Vector2(0.,2.*sin(t*2.7)-3.*h)
  var angle=.0
  match kind:
   "Mine":
    angle=-.045+.05*sin(2.7*t)-.54*sin(PI*smoothstep(0.,.39,hover_age))+.32*hit
    p+=Vector2(-3.,5.)*hit
   "Negotiate":
    angle=.098*sin(hover_age*24.)*(1.-smoothstep(.0,.53,hover_age))
    p.y-=8.*sin(PI*smoothstep(.0,.46,hover_age))
   "Augmentation":
    angle=-.045*sin(t*2.)+.16*h
  drawn_icon.position=position+pivot_offset+(p-pivot_offset)*scale-drawn_icon.pivot_offset
  drawn_icon.rotation=angle
  drawn_icon.scale=scale*(.95+.087*h-.06*hit)
  drawn_icon.self_modulate.a=entered
 queue_redraw()

func edging(inset):
 var x=w*.5-inset
 var y=half-inset
 var tip=Vector2(0.,y)
 var corner=[]
 match kind:
  "Augmentation":corner=[Vector2(37,0),Vector2(20,16),Vector2(10,16),Vector2(0,30),tip]
  "Mine":corner=[Vector2(28,0),Vector2(13,15),Vector2(13,27),Vector2(0,40),tip]
  "Negotiate":corner=[Vector2(42,0),Vector2(32,10),Vector2(17,10),Vector2(7,21),Vector2(7,32),Vector2(0,44),tip]
  "TakeCrate":corner=[Vector2(26,0),Vector2(20,6),Vector2(10,6),Vector2(0,16),tip]
  _:corner=[Vector2(33,0),Vector2(13,19),Vector2(0,y)]
 var pts=[]
 for j in 4:
  for i in corner.size():
   var q=corner[corner.size()-1-i if j%2==0 else i]
   var dst=Vector2(z,half)+Vector2((x-q.x)*(-1 if j in [0,3] else 1),(y-q.y)*(-1 if j<2 else 1))
   if pts.is_empty() or pts[-1]!=dst:pts.append(dst)
 if pts[0]==pts[-1]:pts.pop_back()
 return pts

func border(inset,col,weight):
 var b=edging(inset)
 path(b+[b[0]],col,weight)

func bezel():
 var col=tone.lerp(light,.23+.57*h)
 var pulse=1.-smoothstep(0.,.42,impact)
 var centre=size*.5
 halo(centre,w*1.72,half*5.,DARK,.94)
 halo(centre,w*1.61,half*4.4,tone,.19+.27*h)
 poly(edging(-1.),DARK,a(low,.9),3.)
 border(.6,a(col,.94),1.8)
 var body=edging(5.)
 var fills=PackedColorArray()
 for q in body:
  var f=(q.y-5.)/(size.y-10.)
  var c=high.lerp(low,smoothstep(.0,.84,f))
  c=c.lerp(high,.12*h+.22*smoothstep(.74,1.,f))
  c=c.lerp(tone,.06*h+.09*pulse)
  fills.append(c)
 draw_polygon(PackedVector2Array(body),fills)
 border(5.,a(col,.83),1.75)
 border(10.,a(col,.25+.24*h),1.2)
 var cut=Vector2(label_x-16.,half)
 line(cut-Vector2(0,half*.59),cut+Vector2(0,half*.59),a(col,.51),1.35)
 gem(cut,4.2,col)
 halo(mark,172.,138.,tone,.41+.34*h)
 for sign_y in [-1,1]:
  var q=centre+Vector2(0,(half-5.)*sign_y)
  var f=smoothstep(.0,.83,hover_age) if hover_age<.83 else wave(1.97)
  var glint=q+Vector2((w-99.)*(f-.5)*sign_y,0.)
  halo(glint,130.,13.,light,.4+.4*h)
  star(glint,3.+h*3.+pulse*3.,WHITE)
  var base=Vector2(w-34.,half+sign_y*(half-12.))
  if kind=="Augmentation":
   for i in 4:
    var start=base+Vector2(-43.-i*14.,0)
    line(start,start+Vector2(-11.,-sign_y*12.),a(tone,.4+.48*wave(4.,i)),2.8)
   var chip=Vector2(31.,half+sign_y*29.)
   path([chip,chip+Vector2(10,-sign_y*10),chip+Vector2(23,-sign_y*10)],a(tone,.81),1.7)
   dot(chip,2.4,light)
  elif kind=="Search":
   for side in [-1,1]:
    var root=centre+Vector2((z-15.)*side,sign_y*9.)
    for j in 4:
     var pt=root+Vector2(-side*(8.+10.*j),sign_y*(8.+j*6.))
     leaf(pt,Vector2(-side*13.,sign_y*(10. if j%2 else -3.)),tone.lerp(light,.25+.23*wave(3.,j)))
  elif kind=="TakeCrate":
   for side in [-1,1]:
    var pt=centre+Vector2((z-21.)*side,sign_y*(half-21.))
    path([pt-Vector2(27.*side,0),pt,pt-Vector2(0,sign_y*14.)],a(tone,.8),2.6)
    dot(pt,4.8,low)
    dot(pt,3.,tone)
    dot(pt-Vector2(1,1),1.7,WHITE)
  else:
   var p=base-Vector2(28.,0.)
   gem(p,4.8,col,1.2)
   line(p-Vector2(12.,0.),p-Vector2(68.,0.),a(col,.45),1.15)
   gem(Vector2(24,half+sign_y*14),3.7,col,1.45)

func caption():
 var title=host.text
 var title_col=PEARL.lerp(light,h*.44)
 if CAPTIONS.has(kind):
  var loc=Vector2(label_x,half-5.)
  draw_string_outline(display,loc,title,HORIZONTAL_ALIGNMENT_LEFT,-1,42,6,DARK)
  draw_string(display,loc,title,HORIZONTAL_ALIGNMENT_LEFT,-1,42,title_col)
  var sub=CAPTIONS[kind]
  var pos=loc+Vector2(1.,38.)
  draw_string_outline(display,pos,sub,HORIZONTAL_ALIGNMENT_LEFT,-1,24,4,DARK)
  draw_string(display,pos,sub,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("eadfd7").lerp(light,h*.45))
 else:
  var target=Vector2((label_x+end.x-11.)*.5,half+1.)
  var fs=37 if kind=="Search" else 41
  var text_width=display.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
  face(title,target,fs*minf(1.,(end.x-13.-label_x)/maxf(1.,text_width)),title_col,3)
 for i in 2:
  var q=end+Vector2(i*12.+6.*h+wave(3.)*3.,0)
  arrow(q,1.,a(light,.9-.4*i),11.,2.8)
 if kind=="Augmentation":
  for j in 3:
   var p=end+Vector2(-67.+j*11.,0.)
   line(p+Vector2(-7.,10),p+Vector2(7.,-10),a(tone,.23+.57*wave(4.,-j)),2.3)

func pack():
 var pos=mark+Vector2(-4.,2.*sin(t*2.7))
 draw_texture_rect(sprite,Rect2(pos-Vector2(43.,42.),Vector2(86.,84.)),false,WHITE)
 # Brass lens slides across the pockets, catches the light, then settles.
 var phase=smoothstep(.0,.61,hover_age)
 var p=pos+Vector2(16.-20.*h+11.*sin(t*2.5)*h,5.-13.*h+7.*h*cos(t*4.8))
 var dir=Vector2(.76,.72).rotated(.14*sin(PI*phase))
 var r=15.+4.*h
 line(p+dir*r,p+dir*(r+19.),DARK,11.)
 line(p+dir*r,p+dir*(r+19.),Color("885334"),7.5)
 line(p+dir*r-Vector2(1.,0),p+dir*(r+18.)-Vector2(1.,0),light,2.1)
 dot(p+dir*(r+18.),3.8,light)
 dot(p,r+3.4,DARK)
 dot(p,r+2.,Color("b67b40"))
 dot(p,r,Color("0a302d"))
 dot(p,r-1.6,Color("306463"))
 halo(p,2.*r,2.*r,Color("97fff4"),.84)
 arc(p,r+.6,-2.68,PI*.95,light,2.65)
 arc(p,r-3.,-2.75,1.28,WHITE,1.9)
 star(p+Vector2(.34,-.23)*r,3.+h*5.,WHITE)

func parcel():
 var p=mark+Vector2(0.,sin(t*2.7)*2.-h*4.+hit*5.)
 local(p,-.04+.095*h-.07*hit,1.+.08*h)
 draw_texture_rect(sprite,Rect2(-44.,-44.,88.,88.),false,WHITE)
 halo(Vector2(0.,6.),55.,52.,Color("f63b11"),.24+.39*h)
 star(Vector2(-4.,2.),2.+h*4.,light)
 reset()
 for i in 3:
  var age=fposmod(t*.62+i*.32,1.)
  var dotpos=p+Vector2(32.+5.*cos(t+i*4.),26.-55.*age)
  star(dotpos,(2.9+h*3.)*sin(age*PI),light)

func _draw():
 if kind=="":return
 bezel()
 caption()
 match kind:
  "Search":pack()
  "TakeCrate":parcel()
  "Augmentation":
   # Sweeping circuit traces track the same red band as the console.
   for j in 3:
    var p=mark+Vector2(-49.,-27.+j*27.)
    var q=p+Vector2(95.,-18.)
    var f=fposmod(.7*t+j*.27,1.)
    path([p-Vector2(11.,6.),p,p+Vector2(11.,0.)],a(tone,.67),1.25)
    line(q,q-Vector2(15.,0.),a(tone,.65))
    dot(q,2.1,tone)
    halo(p.lerp(q,f),58.,28.,tone,.63)
   halo(mark,87.,92.,tone,.7*h)
   var m=mark+Vector2(48.,-45.+90.*fposmod(t*.65,1.))
   star(m,4.*h,light)
  "Mine":
   var u=smoothstep(.04,.44,hover_age)
   for i in 10:
    var p=mark+Vector2(30.,7.)
    var q=p+Vector2((19.+i*2.)*cos(i*2.4),-17.-i*4.)*u+Vector2(0.,49.*u*u)
    star(q,sin(PI*u)*(2.+i%5),light)
   star(mark+Vector2(39.,-10.),2.+4.*wave(3.),light)
  "Negotiate":
   for i in 3:
    var u=smoothstep(.13*i,.13*i+.48,hover_age)
    var p=mark+Vector2(-33.+i*32.,-21.-sin(PI*u)*26.)
    star(p,4.+sin(PI*u)*6.,a(light,.57+.4*wave(4.,i)))
