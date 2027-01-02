extends Node2D
# One room-space seal per Seraph. Gameplay owns the mirror and stored damage.
const IVORY=Color("fffde6")
const SUN=Color("ffe480")
const OCHRE=Color("ec8518")
const FLAME=Color("ffab28")
const BRASS=Color("9d450c")
const SEPIA=Color("3d1818")
const LEAF=Color("6bffc1")
const AQUA=Color("dafff4")
const PINE=Color("047565")
const NIGHT=Color("100c26")
var body
var hero
var behind:Node2D
var gleam:Node2D
var tex:GradientTexture2D
var t=-10.
var h=-10.
var elapsed=0.
var result=-10.
var hand=Vector2.ZERO
var aim=Vector2.ZERO
var head=Vector2.ZERO
var soul=Vector2.ZERO
var foot=Vector2.ZERO
var chest=Vector2.ZERO
var top=Vector2.ZERO
var pose=0
var points=[]
var lines=[]
var light=0.
var back_parent

func setup(back,seraph,player):
    back_parent=back
    body=seraph
    hero=player
    tex=GradientTexture2D.new()
    tex.width=256
    tex.height=256
    tex.fill=GradientTexture2D.FILL_RADIAL
    tex.fill_from=Vector2(.5,.5)
    tex.fill_to=Vector2(1.,.5)
    var g=Gradient.new()
    g.offsets=PackedFloat32Array([0.,.04,.12,.28,.53,.78,1.])
    g.colors=PackedColorArray([Color.WHITE,a(Color.WHITE,.97),a(Color.WHITE,.71),a(Color.WHITE,.39),a(Color.WHITE,.14),a(Color.WHITE,.029),a(Color.WHITE,0.)])
    tex.gradient=g
    behind=Node2D.new()
    behind.name="Chapel"
    back.add_child(behind)
    behind.draw.connect(back_pass)
    gleam=Node2D.new()
    gleam.name="Lustre"
    var blend=CanvasItemMaterial.new()
    blend.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    gleam.material=blend
    add_child(gleam)
    gleam.draw.connect(light_pass)
    z_as_relative=false
    z_index=4

    body.tree_exiting.connect(queue_free,CONNECT_ONE_SHOT)
    hero.tree_exiting.connect(queue_free,CONNECT_ONE_SHOT)
    clear()

var paused=false
var stored_light=0

func _exit_tree():
    if is_instance_valid(behind) and not behind.is_queued_for_deletion():behind.queue_free()

func pause_clock(value):
    paused=value
    set_process(visible and not paused)
    for child in get_children():
        if child is AudioStreamPlayer:child.stream_paused=paused

func clear():
    hide()
    behind.hide()
    set_process(false)
    t=-10.
    h=-10.
    result=-10.
    pose=0
    for child in get_children():
        if child is AudioStreamPlayer:
            child.stop()
            child.queue_free()

func activate(age):
    t=age
    h=-10.
    result=-10.
    elapsed=0.
    show()
    behind.show()
    set_process(not paused)

func show_pose(index):
    if index==1:activate(0.)
    pose=index
    # Anchor the star to the second texture when the palm reaches forward.
    if index==2:t=23./60.
    if index==3:t=51./60.
    update_anchors()

func end_pose(active):
    pose=0
    if not active:clear()

func mirror(active,amount):
    stored_light=amount
    if active and not visible:
        # Continuing a saved fight restores the quiet mark without replaying the cast.
        activate(2.2)
        update_anchors()
    elif not active and pose==0 and visible:
        clear()

func receive(player):
    if not visible:activate(2.2)
    hero=player
    h=0.
    result=-10.
    update_anchors()

func arrive():
    if not visible:return
    h=59./60.
    result=0.
    update_anchors()

func _process(delta):
    var dt=minf(.05,delta)
    elapsed+=dt
    t+=dt
    if h>=0.:h+=dt
    if result>=0.:result+=dt
    update_anchors()

