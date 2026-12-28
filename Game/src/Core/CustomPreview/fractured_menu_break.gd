extends Node2D
# Crack rays and independently released facets share the exact same vertices.
const VIEW := Vector2(1920,1080)
const HIT := Vector2(1494,398)
const INK := Color(.006,.002,.013)
const ICE := Color(.86,.91,1.)
const BLOOD := Color(.89,.016,.045)
const CONTACT := .60
var snapshot:Texture2D
var facets:Array[Dictionary]=[]
var rays:Array[Dictionary]=[]
var chips:Array[Dictionary]=[]
var shards:Node2D
var lines:Node2D
var rng:=RandomNumberGenerator.new()
var clock:=0.
var coverage:=0.
var below:TextureRect

func rnd(a:float,b:float):
    return rng.randf_range(a,b)

func set_source(texture:Texture2D):
    snapshot=texture
    below.texture=texture
    show()

func clear_source():
    hide()
    snapshot=null
    below.texture=null
    shards.queue_redraw()
    lines.queue_redraw()

func build():
    hide()
    rng.seed=992818
    below=TextureRect.new()
    below.mouse_filter=Control.MOUSE_FILTER_IGNORE
    below.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    below.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
    below.size=VIEW
    add_child(below)
    shards=Node2D.new()
    add_child(shards)
    var mat:=ShaderMaterial.new()
    mat.shader=preload("res://shaders/custom/fractured_menu_break.gdshader")
    mat.set_shader_parameter("glass",preload("res://assets/custom/environments/fractured_mirror/fractured_mirror_distance_v3.png"))
    shards.material=mat
    shards.draw.connect(cast)
    lines=Node2D.new()
    add_child(lines)
    lines.draw.connect(cracks)
    var angles:Array[float]=[]
    for end in [Vector2.ZERO,Vector2(VIEW.x,0),VIEW,Vector2(0,VIEW.y)]:
        angles.append((end-HIT).angle())
    for i in 27:
        var a:float=TAU*(i+rnd(-.36,.36))/27.-PI
        if angles.all(func(b):return absf(angle_difference(b,a))>.079):
            angles.append(a)
    angles.sort()
    for i in angles.size():
        var a:=angles[i]
        var gap:=minf(absf(angle_difference(a,angles[i-1])),absf(angle_difference(a,angles[(i+1)%angles.size()])))
        var aim:=Vector2.from_angle(a)
        var length:=minf(((VIEW.x if aim.x>0 else 0.)-HIT.x)/aim.x,((VIEW.y if aim.y>0 else 0.)-HIT.y)/aim.y)
        var at:float=rnd(22.,69.)
        var ray:=PackedVector2Array([HIT])
        while at<length*.89:
            var delta:float=rnd(-.36,.36)*gap
            var point:=HIT+aim.rotated(delta)*at
            if Rect2(Vector2.ZERO,VIEW).has_point(point):
                ray.append(point)
            at=at*rnd(1.40,1.91)+rnd(26,83)
        ray.append((HIT+aim*length).clamp(Vector2.ZERO,VIEW))
        rays.append({"path":ray,"start":rnd(0.,.11) if i%3 else -.02,"speed":rnd(3000,5850),"weight":rnd(.46,1.2) if i%4 else 1.65,"seed":rng.randf()})
    for i in rays.size():
        var a:PackedVector2Array=rays[i].path
        var b:PackedVector2Array=rays[i-1].path
        add_facet(HIT,a[1],b[1])
        var j:=1
        var k:=1
        while j<a.size()-1 or k<b.size()-1:
            if k==b.size()-1 or (j<a.size()-1 and a[j+1].distance_to(HIT)<b[k+1].distance_to(HIT)):
                add_facet(a[j],a[j+1],b[k])
                j+=1
            else:
                add_facet(a[j],b[k+1],b[k])
                k+=1
    facets.sort_custom(func(a,b):return a.depth<b.depth)
    coverage/=VIEW.x*VIEW.y
    assert(absf(coverage-1.)<.00005)
    for k in 195:
        var dir:=Vector2.from_angle(rng.randf()*TAU)
        chips.append({"p":HIT+dir*rnd(3,220),"v":dir*rnd(277.,1650.)+Vector2(-172,-207),"life":rnd(.36,1.31),"seed":rng.randf(),"s":rnd(2,26)})

func add_facet(a:Vector2,b:Vector2,c:Vector2):
    var area:=absf((b-a).cross(c-a))*.5
    coverage+=area
    var mid:=(a+b+c)/3.
    var radius:=(mid-HIT).length()
    var axis:=Vector3(rnd(-1,1),rnd(-1,1),rnd(-.5,.5)).normalized()
    var dir:=(mid-HIT).normalized().rotated(rnd(-.27,.27))
    var depth:float=rnd(-.81,1.27)
    var force:Vector2=dir*rnd(360.,935.)+Vector2(-82,rnd(-359.,-82.))
    var seed:=rng.randf()
    facets.append({"mid":mid,"uv":PackedVector2Array([a/VIEW,b/VIEW,c/VIEW]),"pts":[a-mid,b-mid,c-mid],"axis":axis,
        "depth":depth,"spin":rnd(2.4,8.7)*(-1 if rng.randf()<.5 else 1),"v":force,"g":rnd(910,1790),"lag":radius*.000108+rnd(.0,.034),
        "colors":PackedColorArray([Color(1,0,0,seed),Color(0,1,0,seed),Color(0,0,1,seed)])})

