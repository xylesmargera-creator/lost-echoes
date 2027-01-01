extends Panel
# Positions use the same 1920 x 1080 reference space as the travel canvas.
# Gameplay, including effective reward values and discovery, comes from C#.
const ICONS={"Gold multiplier":"ui/top_bar/gold","Card reward":"ui/combat_piles/draw_pile","Gem drop":"events/researcher/fire_gem","Gift drop":"soul_link/gift","Corruption essence":"items/essence_of_corruption_20261113","Unravel Orb":"items/unravel_orb_20261125","Sun-Blessed Orb":"items/sun_blessed_orb_20261116","Fracture Splinter":"items/fracture_splinter","Boon":"boons/gilded_choice"}
const TEXT=Color("f1edff")
const BODY=Color("d4d7ed")
const MUTE=Color("abb2d0")
const DIM=Color("838cab")
const LINE=Color("434964")
const GOLD=Color("ffd48a")
const SKY=Color("9ddfff")
const PURP=Color("d8a1ff")
const MINT=Color("7be5cb")
const ROSE=Color("ff97ac")
const INK=Color("080914")
const FRAME=Color("586483")
const W=1920
const H=1080
const L=728
const R=1864
const A=L+44
const B=R-44
const MID=(L+R)/2
const CX=369
const sf=preload("res://fonts/jpn/NotoSansCJKjp-Regular.otf")
const medium=preload("res://fonts/jpn/NotoSansCJKjp-Medium.otf")
const kreon=preload("res://fonts/kreon_bold.ttf")
var textures={}
var s:Dictionary
var g:CanvasItem
var glow
var tone
var boss
var abyss
var fissure
var altered
var fractured
var bonus
var rosters
var overflows=[]
var silhouette_shader=Shader.new()
var veil_shader=Shader.new()
var chest:int
var split:int
var mh:int
var step:int
var top:int
var cols:int
var rows:int
var stride:float
var has_mods:bool
var stops=[]
var draw_notes=[]
var visible_effects=[]
var ready_to_draw=false

func present(data:Dictionary):
	g=self
	s=data
	boss=s.boss
	abyss=s.abyss
	fissure=s.fissure
	altered=s.altered
	fractured=s.fracture
	bonus=s.reward
	rosters=s.enemies
	tone=Color("89e3bc")
	if s.region=="Last Encore":tone=Color("ff99ce")
	if s.cleared:tone=Color("91dbdb")
	if boss:tone=Color("ffb482")
	if bonus or altered:tone=SKY
	if fractured:tone=GOLD
	if abyss or fissure:tone=PURP
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	silhouette_shader.code="""
shader_type canvas_item;
void fragment() {
// Average coverage for small silhouettes even on sprites without mipmaps.
vec2 dx = dFdx(UV);
vec2 dy = dFdy(UV);
float a = 0.0;
for(int i=0; i<4; i++) {
for(int j=0; j<4; j++) {
vec2 offset = ((float(i)-1.5)*dx + (float(j)-1.5)*dy)*0.25;
a += texture(TEXTURE,UV+offset).a*0.0625;
}
}
vec3 base_grey = mix(vec3(0.39,0.405,0.48),vec3(0.19,0.20,0.264),smoothstep(.1,.98,UV.y));
COLOR=vec4(base_grey,a);
}
"""
	veil_shader.code="""
shader_type canvas_item;
uniform vec4 bounds;
void fragment() {
vec2 uv = (UV - bounds.xy) / bounds.zw;
vec4 baseColor = texture(TEXTURE,UV);
float mist = smoothstep(0.0,0.28,uv.x) * (1.-smoothstep(.72,1.0,uv.y));
COLOR=vec4(baseColor.rgb,baseColor.a*mist);
}
"""
	var grad=Gradient.new()
	grad.offsets=PackedFloat32Array([0,.12,.43,.75,1])
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.77),Color(1,1,1,.26),Color(1,1,1,.042),Color.TRANSPARENT])
	glow=GradientTexture2D.new()
	glow.gradient=grad
	glow.width=384
	glow.height=384
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5)
	glow.fill_to=Vector2(1,.5)
	arrange()
	ready_to_draw=true
	queue_redraw()