func update_anchors():
    if not is_instance_valid(body) or not is_instance_valid(hero) or not is_instance_valid(behind):
        queue_free()
        return
    var self_inv=get_global_transform_with_canvas().affine_inverse()
    behind.transform=back_parent.get_global_transform_with_canvas().affine_inverse()*get_global_transform_with_canvas()
    var sprite=self_inv*body.get_global_transform_with_canvas()
    var extent=body.texture.get_size()
    var palm=[Vector2(.29,.335),Vector2(.242,.286),Vector2(.260,.287),Vector2(.379,.32)][pose]
    var jewel=[Vector2(.49,.359),Vector2(.475,.353),Vector2(.53,.373),Vector2(.447,.368)][pose]
    var halo=[Vector2(.512,.119),Vector2(.495,.119),Vector2(.525,.113),Vector2(.504,.131)][pose]
    hand=sprite*(body.offset+palm*extent)
    chest=sprite*(body.offset+jewel*extent)
    top=sprite*(body.offset+halo*extent)
    if pose==0:
        chest.y+=5.*sin(elapsed*1.8)
    if pose==2 or pose==1:aim=hand
    foot=self_inv*hero.get_global_transform_with_canvas().origin
    soul=foot-Vector2(0,177)
    head=foot-Vector2(0,383+4.*sin(3.1*elapsed))
    light=pulse(t,.0,.35,1.27,2.1)*.52+pulse(h,0.,.23,1.21,2.02)*.58
    queue_redraw()
    behind.queue_redraw()
    gleam.queue_redraw()

func a(c,v):
    return Color(c,clampf(v,0.,1.))
func s(l,r,u):
    return smoothstep(l,r,u)
func bell(u,c,w):
    return exp(-pow((u-c)/w,2.))
func pulse(u,l,m,n,o):
    return s(l,m,u)*(1.-s(n,o,u))
func rnd(i):
    return fposmod(sin(i*234.507+127.17)*7068.82,1.)
func polar(theta,len_):
    return Vector2.from_angle(theta)*len_
func curve(p,q,u,lift):
    return p.lerp(q,u)+Vector2(0,4.*u*(1.-u)*lift)
func flare(layer,p,x,y,c,k):
    if k<=.002 or x<=.05 or y<=.05:return
    if layer==gleam and not drawing:
        points.append([p,x,y,c,k])
        return
    var v=Vector2(x,y)
    layer.draw_texture_rect(tex,Rect2(p-v,2.*v),false,a(c,k))
func facet(layer,p,d,length_,width,c,k):
    if k<.008 or width<.18 or length_<.8 or d.length_squared()<.5:return
    var w=d.orthogonal()*width
    layer.draw_colored_polygon(PackedVector2Array([p-d*length_*.33,p-w,p+d*length_,p+w]),a(c,k))
func sparkle(layer,p,r,k,c=IVORY,rot=0.):
    if k<=.003 or r<.2:return
    var d=Vector2.from_angle(rot)
    for i in [1,-1]:
        facet(layer,p,d*i,r*.75,r*.085,c,k)
        facet(layer,p,d.orthogonal()*i,r,r*.084,c,k)
    layer.draw_circle(p,r*.127,a(c,k),true,-1.,true)

# Glass needles at the edge of a revolving rose window.
func window(layer,p,r,spin,k,n,inside):
    if k<=.004 or r<2.:return
    for radius in [1.,.969,.786]:
        layer.draw_arc(p,r*radius,0.,TAU,104,a(FLAME,k*.85),2.6,true)
        layer.draw_arc(p,r*radius,0.,TAU,104,a(IVORY,k),1.2,true)
    for j in n:
        var ang=spin+TAU*j/n
        var d=Vector2.from_angle(ang)
        var l=p+r*d
        var y=1. if j%3==0 else .44
        facet(layer,l,d,r*.225*y,r*.019,SUN,k)
        layer.draw_circle(l,r*.013,a(IVORY,k),true,-1.,true)
        if inside:
            var stem=PackedVector2Array()
            for u in 15:
                var v=u/14.
                stem.append(p+polar(ang+TAU*v/n,r*(.786+.178*pow(sin(PI*v),.58))))
            layer.draw_polyline(stem,a(SUN,k*.92),1.65,true)
            facet(layer,p+d*r*.747,-d,r*.16,r*.013,SUN,k*.83)
            if j%3==0:
                layer.draw_arc(l,r*.043,0.,TAU,18,a(IVORY,k),1.6,true)

