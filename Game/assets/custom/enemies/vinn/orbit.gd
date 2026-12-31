extends Node2D
# Actor-local orbits and independent scene-space shock fronts. The references to
# the back stage never own the combat clock, even while a card is targeting.
const CORE=preload("res://assets/custom/enemies/vinn/orbit.gdshader")
const WAVE=preload("res://assets/custom/enemies/vinn/ward_space.gdshader")
const SNAP=Vector2(-66.,-279.)
const CENTER=Vector2(0.,-153.)
var stage
var satellites=[]
var bursts=[]
var age=0.
var guarded=false
var k=1.

func prepare(foot,zoom,back):
    stage=back
    position=foot
    k=zoom
    scale=Vector2.ONE*k
    visibility_changed.connect(sync_waves)

func sync_waves():
    if not is_visible_in_tree():
        for b in bursts:
            if is_instance_valid(b.copy):b.copy.hide()

func _exit_tree():
    for b in bursts:
        if is_instance_valid(b.copy):b.copy.queue_free()

func deploy(count):
    if satellites.size()>0:return
    age=0.
    guarded=false
    for j in count:
        var anchor=Node2D.new()
        add_child(anchor)
        var hole=ColorRect.new()
        hole.mouse_filter=Control.MOUSE_FILTER_IGNORE
        hole.size=Vector2(82.,82.)
        hole.position=-hole.size*.5
        hole.material=ShaderMaterial.new()
        hole.material.shader=CORE
        hole.material.set_shader_parameter("phase",float(j)*2.1)
        anchor.add_child(hole)
        satellites.append({"node":anchor,"mat":hole.material,"index":j,"phase":TAU*float(j)/float(count),"cool":0.})
    advance(0.)

func stop():
    for s in satellites:s.node.queue_free()
    satellites.clear()
    guarded=false

func collapse(safe,armed):
    if satellites.is_empty():return
    guarded=armed
    # Prefer the visible near arc for a hostile collapse. A protected orb
    # is marked in advance and must remain the one which actually collapses.
    var n=0
    if not safe:
        for i in range(1,satellites.size()):
            if satellites[i].node.scale.x>satellites[n].node.scale.x:n=i
    var s=satellites.pop_at(n)
    var center=s.node.position
    s.node.z_index=2
    s.mat.set_shader_parameter("cool",1. if safe else 0.)
    var copy=BackBufferCopy.new()
    copy.name="OrbitRefraction"
    copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    var wave=ColorRect.new()
    wave.mouse_filter=Control.MOUSE_FILTER_IGNORE
    wave.material=ShaderMaterial.new()
    wave.material.shader=WAVE
    copy.add_child(wave)
    stage.add_child(copy)
    copy.hide()
    bursts.append({"p":center,"orb":s,"t":0.,"safe":safe,"copy":copy,"wave":wave})
    queue_redraw()

func advance(delta):
    if satellites.is_empty() and bursts.is_empty():return
    age+=delta
    var frequency=age*1.72-.8
    for i in satellites.size():
        var s=satellites[i]
        var t=maxf(0.,age-.068*s.index)
        var u=smoothstep(.02,.84,t)
        var a=frequency+s.phase+(u-1.)*.86
        var depth=sin(a)
        var point=CENTER+Vector2(125.*cos(a),66.*depth+8.*sin(a*2.+age)).rotated(-.34)
        var arc=Vector2.from_angle(s.phase-1.6)*sin(PI*u)*86.
        var factor=smoothstep(0.,.22,t)*(1.+.17*depth+.18*exp(-pow((t-.22)*7.,2.)))
        s.node.position=SNAP.lerp(point,u)+arc
        s.node.scale=Vector2.ONE*maxf(.001,factor)
        # Draw the far arc before the body, above the painted arena and stage.
        s.node.z_index=0 if depth<0. and u>.65 else 1
        var mark=guarded and i==0
        s.cool=move_toward(s.cool,1. if mark else 0.,delta*5.5)
        s.mat.set_shader_parameter("age",age)
        s.mat.set_shader_parameter("cool",s.cool)
        s.mat.set_shader_parameter("flaring",.72*(1.-smoothstep(.05,.4,t))+.18*s.cool)
    for i in range(bursts.size()-1,-1,-1):
        var b=bursts[i]
        b.t+=delta
        var t=b.t
        if t>=.83:
            if is_instance_valid(b.copy):b.copy.queue_free()
            b.orb.node.queue_free()
            bursts.remove_at(i)
            continue
        b.orb.mat.set_shader_parameter("age",age+3.*t)
        b.orb.mat.set_shader_parameter("flaring",1.6*smoothstep(.0,.115,t))
        b.orb.node.scale=Vector2.ONE*maxf(.001,(1.-smoothstep(.03,.16,t))*(1.+.28*sin(t*24.)))
        b.orb.node.visible=t<.16
        if is_instance_valid(b.copy):
            b.copy.visible=t>.073 and is_visible_in_tree()
            if b.copy.visible:
                var screen=get_viewport_rect().size
                b.copy.transform=stage.get_global_transform_with_canvas().affine_inverse()
                b.wave.size=screen
                var pct=smoothstep(.07,.17,t)*(1.-smoothstep(.4,.83,t))
                var shader=b.wave.material
                shader.set_shader_parameter("origin",get_global_transform_with_canvas()*b.p)
                shader.set_shader_parameter("viewport_size",screen)
                shader.set_shader_parameter("radius",(t-.07)*(975. if b.safe else 1470.)*k)
                shader.set_shader_parameter("intensity",pct*(.73 if b.safe else 1.18))
                shader.set_shader_parameter("nova_scale",.49*k)
                shader.set_shader_parameter("blue_shift",1. if b.safe else 0.)
    queue_redraw()

func _draw():
    for b in bursts:
        var t=b.t
        var p=b.p
        var u=clampf((t-.08)/.59,0.,1.)
        var power=smoothstep(.045,.109,t)*(1.-smoothstep(.14,.64,t))
        if power<=.001:continue
        var hot=Color("74eaff") if b.safe else Color("ff1b40")
        var edge=Color("123ab8") if b.safe else Color("900017")
        var size=(84. if b.safe else 124.)*sqrt(u)
        for j in 17:
            var a=j*2.39996+.41*exp(-5.*u)
            var v=Vector2.from_angle(a)
            var r=size*(.52+.48*absf(sin(37.*j+.3)))
            var tip=p+v*r
            var tail=tip-v*(r*.36*(1.-u))
            var mid=tail.lerp(tip,.57)+v.orthogonal()*(sin(j*3.1+t*38.)*r*.069)
            var pts=PackedVector2Array([tail,mid,tip])
            draw_polyline(pts,Color(edge,power*.85),3.7*power+.1,true)
            draw_polyline(pts,Color(hot,power),1.6*power+.1,true)
        for j in 4:
            var a=j*PI*.5+t*3.
            draw_arc(p,maxf(.1,size*1.21),a,a+1.23-u,22,Color(hot,power*.68),2.85*power+.1,true)
        draw_circle(p,19.*power,Color(hot,power*.34))
        draw_circle(p,7.*power,Color(1.,.92,.8,power))