func tx(path):
	if not textures.has(path):
		var url=path if path.begins_with("res://") else "res://assets/custom/"+path+".png"
		var source=load(url)
		# Some large inventory icons ship without a mip chain. Filter a
		# local texture for their small labels without changing shared imports.
		if source and (path.begins_with("items/") or path.begins_with("boons/")):
			var pixels=source.get_image()
			if pixels and not pixels.has_mipmaps():
				if pixels.is_compressed():pixels.decompress()
				if not pixels.is_compressed() and pixels.generate_mipmaps()==OK:
					source=ImageTexture.create_from_image(pixels)
		textures[path]=source
	return textures[path]

func art(path,p,w,h,col=Color.WHITE):
	var img=tx(path)
	if not img:return
	var extent=img.get_size()
	var dims=extent*minf(w/extent.x,h/extent.y)
	g.draw_texture_rect(img,Rect2(p-dims*.5,dims),false,col)

func tint(c,amount):
	return Color(c,amount)
func halo(p,w,h,c,op):
	g.draw_texture_rect(glow,Rect2(p-Vector2(w,h)*.5,Vector2(w,h)),false,tint(c,op))
func line(x,y,r,z,c,w=1.5):
	g.draw_line(Vector2(x,y),Vector2(r,z),c,w,true)
func straight(ps,c,w=1.5):
	g.draw_polyline(PackedVector2Array(ps),c,w,true)
func poly(ps,c,edge=Color.TRANSPARENT,w=1.5):
	g.draw_colored_polygon(PackedVector2Array(ps),c)
	if edge.a>0:straight(ps+[ps[0]],edge,w)
func gem(x,y,v,col,k=1.0,edge=Color.TRANSPARENT):
	poly([Vector2(x,y-v*k),Vector2(x+v,y),Vector2(x,y+v*k),Vector2(x-v,y)],col,edge,1.3)
func rect(x,y,w,h,col):
	g.draw_rect(Rect2(x,y,w,h),col)
func cliprect(x,y,r,z,cut):
	return [Vector2(x+cut,y),Vector2(r-cut,y),Vector2(r,y+cut),Vector2(r,z-cut),Vector2(r-cut,z),Vector2(x+cut,z),Vector2(x,z-cut),Vector2(x,y+cut)]
func gradient(x,y,r,z,top,bottom):
	g.draw_polygon(PackedVector2Array([Vector2(x,y),Vector2(r,y),Vector2(r,z),Vector2(x,z)]),PackedColorArray([top,top,bottom,bottom]))
func star(x,y,rad,c):
	var ps=[]
	for i in 8:
		ps.append(Vector2(x,y)+Vector2.from_angle(PI*i*.25)*rad*(.26 if i%2 else (.76 if i%4==0 else 1.1)))
	poly(ps,c)
func font_for(kind):
	return kreon if kind==2 else (medium if kind==1 else sf)
func measure(t,n,kind=0):
	return font_for(kind).get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
func text(t,x,y,n,col=TEXT,align=0,kind=0,maxw=1750,shadow=false):
	draw_notes.append(t)
	var ft=font_for(kind)
	while n>16 and measure(t,n,kind)>maxw:n-=1
	var w=measure(t,n,kind)
	var xx=roundf(x-(0 if align==1 else (w if align==-1 else w*.5)))
	if w>maxw+1 or xx<0 or xx+w>W or y<n/2.0 or y+n/2.0>H:overflows.append([s.region,t,w,maxw,xx,y])
	var base=Vector2(xx,roundf(y+(ft.get_ascent(n)-ft.get_descent(n))*.5))
	if shadow:g.draw_string_outline(ft,base,t,HORIZONTAL_ALIGNMENT_LEFT,-1,n,5,Color("02020cc1"))
	g.draw_string(ft,base,t,HORIZONTAL_ALIGNMENT_LEFT,-1,n,col)
	return w