func back_pass():
    if t<0:return
    var layer=behind
    layer.draw_rect(Rect2(-3400,-2400,8400,5600),a(NIGHT,light))
    var rise=pulse(t,0.,.43,.93,1.64)
    var burst=pulse(h,.67,.99,1.35,2.02)
    var sun=chest+Vector2(0,24)
    var power=rise*.83+burst
    if power>.001:
        var v=1.-pow(1.-s(0.,.73,t),3.) if h<.62 else s(.62,1.06,h)
        var r=lerpf(144.,294.,v)+23.*burst
        flare(layer,sun,2.1*r,1.86*r,OCHRE,.50*power)
        # Backlight lies behind the original six wings.
        for j in 48:
            var d=Vector2.from_angle(j*TAU/48+elapsed*.055)
            var length_=r*(.46+.47*rnd(j))
            facet(layer,sun+d*r*.75,d,length_,r*(.01+.038*rnd(j+18)),SUN,power*(.08+.22*rnd(j+67)))
        window(layer,sun,r,-elapsed*.117,power*.82,24,true)
        window(layer,sun,r*.734,elapsed*.213,power*.57,15,false)
    var v=pulse(t,.63,.94,1.33,1.93)+pulse(h,0.,.21,.47,.97)
    if v>.001:
        var cold=h>=0.
        var color=LEAF if cold else FLAME
        flare(layer,soul,239.,302.,color,.42*v)
        for j in 17:
            var dx=(j-8)*15.
            var start=foot+Vector2(dx,-14)
            var d=(.45+.53*rnd(j))*390.
            facet(layer,start-Vector2(0,d*.25),Vector2.UP,d*.75,6.+rnd(j+23)*6,color,.26*v)
        for j in 3:
            var ellipse=PackedVector2Array()
            for i in 77:ellipse.append(foot+Vector2(cos(TAU*i/76.)*(122.-10.*j),sin(TAU*i/76.)*(19.-2.*j)-4.-j*4.))
            layer.draw_polyline(ellipse,a(color,v*(1.-j*.27)),2.2,true)


# Each wing is four individual gilt feathers. Bend each quill as the seal opens.
func feather(p,d,len_,w,k,shine,c):
    if k<.01 or len_<2.:return
    var u=d.orthogonal()
    var outline=PackedVector2Array()
    var ridge=PackedVector2Array()
    var inner=PackedVector2Array()
    for j in 17:
        var v=j/16.
        var q=p+d*len_*v+u*w*.84*sin(v*PI)
        var r=w*pow(maxf(0.,sin(PI*v)),.72)*(1.12-.43*v)
        outline.append(q-u*r)
        ridge.append(q+u*.16*r)
        inner.insert(0,q+u*r)
    var edge=outline+inner
    for j in range(2,16):
        var l=17-j
        draw_colored_polygon(PackedVector2Array([outline[j-1],outline[j],ridge[j],ridge[j-1]]),a(OCHRE.lerp(SUN,shine),k))
        draw_colored_polygon(PackedVector2Array([ridge[j-1],ridge[j],inner[l-1],inner[l]]),a(c,k))
    draw_polyline(edge,a(BRASS,k*.93),1.85,true)
    draw_polyline(ridge,a(IVORY,k),1.8,true)
    draw_polyline(inner,a(SUN,k),1.45,true)

func seal(p,z,k,reveal,cool,beat):
    if k<=.01 or z<.05:return
    var r=32.*z
    var c=IVORY.lerp(AQUA,cool)
    flare(self,p,114*z,102*z,SEPIA,k*.94)
    flare(self,p,142*z,95*z,FLAME,k*.69)
    # Reflect the entire local wing. Recomputing orthogonal() after reflecting
    # only its direction would invert the bend and swap the gold edge.
    for side in [-1.,1.]:
        draw_set_transform_matrix(Transform2D(Vector2(side,0),Vector2.DOWN,p))
        for j in range(3,-1,-1):
            var theta=-.64+.30*j+.14*sin(beat+j*.5)+.78*(1.-reveal)
            var d=Vector2(cos(theta),sin(theta))
            var root=Vector2(17.+j,-9.+j*6)*z
            var length_=(98.-15.*j)*z*reveal
            if reveal>.03:
                feather(root,d,length_,(9.4-.8*j)*z,k,reveal*.28,c)
                if j==0:sparkle(self,root+d*length_,z*9.,k)
    draw_set_transform_matrix(Transform2D.IDENTITY)
    draw_circle(p,r*1.04,a(SEPIA,k),true,-1.,true)
    draw_arc(p,r*1.06,0.,TAU,54,a(SUN,k),2.1,true)
    for i in 8:
        var d=Vector2.from_angle(i*PI/4.)
        var base=p+d*r*.73
        var big=i%4==2
        facet(self,base,d,r*(1.09 if big else .64),r*.27,BRASS,k)
        facet(self,base,d,r*(.99 if big else .54),r*.20,SUN,k)
    draw_circle(p,r*.84,a(BRASS,k),true,-1.,true)
    draw_circle(p,r*.76,a(FLAME.lerp(LEAF,cool),k),true,-1.,true)
    draw_circle(p,r*.64,a(Color("6a2430").lerp(PINE,cool),k),true,-1.,true)
    sparkle(self,p,r*.68,k,c)
    sparkle(self,p,r*.34,k,c,PI*.25)
    flare(gleam,p,r*1.68,r*1.68,FLAME.lerp(LEAF,cool),k*.42)