func pose(t:float):
    clock=t
    below.visible=t<=CONTACT
    shards.material.set_shader_parameter("time",t)
    shards.queue_redraw()
    lines.queue_redraw()

func cast():
    if snapshot==null: return
    for item in facets:
        var dt:float=maxf(0.,clock-CONTACT-item.lag)
        var rot:=Basis(item.axis,item.spin*dt)
        var pos:Vector2=item.mid+item.v*dt+Vector2(0.,item.g*dt*dt)
        var points:=PackedVector2Array()
        for v in item.pts:
            var line:=rot*Vector3(v.x,v.y,0.)
            var f:float=1./maxf(.27,1.-line.z/1420.-dt*item.depth*.76)
            points.append(pos+Vector2(line.x,line.y)*f)
        shards.draw_primitive(points,item.colors,item.uv,snapshot)

func vein(a:Vector2,b:Vector2,seed:float,width:float,energy:float,heat:float):
    var norm:=(b-a).normalized().orthogonal()
    var parts:=clampi(int(a.distance_to(b)/33.),2,18)
    var first:=a
    for h in range(1,parts+1):
        var f:=float(h)/parts
        var p:=h*9.31+seed*79.52
        var offset:=sin(p*.62)*2.1+cos(p*1.32)*1.7
        var next:=a.lerp(b,f)+norm*(0.0 if h==parts else offset*minf(1.,a.distance_to(b)*.016))
        var strong:=width*(.63+.32*sin(p)+.31*absf(offset)*.34)
        var shimmer:=.5+.5*cos(p+seed)
        var t:=energy*(.51+.49*shimmer)
        lines.draw_line(first,next,Color(INK,energy),strong*3.1,true)
        var d:=norm*(strong+0.29)
        lines.draw_line(first+d,next+d,Color(ICE,t),1.28,true)
        if heat>.0:
            lines.draw_line(first,next,Color(BLOOD,t*.16*heat),strong*5.2,true)
            lines.draw_line(first,next,Color(BLOOD,energy*heat),strong*1.23,true)
        if sin(p*4.+seed*21.)>.46:
            var tooth:=(next-first)*(.43+.61*shimmer)+norm*signf(offset)*(6.+shimmer*15.)
            var outer:=next+tooth
            lines.draw_line(next,outer,Color(INK,energy),1.65,true)
            lines.draw_line(next+norm,outer+norm,Color(ICE,t*.92),.88,true)
            lines.draw_line(outer,outer+tooth.rotated(.23+.53*cos(p*13.))*(.2+.65*absf(sin(p))),Color(ICE,t*.82),.79,true)
        first=next

func cracks():
    var dt:=clock-CONTACT
    if dt<=.055:
        for crack in rays:
            var dist:float=(clock-crack.start)*crack.speed
            if dist<=0.: continue
            var path:PackedVector2Array=crack.path
            var force:float=crack.weight
            for j in range(1,path.size()):
                var a:Vector2=path[j-1]
                var b:Vector2=path[j]
                var prog:=clampf((dist-a.distance_to(HIT))/a.distance_to(b),0.,1.)
                if prog<=0.: break
                var tip:=a.lerp(b,prog)
                var wide:float=force*(1.72+.57*smoothstep(.22,.6,clock))*clampf(1.47-j*.16,.28,1.)
                var power:float=(1.-smoothstep(.59,.656,clock))*smoothstep(335.,790.,a.x)
                var heat:=smoothstep(1.05,1.58,force)*(.64+.33*cos(j+.5))
                vein(a,tip,crack.seed+j*.34,wide,power,heat)
    if dt<=0.:return
    for ch in chips:
        if dt>ch.life: continue
        var q:Vector2=ch.p+ch.v*dt+Vector2(0,760*dt*dt)
        var s:Vector2=Vector2.from_angle(ch.seed*37.+dt*(2.+ch.seed*7.))*ch.s
        var d:=s.orthogonal()*.22*cos(dt*13.+ch.seed*14.)
        var glow:float=pow(.5+.5*cos(dt*14.+ch.seed*52.),4.)
        var col:=INK.lerp(ICE if ch.seed>.14 else BLOOD,.08+glow*.92)
        col.a=1.-smoothstep(ch.life*.55,ch.life,dt)
        lines.draw_primitive(PackedVector2Array([q-s,q+s*.53+d,q+s*.24-d]),PackedColorArray([col]),PackedVector2Array())