func trim(y,x,end,c=LINE):
	line(x,y,end,y,c,1.3)
func title_rule(caption,x,y,end,c=TEXT,rhs="",other=MUTE):
	var w=text(caption,x,y,32,c,1,2)
	var bound=end if rhs=="" else end-text(rhs,end,y,21,other,-1,0)-22
	if bound>x+w+26:trim(y+2,x+w+26,bound,Color("414762"))
	gem(x+w+23,y+2,3.8,c)

func _draw():
	if not ready_to_draw:return
	draw_set_transform(-position)
	overflows.clear()
	draw_notes.clear()
	visible_effects.clear()
	var ct=Vector2(CX,478)
	g.draw_texture_rect(tx("environments/nether/nether_space"),Rect2(0,0,W,H),false)
	rect(0,0,W,H,Color("02031194"))
	gradient(0,0,W,455,Color("020312c5"),Color("02031200"))
	gradient(0,595,W,H,Color("03041000"),Color("02030aff"))
	halo(ct,1130,1150,tone,.14)
	var rng=RandomNumberGenerator.new()
	rng.seed=31435
	for i in 235:
		var x=rng.randf()*W
		var y=rng.randf()*H
		if x>700 and x<R and y>25 and y<1050: continue
		if i%7==0:
			star(x,y,rand_from(i),tint(SKY,.48))
		else:g.draw_circle(Vector2(x,y),rng.randf_range(.65,1.8),tint(TEXT,rng.randf_range(.19,.62)),true,-1,true)
	if fissure:
		art("map_echoes/dimensional_reality_fissure",ct,788,568,tint(Color.WHITE,.97))
		halo(ct,890,838,Color("7c2dcb"),.34)
	if altered or fractured:
		for i in 64:
			var v=(Vector2.from_angle(2.4*i)*Vector2(285,199))*rng.randf_range(.84,1.22)
			var gleam=GOLD if fractured and (not altered or i%2) else SKY
			halo(ct+v,30,30,gleam,.40)
			if i%4==0:star(ct.x+v.x,ct.y+v.y,6,gleam)
			else:g.draw_circle(ct+v,rng.randf_range(.8,2.4),gleam,true,-1,true)
	if bonus:halo(ct,880,730,SKY,.41)
	var kind=["Unexplored"]
	if boss:kind=["Pinnacle Boss" if abyss or s.region=="Fractured Mirror" else "Boss Echo"]
	if bonus:kind=["Rewarding Echo"]
	if altered:kind=["Altered"]
	if fissure:kind=["Altered","Fissured"] if altered else ["Fissured Echo"]
	if fractured:
		if not fissure and not altered:kind=["Fractured"]
		else:kind.push_front("Fractured")
	if s.cleared:kind=["Completed"]
	elif bonus and not "Rewarding Echo" in kind:kind.push_front("Rewarding")
	var label_colors={"Fractured":Color("dfbd67"),"Altered":SKY,"Fissured":PURP}
	var width=0.0
	var n=18 if kind.size()>=3 else 20
	for part in kind:width+=measure(part.to_upper(),n,1)
	width+=(kind.size()-1)*40
	var x=CX-width*.5
	for signum in [-1,1]:
		var x1=CX+signum*(width*.5+22)
		gem(x1,68,4.2,tone)
		line(x1+signum*6,68,x1+signum*minf(108,(578-width)*.5),68,tint(tone,.52),1.2)
	for k in kind.size():
		if k!=0:
			gem(x+20,68,4.1,MUTE)
			x+=40
		var part=kind[k]
		x+=text(part.to_upper(),x,67,n,label_colors.get(part,tone),1,1)
	text(s.region,CX,129,62,PURP if fissure else TEXT,0,2,657,true)
	var peril=Color(["ffffff","76bfff","7fe69f","ffe16b","ffac62","ff6978"][s.p-1])
	text("Peril "+str(s.p),CX-28,199,26,peril,-1,1)
	for k in 6:
		gem(CX-4+k*19,201,6.1,peril if k<s.p else Color("0d0f20"),1.2,peril if k<s.p else Color("505777"))
	if fractured:
		text("Two waves per combat",CX,714,23,GOLD,0,1,580,true)
	var xx=measure("Encounters",30,2)*.5
	for j in [-1,1]:
		var pos=CX+j*(xx+18)
		gem(pos,768,4,Color("a7a5ce"))
		line(pos+j*6,768,pos+j*87,768,FRAME,1.2)
	text("Encounters",CX,766,30,TEXT,0,2)
	layout()