# A narrow spear of light travels out. A larger braid returns a portion of the heal.
func braid(p,q,v,returning):
    if v<0. or v>1.55:return
    var tip=clampf(v,0.,1.)
    var tail=clampf((v-.27)/1.16,0.,1.)
    var lift=-174. if returning else -126.
    var alive=1.-s(1.,1.43,v)
    var color=LEAF.lerp(SUN,s(.27,.96,tip)) if returning else SUN
    var u=curve(p,q,tip,lift)
    if tip-tail<.003:return
    for lane in [-1,1,0]:
        var pts=PackedVector2Array()
        for i in 45:
            var x=lerpf(tail,tip,i/44.)
            var y=(46. if returning else 19.)*lane*sin((x*2.7-v*1.3)*TAU+.62)*sin(x*PI)*sin(i*PI/44.)
            pts.append(curve(p,q,x,lift)+Vector2(0,y))
        var major=lane==0
        var c=OCHRE.lerp(LEAF if lane<0 else AQUA,(1.-s(.1,.76,tip)) if returning else 0.)
        draw_polyline(pts,a(SEPIA,.36*alive),10. if major else 4.,true)
        draw_polyline(pts,a(c,alive),8. if major else 3.,true)
        draw_polyline(pts,a(IVORY,alive),3.6 if major else 1.4,true)
        lines.append([pts,a(c,.18*alive),22. if major else 6.])
    for i in (38 if returning else 21):
        var trail=(.024+.49*rnd(18+i))
        var x=v-trail
        if x<=0. or x>=1.:continue
        var f=sin(PI*x)
        var off=(rnd(8+i)-.5)*f*(170. if returning else 99.)
        var pt=curve(p,q,x,lift)+Vector2(0,off)
        var d=(q-p+Vector2(0,(4.-8.*x)*lift)).normalized()
        var size=(.24+rnd(i))*f
        facet(self,pt,d,30.*size,3.8*size,color,alive*.94)
        if i%4==0:sparkle(self,pt,size*11.,alive)
        flare(gleam,pt,32,28,color,.38*f)
    var b=1.-s(.99,1.08,v)
    flare(self,u,95.,85.,color,b*.87)
    flare(gleam,u,128.,83.,color,b*.8)
    sparkle(self,u,44.,b)
    if returning:
        draw_circle(u,14.*b,a(IVORY,b),true,-1.,true)
        sparkle(self,u,32.,b,SUN,.64)

func rain(p,age,k,heal_color,dist,count):
    if age<0 or age>1.75 or k<.002:return
    for j in count:
        var v=clampf((age-rnd(13+j)*.21)/(.54+.76*rnd(j)),0.,1.)
        if v<=.001 or v>=.993:continue
        var ang=TAU*(j+.21*rnd(j+1))/count
        var d=Vector2.from_angle(ang)
        var r=dist*(.24+.84*rnd(j*7+3))*(1.-pow(1.-v,3.))
        var pos=p+d*(r+20.)+Vector2(14.*sin(j+4.*v)*v,51.*v*v)
        var w=(1.-v)*k
        if j%3==0:
            sparkle(self,pos,(9.+13.*rnd(j))*w,w,IVORY,ang+v*.54)
        else:
            facet(self,pos,d,23.*w,(1.+4.*rnd(j))*w,heal_color,w)
        flare(gleam,pos,27.,24.,heal_color,.63*w)

