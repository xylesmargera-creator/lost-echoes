extends Node2D
var serif=FontFile.new()
var fixed=FontFile.new()
var back
var f=-1.
var center=Vector2.ZERO
var palm=Vector2.ZERO
var arrived=[]
var returned=[]
const DRAW=Vector2(75,800)
const DISCARD=Vector2(1848,925)
const IVORY=Color("fff0d2")
const RUBY=Color("ff7c72")
const PALE=Color("d4d7ed")
const DARK=Color("0a0712")
const GOLD=Color("ffcca0")
var gap=10.
func setup():
    serif=load("res://fonts/kreon_bold.ttf")
    fixed=load("res://fonts/source_code_pro_semibold.ttf")
    back=load("res://assets/custom/cards/shared_card_back.png")
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
func frame_at(i,c,hand):
    f=i
    center=c
    palm=hand
    queue_redraw()
func label(s,pos,size,tint,font=serif,align=0):
    var dx=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
    var a=(pos-Vector2(dx*(.5+.5*align),0)).round()
    draw_string_outline(font,a,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,7,Color(DARK,tint.a*.96))
    draw_string(font,a,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)
func gem(p,r,tint):
    draw_colored_polygon(PackedVector2Array([p+Vector2(-r,0),p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r)]),tint)
func reset():
    draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
func pulse(at,width):
    var t=(f-at)/width
    return exp(-t*t)
func path_at(t,j,intake):
    if intake:
        # The pile launches the back onto an orbit. Tighten the orbit into the centre.
        var theta=.409+.16*sin(t*PI)-4.5*pow(t,2.83)
        var r=DISCARD.distance_to(center)*pow(1.-t,1.26)
        var p=center+Vector2.from_angle(theta)*r
        p.y+=sin(t*PI)*(clampf(j-(amount-1)*.5,-2.,2.))*23.
        return p.lerp(DISCARD,1.-smoothstep(0.,.09,t))
    j=fmod(j,5.)
    var launch=center+Vector2(113.-42.*j,485.+37.*j)
    var cross=Vector2(536.+36.*j,991.+19.*j)
    return center.bezier_interpolate(launch,cross,DRAW,t)
func ribbon(pts,weight,k):
    var c=PackedColorArray()
    for i in pts.size():
        var t=i/float(pts.size()-1)
        c.append(Color(PALE,t*t*k))
    draw_polyline_colors(pts,c,weight,true)
func carry(t,j,intake):
    var p=path_at(t,j,intake)
    var trail=PackedVector2Array()
    for q in 14:
        trail.append(path_at(maxf(.0,t-.013*(13-q)),j,intake))
    var vis=sin(t*PI)
    if t>.02:
        ribbon(trail,15.,.23*vis)
        ribbon(trail,4.,.70*vis)
    var k=(1.-smoothstep(.68,1.,t)) if intake else smoothstep(0.,.20,t)
    var w=(42.+98.*pow(vis,.72))*k
    if w<1.:return
    var rot=(.34-.82*sin(t*PI)-3.4*t*t+.14*(j-2)) if intake else (-2.32+2.6*t+.31*sin(t*PI+j))
    var pitch=.31+.69*abs(cos(4.05*t-.53+j*.42))
    draw_set_transform(p,rot,Vector2(w*pitch,w*1.40))
    var heat=smoothstep(.57,.84,t) if intake else 1.-smoothstep(.04,.32,t)
    draw_texture_rect(back,Rect2(-.5,-.5,1.,1.),false,Color(1.+heat,.99-.48*heat,1.-heat*.45,smoothstep(.02,.17,k)))
    reset()
func flash():
    var a=(f-94.)/13.
    if a<0. or a>1.:return
    var strength=(1.-a)*(1.-a)
    for i in 12:
        var n=Vector2.from_angle(i*2.39996)
        var side=n.orthogonal()
        var p=palm+n*(a*40.+5.)
        var reach=19.+21.*abs(cos(i*3.4))
        draw_colored_polygon(PackedVector2Array([p-side*2.,p+n*reach,p+side*2.]),Color(RUBY,strength))
    draw_circle(palm,8.*strength,Color(IVORY,strength),true,-1.,true)
var amount=0
var turns=0
func _draw():
    if f<0:return
    if f>=277 and f<765:
        var alpha=smoothstep(277.,292.,f)
        var p=center+Vector2(0,89)
        label(str(turns)+(" turn" if turns==1 else " turns"),p,31,Color(IVORY,alpha))
        for j in 3:
            gem(p+Vector2((j-1)*21,17),6.,Color(RUBY if j<turns else Color("534352"),alpha))
        label(str(amount)+" HELD",p+Vector2(0,48),20,Color(PALE,alpha),fixed)
    elif f>=100 and f<267:
        var alpha=smoothstep(100.,120.,f)*(1.-smoothstep(236.,267.,f))
        label("Event Horizon",Vector2(960,215),41,Color(IVORY,alpha))
    for j in amount:
        var to_core=(f-124.-gap*j)/56.
        var to_draw=(f-782.-gap*j)/52.
        if to_core>=0. and to_core<1.:carry(to_core,j,true)
        if to_draw>=0. and to_draw<1.:carry(to_draw,j,false)
    flash()