func rand_from(i):return 1.8+1.6*absf(sin(i*1.37))

func tip(id,box,hint):
	var hot=Control.new()
	hot.name=id
	hot.position=box.position-position
	hot.size=box.size
	hot.tooltip_text=hint
	hot.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(hot)
	return hot

func arrange():
	cols=3 if s.rewards.size()>=6 else 2
	rows=ceili(s.rewards.size()/float(cols))
	step=50 if rows>=3 else (61 if s.rewards.size()>4 else 72)
	top=737-step*(rows-1)
	chest=top-(63 if rows>=3 else 74)
	if rows==2:chest-=11
	if not s.bonus.is_empty() and not s.guarantee.is_empty():
		chest-=37
	has_mods=altered or not s.effects.is_empty() or abyss
	mh=0
	if abyss:mh=130
	elif altered and fissure:mh=213
	elif altered:mh=161
	elif not s.effects.is_empty():mh=80+38*s.effects.size()
	split=chest-46-mh
	build_roster(split)
	if altered and not s.pending:
		for i in s.origin.size():
			var dy=33 if fissure else 38
			tip("Origin"+str(i),Rect2(A,split+69+i*dy,MID+5-A if fissure else B-A,dy),s.origin[i][1])
	var gap=49 if cols==3 else 77
	var width=(B-A-gap*(cols-1))/float(cols)
	for i in s.rewards.size():
		var row=i%rows
		var col=floori(i/float(rows))
		var px=A+col*(width+gap)
		var py=top+step*row
		var rec=s.rewards[i]
		stops.append([px,py,width,rec])
		if not rec[3].is_empty():tip("Reward"+str(i),Rect2(px,py-20,width,40),rec[3])