func _draw():
    points.clear()
    lines.clear()
    if t<0:return
    var cast=pulse(t,.0,.23,.49,.79)
    var c0=bell(t,.414,.082)
    var stamp=bell(t,.95,.16)
    var starts=s(.845,1.005,t)
    var take=pulse(h,.0,.175,.44,.88)
    var hit=bell(result,.074,.18)
    var circle_size=64.+16.*sin(t*3.)+33.*s(.36,.8,t)
    if cast>.003:
        flare(self,aim,156.,156.,BRASS,cast*.84)
        window(self,aim,circle_size,t*2.,cast,12,false)
        for j in 17:
            var v=fposmod(t*1.62+rnd(j),1.)
            var dest=aim+polar(TAU*rnd(8+j)+v*.52,(1.-v)*194.)
            sparkle(self,dest,13.*sin(PI*v),cast,SUN)
        sparkle(self,aim,52.*cast,cast)
    braid(aim,head,(t-.39)/.56,false)
    if t>.7 and t<1.73:
        var v=s(.69,1.44,t)
        window(self,head,36.+109.*v,-v*.9,pulse(t,.71,.97,1.02,1.44),12,false)
        rain(head,t-.92,1.,SUN,174.,32)
    if starts>.001:
        # Keep the emblem above the hair and well away from the heal number.
        var size=starts*(.68+.46*stamp+.14*bell(t,1.21,.2)+.32*take+.034*sin(3.6*elapsed))
        var power=.94+.055*sin(elapsed*3.)
        var wings=s(.78,1.08,t)*(.94+.05*sin(3.7*elapsed))
        seal(head,size,power,wings,take,elapsed*4.)
        if stamp>.025:
            for i in [1,-1]:
                var o=head+Vector2(93*i,0)
                draw_line(o,o+Vector2(0,239.*s(.87,1.16,t)),a(SUN,stamp*.9),1.6,true)
                sparkle(self,o+Vector2(0,239.*s(.87,1.16,t)),14.,stamp)
    if h>=0:
        if h<.91:
            for j in 17:
                var v=clampf((h-rnd(j)*.25)*2.65,0.,1.)
                if v<=.001 or v>=.999:continue
                var root=soul+Vector2((rnd(65+j)-.5)*242.,76.+98.*rnd(71+j))
                var q=root.lerp(head,v)+Vector2(sin(j*11.)*sin(v*PI)*29.,0)
                var d=(head-q).normalized()
                facet(self,q,d,27.*sin(PI*v),3.2,LEAF,1.)
                flare(gleam,q,21.,34.,LEAF,.72)
        braid(head,chest,(h-.226)/.757,true)
    if result>=-.18:
        var flash=pulse(result,-.12,.025,.17,.79)
        var a1=1.-pow(1.-s(-.05,.81,result),3.)
        if flash>.002:
            window(self,chest,52.+119.*a1,elapsed*.22,flash*.94,18,false)
            for i in 14:
                var d=Vector2.from_angle(i*TAU/14.+.17)
                var r=41.+a1*87.
                facet(self,chest+d*r,d,75.*flash,5.2*flash,SUN,flash)
        rain(chest,result,1.,SUN,226.,57)
    # A quiet, persistent jewel at his cuirass mirrors the seal on the hero.
    var ready=s(.8,1.22,t)
    var stored=s(.0,.49,result) if result>=0. else (1. if stored_light>0 and h<0. else 0.)
    var c=SUN.lerp(LEAF,.28*stored)
    if ready>.001:
        var r=(20.+8.*stored)*(1.+.08*sin(4.3*elapsed))
        draw_arc(chest,r,0.,TAU,45,a(c,ready*.8),1.75,true)
        for i in 8:
            var d=Vector2.from_angle(i*PI/4.+elapsed*.67)
            facet(self,chest+d*r,d,10.+5.*stored,2.4,c,ready)
        sparkle(self,chest,r*.83,ready)
    flare(gleam,chest,82.+72.*hit,82.+72.*hit,FLAME,.62*ready)
    sparkle(self,chest,69.*hit,hit)
    if c0>.01:rain(aim,t-.35,cast,SUN,102.,12)


var drawing=false
func light_pass():
    if t<0:return
    drawing=true
    for v in points:flare(gleam,v[0],v[1],v[2],v[3],v[4])
    for v in lines:gleam.draw_polyline(v[0],v[1],v[2],true)


    var prep=pulse(t,.0,.24,.46,.88)
    var impact=bell(t,.958,.093)
    var cast=bell(t,.412,.092)
    var hit=bell(result,.079,.13)
    var send=bell(h,.25,.13)
    flare(gleam,aim,132.,132.,FLAME,.77*prep)
    flare(gleam,aim,311.,6.+12.*cast,IVORY,.83*cast)
    flare(gleam,head,241.,11.,SUN,impact)
    flare(gleam,head,156.,128.,SUN,impact*.61)
    flare(gleam,head,177.,122.,LEAF,send*.84)
    flare(gleam,chest,288.,206.,FLAME,hit*.87)
    flare(gleam,chest,371.,13.,IVORY,hit*.86)
    flare(gleam,chest,8.,179.,SUN,hit*.82)
    var restore=bell(result,.465,.156)
    flare(gleam,chest,123.,114.,LEAF,restore*.78)
    flare(gleam,chest,193.,6.,IVORY,restore*.62)
    flare(gleam,top,71.,64.,SUN,.24*prep+.52*hit)


    drawing=false