func layout():
	var shell=cliprect(L,42,R,1038,26)
	poly(shell,s.fill)
	gradient(L+1,275,R-1,985,Color("11132583"),Color("05060f90"))
	draw_roster(split)
	if has_mods:
		if abyss:
			var y=split+mh*.5
			art("ui/fissure_eye",Vector2(A+46,y),88,84)
			text("Luminaria",A+115,y-22,31,PURP,1,2)
			text("Fissures spread toward the Nexus while the Void is open.",A+115,y+20,24,BODY,1)
		elif altered:
			var cut=MID+21
			mods(A,split,cut-17 if fissure else B,s.origin,true)
			if fissure:
				line(cut,split+26,cut,chest-65,LINE,1.3)
				mods(cut+29,split,B,s.effects,false)
		else:
			mods(A,split,B,s.effects,false)
		trim(chest-46,A,B)
	# One explicit chest bonus even when the guaranteed drop also applies.
	var reward=s.bonus
	# The Rewarding bonus always stays next to the heading. The second
	# line is reserved for the Fissure guarantee if both apply.
	var headline=reward if not reward.is_empty() else s.guarantee
	title_rule("Treasure chest",A,chest,B,GOLD,headline,SKY if not reward.is_empty() else ROSE)
	if not reward.is_empty() and not s.guarantee.is_empty():text(s.guarantee,B,chest+38,21,ROSE,-1)
	for rec in stops:stat(rec[0],rec[1],rec[2],rec[3],cols)
	var gap=49 if cols==3 else 77
	var width=(B-A-gap*(cols-1))/float(cols)
	for k in range(1,cols):
		var xx=A+k*(width+gap)-gap*.5
		line(xx,top-17,xx,750,Color("363c52"),1.1)
	if s.rarity.is_empty():
		text("Equipment replaced by Origin rewards",A,832,24,SKY,1)
	else:draw_rarity()
	gradient(L+2,931,R-2,1008,Color("14172a"),Color("10142308"))
	trim(930,L+2,R-2,s.trim)
	text("On completion",A,981,30,TEXT,1,2)
	if s.stability_bonus>0:
		text("Includes +"+str(s.stability_bonus)+" Stability",A+222,981,20,SKY,1)
	var edge=balance(B,981,false) if not s.instability.is_empty() else B
	balance(edge,981,true)
	straight(shell+[shell[0]],s.trim,1.75)
	for i in [0,2,4,6]:
		var v=shell[i]
		var vv=shell[(i-1+8)%8]
		line(v.x,v.y,vv.x,vv.y,tint(tone,.92),2.1)

func backdrop(end):
	var x=L+1
	var r=R-1
	var y=43
	var bottom=end
	var sky=tx(s.scenery)
	var h=sky.get_height()*float(r-x)/sky.get_width()
	var off=.42 if not abyss else .55
	var start=off*(1-(bottom-y)/h)
	var ps=[Vector2(x,y+26),Vector2(x+26,y),Vector2(r-26,y),Vector2(r,y+26),Vector2(r,bottom),Vector2(x,bottom)]
	var uv=[]
	for p in ps:uv.append(Vector2((p.x-x)/(r-x),start+(p.y-y)/h))
	g.draw_polygon(PackedVector2Array(ps),PackedColorArray([Color("c5c6e0a0")]),PackedVector2Array(uv),sky)
	poly(ps,Color("07082045"))
	var blend=end-96
	var height=blend-y
	var mid=lerpf(y,blend,.5)
	var dark=Color("070a18ee")
	var clear=Color("06081b14")
	g.draw_polygon(PackedVector2Array([ps[0],ps[1],ps[2],ps[3],Vector2(r,mid),Vector2(x,mid)]),PackedColorArray([dark,dark,dark,dark,clear,clear]))
	gradient(x,mid,r,blend+25,clear,Color("090b18ff"))
	rect(x,blend+25,r-x,end-blend-25,Color("090b18"))
	trim(end,A,B,LINE)

# The roster uses actual TextureRects with the Compendium assets. Keep these
# separate from the icon strip and never paint floor shadows under enemies.
func build_roster(end):
	var total=rosters.size()
	if not total:return
	var section=Control.new()
	section.name="EnemyRoster"
	section.size=Vector2(R-L,end-42)
	section.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(section)
	var shortcase=end<380
	var usable=(B-A+22.0) if not boss or total>2 else 900.0
	stride=usable/total
	var feet=end-(82 if shortcase else 93)-clampf((end-410)*.24,0,41)
	var thumb=minf(feet-114,stride*1.09)
	for i in total:
		var info=rosters[i]
		var px=MID+(i-(total-1)*.5)*stride
		var tile=Control.new()
		tile.name="Enemy_"+info.id
		tile.position=Vector2(px-stride*.5,112)-position
		tile.size=Vector2(stride,end-112)
		tile.tooltip_text=info.title if info.known else "Undiscovered enemy"
		section.add_child(tile)
		var sprite=TextureRect.new()
		sprite.name="Idle"
		sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite.texture=tx(info.art)
		sprite.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var extent=sprite.texture.get_size()
		var max_w=minf(stride*.92,thumb*(1.70 if abyss else 1.48))
		sprite.size=extent*minf(thumb/extent.y,max_w/extent.x)
		sprite.position=Vector2((stride-sprite.size.x)*.5,feet-112-sprite.size.y)
		sprite.flip_h=abyss and i==1
		if not info.known or abyss:
			var fx=ShaderMaterial.new()
			fx.shader=silhouette_shader if not info.known else veil_shader
			if info.known:fx.set_shader_parameter("bounds",Vector4(0,0,1,1))
			sprite.material=fx
		tile.add_child(sprite)
		var title=info.title
		var font_size=26 if boss and total<=2 else (20 if total>=6 else 22)
		var space=stride-6
		var kind=1 if info.known else 0
		if measure(title,font_size,kind)>space+10 and " " in title:
			var cut=title.rfind(" ")
			if title.count(" ")>=2:
				var first=title.find(" ")
				if title.length()-2*first < 2*cut-title.length():cut=first
			title=title.left(cut)+"\n"+title.substr(cut+1)
			font_size-=1
		while font_size>16 and measure(title,font_size,kind)>space:font_size-=1
		var label=Label.new()
		label.name="EnemyName"
		label.add_theme_font_override("font",font_for(kind))
		label.add_theme_color_override("font_color",TEXT if info.known else MUTE)
		label.add_theme_font_size_override("font_size",font_size)
		label.add_theme_constant_override("line_spacing",-6)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		label.text=title
		var y=end-(55 if shortcase else 60)+(9 if info.role=="" and total<6 and not boss else 0)
		label.size=Vector2(stride,54)
		label.position=Vector2(0,y-112-27)
		tile.add_child(label)
		if label.size.x>stride+.5:push_error("Enemy title overflow "+info.id)
		if not info.role.is_empty():
			var rank_y=y+(31 if not shortcase else 25)+(10 if title.contains("\n") else 0)
			var rank=Label.new()
			rank.name="Rank"
			rank.text=info.role
			rank.mouse_filter=Control.MOUSE_FILTER_IGNORE
			rank.add_theme_font_override("font",medium)
			rank.add_theme_font_size_override("font_size",18)
			rank.add_theme_color_override("font_color",GOLD)
			rank.size=Vector2(stride,27)
			rank.position=Vector2(0,rank_y-112-13)
			rank.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			rank.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			tile.add_child(rank)

func draw_roster(end):
	backdrop(end)
	var total=rosters.size()
	var discovered=0
	for enemy in rosters:
		if enemy.known:discovered+=1
	var count=str(discovered)+" / "+str(total)+" discovered"
	text("Enemies",A,84,36,TEXT,1,2,330,true)
	if total==0:
		text("No planned combat",MID,(end+100)*.5,28,TEXT,0,1,920,true)
		return
	text(count,B,84,22,Color("c7d0f0"),-1,0,320,true)
	trim(87,A+162,B-measure(count,22)-24,Color("9298b063"))
	gem(A+159,87,4,Color("afbadb"))
	for tile in $EnemyRoster.get_children():
		var rank=tile.get_node_or_null("Rank")
		if rank:
			var center=rank.get_rect().get_center()+tile.position+position
			for signum in [-1,1]:gem(center.x+signum*(measure(rank.text,18,1)*.5+13),center.y+1,3.8,GOLD)

func mod_lines(items,width,n):
	var lines=[]
	for item in items:
		var current=""
		for word in item.split(" "):
			var candidate=current+" "+word if current else word
			if current and measure(candidate,n)>width:
				lines.append([current,false])
				current=word
			else:current=candidate
		lines.append([current,true])
	return lines

func mods(x,y,right,items,origin):
	var col=SKY if origin else PURP
	var title="Origin modifiers" if origin else "Unremovable debuffs"
	var compact=right-x<800
	var yy=y+37
	art("items/origin_shard" if origin else "ui/fissure_eye",Vector2(x+22,yy),47,37 if compact else 42)
	text(title,x+58,yy,30,col,1,2)
	if origin and s.pending:
		text("Choose one of two sets of Origin",x+12,y+85,22,BODY,1)
		text("modifiers when you enter this Echo.",x+12,y+118,22,BODY,1)
		return
	if origin:
		for i in items.size():
			var cy=yy+48+i*(33 if compact else 38)
			gem(x+21,cy+1,5,GOLD if items[i][2] else SKY,1.13)
			text(items[i][0],x+42,cy,21 if compact else 23,BODY,1,0,right-x-42)
		return
	var n=21 if compact else 23
	var width=right-x-42
	var lines=mod_lines(items,width,n)
	while n>17 and lines.size()>5:
		n-=1
		lines=mod_lines(items,width,n)
	var dy=minf(33 if compact else 38,(mh-88.0)/maxi(1,lines.size()-1))
	var start=true
	var check=""
	for i in lines.size():
		var cy=yy+45+i*dy
		if start:line(x+14,cy+1,x+27,cy+1,col,2.4)
		text(lines[i][0],x+42,cy,n,BODY,1,0,width)
		check+=("" if start else " ")+lines[i][0]
		start=lines[i][1]
		if start:
			visible_effects.append(check)
			check=""

func stat(x,y,w,rec,cols):
	var title=rec[0]
	var col=rec[2]
	var sz=42 if cols<3 else 35
	var px=x+sz*.52
	if ICONS.has(title):
		art(s.gem if title=="Gem drop" and s.gem else ICONS[title],Vector2(px,y),sz,sz)
	elif title=="Chest rolls":
		for i in [-1,1]:
			gem(px+6*i,y,9,INK,1.33,col)
			gem(px+6*i,y,3.6,col,1.15)
	else:
		gem(px,y,13,INK,1.18,col)
		star(px,y,10,col)
	var num=22 if cols==3 else 25
	var value_width=text(rec[1],x+w,y,num+1,col,-1,1)
	var start=x+sz+(11 if cols==3 else 15)
	var norm=text(title,start,y,num,BODY,1,0,x+w-start-value_width-12)
	var remain=w-(start-x)-norm-value_width-30
	if remain>37:
		for i in int(remain/8):g.draw_circle(Vector2(start+norm+16+i*8,y+5),1.1,Color("454966"),true,-1,true)
func draw_rarity():
	var rar=s.rarity
	var hues=[Color("e4e6f4"),Color("79dc9c"),Color("6bbdff"),Color("c391ff")]
	var labels=["Common","Uncommon","Rare","Epic"]
	var offset=A
	text("Item rarity",A,801,27,TEXT,1,2)
	var x0=A+170
	var bw=B-x0
	for i in rar.size():
		var col=hues[i]
		var u=bw*rar[i]/100.
		rect(x0,799,u-4,9,col)
		x0+=u
		var name=labels[i]
		var pct=str(rar[i]).trim_suffix(".0")+"%"
		var width=(B-A)/float(rar.size())
		var start=A+width*i
		var mid=start+.5*width
		var total=measure(name,22)+14+measure(pct,23,1)
		var px=mid-total*.5
		text(name,px,866,22,col,1)
		text(pct,px+total,866,23,col,-1,1)
		if i!=0:line(start,853,start,881,LINE,1.3)
func balance(x,y,stable):
	var label="Stability" if stable else "Instability"
	var col=Color("8ee6ec") if stable else PURP
	var val=s.stability if stable else s.instability
	var ww=text(val,x,y,27,col,-1,1)
	var labelw=text(label,x-ww-14,y,24,BODY,-1)
	var edge=x-ww-14-labelw-28
	gem(edge,y,10,INK,1.22,col)
	gem(edge,y,4.7,col,1.15)
	return edge-62

