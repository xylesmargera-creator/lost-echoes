extends Node2D
# Sampling by attack frame keeps every flash locked to the actual hit.
const SOFT=preload("res://assets/custom/vfx/echelon_specter/effekseer/textures/soft_light.png")
const IVORY=Color("fff3dc")
const HOT=Color("fffbe6")
const RED=Color("ff1438")
const ROSE=Color("ff4763")
const DARK=Color("4e062a")
const WHITE=Color.WHITE
const AMBER=Color("ff912f")
const RIM=preload("res://assets/custom/vfx/echelon_fire/rim.gdshader")
const PHASE=preload("res://assets/custom/vfx/echelon_fire/phase.gdshader")
const STYLES={"Rifle":0,"Breaking":1,"Minigun":2,"Piercing":4,"Pistol":7,"Single":8,"Double":9,"Hunt":10,"Mark":10,"Blaster":5,"Breach":6,"Rapid":11,"Overdrive":12,"Ambush":13}
var k
var rapid=false
var breacher=false
var core=Vector2.ZERO
var last_trigger=-1.
var events=[]
var clock=0.
var barrel=Vector2.ZERO
var target=Vector2.ZERO
var primary
var edge
var boss
var thrust
var shatter
var gunlight=0.
var damage=0.
var lx=0.
var delay=0.
var floor_y=0.
var body
var hero
var bounds
var pause_check
var done=false
var mark=false
var gun_rim
var hero_rim

func rim_layer():
    var sprite=Sprite2D.new()
    sprite.material=ShaderMaterial.new()
    sprite.material.shader=RIM
    sprite.show_behind_parent=true
    add_child(sprite)
    sprite.hide()
    return sprite

func prepare(style,source,receiver,rect,paused):
    k=STYLES[style]
    mark=style=="Mark"
    rapid=k==11 or k==12
    breacher=k==5 or k==6
    boss=k>=8
    shatter=k in [1,6]
    primary=Color("ff0e60") if k==12 else Color("ff162e") if k in [4,5,6,7] else Color("fa153b")
    edge=Color("ff8fc9") if k==12 else Color("ffaf64") if k in [1,5,6,7] else Color("ff866e") if k<5 else Color("ff7895")
    thrust={0:.8,1:1.08,2:.67,4:.95,5:1.03,6:1.33,7:.68,8:1.06,9:1.,10:1.16,11:.83,12:.97,13:1.22}[k]
    delay=0. if boss else 11. if breacher or k==7 else 9. if k in [2,4] else 6.
    body=source
    hero=receiver
    bounds=rect
    pause_check=paused
    if k==13:
        begin_phase()
        return
    gun_rim=rim_layer()
    hero_rim=rim_layer()
    if body!=null:refresh()

# Phase time comes from the live camera beats. Release is frame zero.
# Keep the original material references so an interrupted cast restores both actors.
var home=Vector2.ZERO
var site=Vector2.ZERO
var shade
var source_fx
var hero_fx
var source_prior
var hero_prior
var voices=[]

func phase_material():
    var mat=ShaderMaterial.new()
    mat.shader=PHASE
    mat.set_shader_parameter("lit",Vector3(primary.r,primary.g,primary.b))
    mat.set_shader_parameter("fill",.18)
    return mat

func begin_phase():
    lx=-69.
    home=local_of(body)*Vector2.ZERO
    site=home
    source_prior=body.material
    hero_prior=hero.material
    source_fx=phase_material()
    hero_fx=phase_material()
    body.material=source_fx
    hero.material=hero_fx
    var back=get_parent().get_node_or_null("%BackCombatVfxContainer")
    if back!=null:
        shade=ColorRect.new()
        shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
        shade.color=Color.TRANSPARENT
        shade.position=Vector2(-3200,-2200)
        shade.size=Vector2(7200,5200)
        back.add_child(shade)

func track(player):
    voices.append(player)

func close_phase():
    if source_fx==null:return
    if is_instance_valid(body) and body.material==source_fx:body.material=source_prior
    if is_instance_valid(hero) and hero.material==hero_fx:hero.material=hero_prior
    source_fx=null
    hero_fx=null
    if is_instance_valid(shade):
        shade.hide()
        shade.queue_free()
    for voice in voices:
        if is_instance_valid(voice) and voice.stream_paused:voice.stream_paused=false
    voices.clear()
    hide()

func _exit_tree():
    close_phase()

func phase_at(u,head):
    if not active() or source_fx==null:return
    lx=u
    target=head
    if u>=-30. and u<23. and body.visible:site=local_of(body)*Vector2.ZERO
    var reveal=1.
    if u< -30.:reveal=1.-smoothstep(-64.,-48.,u)
    elif u<23.:reveal=smoothstep(-30.,-14.,u)*(1.-smoothstep(12.,23.,u))
    else:reveal=smoothstep(38.,52.,u)
    var cut=smoothstep(-63.,-44.,u)*(1.-smoothstep(8.,34.,u))
    var hit=not events.is_empty()
    var ink=1.-smoothstep(1.,8.,u) if hit else 0.
    var flash=1.-smoothstep(0.,2.8,u) if hit else 0.
    if is_instance_valid(shade):shade.color=Color(.012,.002,.048,.53*cut+.4*ink)
    source_fx.set_shader_parameter("shift",reveal)
    source_fx.set_shader_parameter("polarity",1. if u>=-30. and u<12. or u>=23. else -1.)
    source_fx.set_shader_parameter("shadow",ink*.95)
    hero_fx.set_shader_parameter("shock",flash*.82)
    var strength=exp(-maxf(u,0.)*.31) if hit else smoothstep(-8.,0.,u) if u<0. else 0.
    source_fx.set_shader_parameter("hotspot",Vector2(1130.,347.))
    source_fx.set_shader_parameter("power",strength)
    hero_fx.set_shader_parameter("hotspot",local_of(hero).affine_inverse()*target-hero.offset)
    hero_fx.set_shader_parameter("power",exp(-maxf(u,0.)*.235) if hit else 0.)
    queue_redraw()

func warm():
    set_process(false)
    prepare("Breaking",null,null,null,null)
    barrel=Vector2(112,38)
    target=Vector2(26,38)
    hero_rim.texture=SOFT
    hero_rim.material=phase_material()
    hero_rim.show()
    gun_rim.texture=SOFT
    gun_rim.show()
    events.append({"p":barrel,"q":target,"id":1,"when":-6.,"hit":0.,"pierce":false,"m":1.})
    queue_redraw()

func local_of(node):
    return get_global_transform_with_canvas().affine_inverse()*node.get_global_transform_with_canvas()

func active():
    return is_instance_valid(body) and is_instance_valid(hero) and is_instance_valid(bounds) and body.is_inside_tree() and hero.is_inside_tree() and bounds.is_inside_tree()

func aim():
    var m=local_of(bounds)
    target=m*(bounds.size*Vector2(.5,.46))
    floor_y=(m*(bounds.size*Vector2(.5,1.))).y

func muzzle(index):
    var tip=Vector2.ZERO
    match k:
        0:tip=Vector2(176,257)
        1:tip=Vector2(205,259)
        2:tip=Vector2(115,630)
        4:tip=Vector2(432,269)
        5:tip=Vector2(626,207)
        6:tip=Vector2(638,212)
        13:tip=Vector2(1130,347)
        7:tip=Vector2(89,238)
        8,10:tip=body.texture.get_size()*Vector2(.015,.253)
        9,11,12:tip=body.texture.get_size()*(Vector2(.07,.24) if index%2==0 else Vector2(.301,.451))
    return local_of(body)*(body.offset+tip)

func launch(index):
    if not active():return
    if k!=13:aim()
    barrel=muzzle(index)
    var through=k==4 and index==2
    var m=thrust*(1.4 if through else 1.13 if shatter and (index==2 or breacher) else 1.)
    var last=rapid and index==(13 if k==12 else 9)
    if last:last_trigger=clock
    var q=target
    if breacher or rapid or k==13:q.y=barrel.y
    elif k not in [10,7]:q.y+=[0,-17,13,2,-9][index%5]
    var other=local_of(body)*(body.offset+Vector2(780,630)) if k==2 else barrel
    events.append({"p":barrel,"q":q,"p2":other,"id":index,"when":clock,"hit":-1.,"last":last,"pierce":through,"m":m})
    refresh()

func impact():
    if events.is_empty() or not active():return
    events.back().hit=clock
    refresh()

func finish():
    done=true
    if k==13 or mark or events.is_empty() or events.back().hit<0.:queue_free()

func _process(delta):
    if not active():
        queue_free()
        return
    var paused=pause_check.call()
    if k==13:
        for voice in voices:
            if is_instance_valid(voice) and voice.stream_paused!=paused:voice.stream_paused=paused
        return
    if paused:return
    clock+=delta*60.
    if done and clock-events.back().hit>=30.:
        queue_free()
        return
    refresh()

func glow_on(sprite,node,p,light):
    sprite.hide()
    if light<.01 or not node.is_visible_in_tree():return
    if node is AnimatedSprite2D and node.sprite_frames!=null:
        sprite.texture=node.sprite_frames.get_frame_texture(node.animation,node.frame)
    elif node is Sprite2D:sprite.texture=node.texture
    else:return
    sprite.transform=local_of(node)
    sprite.centered=node.centered
    sprite.offset=node.offset
    sprite.flip_h=node.flip_h
    sprite.flip_v=node.flip_v
    var mat=sprite.material
    mat.set_shader_parameter("hotspot",sprite.transform.affine_inverse()*p-sprite.offset+(sprite.texture.get_size()*.5 if sprite.centered else Vector2.ZERO))
    mat.set_shader_parameter("power",light)
    mat.set_shader_parameter("fill",.18)
    mat.set_shader_parameter("lit",Vector3(primary.r,primary.g,primary.b))
    sprite.show()

func refresh():
    if k==13:
        phase_at(lx,target)
        return
    aim()
    gunlight=0.
    damage=0.
    var windup=26. if rapid else 10. if breacher else 21. if k==4 else 7.
    lx=minf(-.01,clock-windup) if events.is_empty() else clock-events.front().when
    if rapid:
        var chest=Vector2(476,474) if lx< -13 else Vector2(576,400) if lx<0 else Vector2(800,301)
        core=local_of(body)*(body.offset+chest)
    if events.is_empty():
        if k==4:barrel=local_of(body)*(body.offset+Vector2(338,277))
        elif k==10 and not mark:barrel=muzzle(0)
        elif breacher:barrel=local_of(body)*(body.offset+Vector2(35,283))
    elif (k==7 or breacher) and not done:
        barrel=muzzle(0)
        events.back().p=barrel
        events.back().q=Vector2(target.x,barrel.y) if breacher else target
    if not mark:
        for shot in events:
            var age=clock-shot.when
            if age<8:gunlight=maxf(gunlight,shot.m*exp(-age*.31))
            if shot.hit>=0.:damage=maxf(damage,shot.m*exp(-(clock-shot.hit)*.235))
        if lx<0. and (rapid or k in [4,6,10]):gunlight=.78*pow(clampf(1.+lx/(25. if rapid or k==4 else 8.),0.,1.),2.)
        glow_on(gun_rim,body,core if rapid and lx<0. else barrel,gunlight)
        glow_on(hero_rim,hero,events.back().q if (rapid or breacher) and not events.is_empty() else target,damage*.78)
    queue_redraw()

func h(seed):return fposmod(sin(seed*127.1+31.7)*43758.545,1.)
func tint(col,a):return Color(col,clampf(a,0.,1.))
func bloom(p,w,ht,col,energy):
    if energy<=.005 or w<1. or ht<1.:return
    draw_texture_rect(SOFT,Rect2(p-Vector2(w,ht)*.5,Vector2(w,ht)),false,tint(col,energy))
func shard(a,b,width,col,bias=.32):
    if width<.27 or col.a<.004 or a.distance_squared_to(b)<1.:return
    var n=(b-a).normalized().orthogonal()*width
    var c=a.lerp(b,bias)
    draw_colored_polygon(PackedVector2Array([a,c+n,b,c-n]),col)
func raze(p,d,size,w,f,accent):
    var tip=p+d*size
    shard(p-d*size*.14,tip,w*2.7,tint(DARK,f*.58))
    shard(p-d*size*.18,tip,w*2.0,tint(primary,f))
    shard(p-d*size*.07,p+d*size*.87,w,tint(accent,f))
    shard(p,p+d*size*.65,w*.43,tint(WHITE,f))
func hoop(p,r,xs,angle,width,col,open=0.):
    if r<=2 or col.a<.01:return
    var line=PackedVector2Array()
    for j in 35:
        var a=lerpf(open,TAU-open,j/34.)
        line.append(p+Vector2(cos(a)*xs,sin(a)).rotated(angle)*r)
    draw_polyline(line,col,maxf(.7,width),true)
func lock(p,r,turn,ticks,amt):
    if amt<=.015:return
    for j in ticks:
        var axis=TAU*j/ticks+turn
        var normal=Vector2.from_angle(axis)
        draw_arc(p,r,axis-.32,axis+.32,10,tint(DARK,amt),6.,true)
        draw_arc(p,r,axis-.32,axis+.32,10,tint(primary,amt),3.7,true)
        draw_arc(p,r-4,axis-.12,axis+.12,5,tint(HOT,.89*amt),1.3,true)
        shard(p+normal*(r-12.),p+normal*(r+15.),3.,tint(primary,amt))
        shard(p+normal*(r-8.),p+normal*(r+11.),1.2,tint(IVORY,amt))
func prep():
    if rapid and lx>=-26 and (last_trigger<0. or clock<last_trigger+6.):
        var power=smoothstep(-26.,-3.,float(lx))*(1.-smoothstep(last_trigger,last_trigger+6.,clock) if last_trigger>=0. else 1.)
        var amount=.5+power*.4+gunlight*.55
        bloom(core,116,96,primary,amount*.61)
        bloom(core,39,39,edge,amount*.78)
        shard(core-Vector2(57,0)*amount,core+Vector2(57,0)*amount,2.1,tint(WHITE,power),.5)
        if lx<0:lock(core,65.-36.*power,-power*1.08,3,sin(PI*(lx+26.)/26.))
        if k==12 and lx>=0:
            hoop(core,15.+15.*gunlight,1.,0.,1.8,tint(primary,.8*power))
    if k==4 and lx>=-21 and lx<0 or k==6 and lx>=-10 and lx<0:
        var alpha=smoothstep(-21. if k==4 else -10.,0.,float(lx))
        lock(barrel,69.-48.*alpha,alpha*1.8,3,alpha)
        bloom(barrel,135,90,primary,.95*alpha)
        bloom(barrel,45,38,HOT,alpha)
        for i in 12:
            var x=fposmod(alpha*1.45+h(i),1.)
            var v=Vector2.from_angle(i*6.28/12.+alpha)
            shard(barrel+v*(104.-76.*x),barrel+v*(78.-70.*x),2.*sin(PI*x),tint(ROSE,alpha))

func discharge(p,d,a,s,id):
    if a<0 or a>13:return
    var e=exp(-a*.226)
    var width=14.*s*(1.+.44*e)
    var len=(71.+(51. if breacher else 25. if boss else 0.))*s
    var center=p+d*3.
    bloom(center,236*s,178*s,primary,e*.78)
    bloom(center,312*s,18*s,edge,e*.8)
    if a<7.:
        var peak=1.-a/7.
        var chunk=.89+.52*sin(PI*(a+.9)/7.)
        var r=peak*len*chunk
        var n=d.orthogonal()
        var z=1. if id%2==0 else -1.
        # Irregular side vents and a pencil of white light. Keep dark ink out
        # of the central flash so it has no triangular, outlined silhouette.
        var mass=width*peak
        for sign_ in [-1.,1.]:
            var jet=d.rotated(sign_*(.87+.28*h(id+sign_*3.+k))+.11*z)
            var back=d.rotated(sign_*1.88)
            var reach=(.46+.33*h(id+sign_*9.+k))*r
            var start=p+d*6.
            shard(p-d*10.,start+jet*reach,mass*.61,tint(primary,peak*.91),.22)
            shard(p,start+jet*reach*.77,mass*.30,tint(edge,peak*1.35),.27)
            shard(p,start+jet*reach*.65,mass*.12,tint(WHITE,peak*1.7),.26)
            shard(start,start+back*reach*.55,mass*.18,tint(edge,peak*1.4))
            var flame=n*sign_*(.72+.1*sign_*z)*mass
            var tip=center+d*r*(.39+.26*h(sign_*83.+id+k))+flame*1.1
            shard(p,tip,mass*.38,tint(primary,peak*.97),.33)
            shard(p+flame*.21,tip,mass*.14,tint(IVORY,peak*1.3),.25)
            for i in 4:
                var axis=d.rotated(sign_*(.16+.42*h(i+35.*sign_+id)))
                var c=p+axis*r*(.51+.85*h(i+id+sign_*3.))
                shard(c-axis*56.*peak,c,mass*.092,tint(HOT if i%2 else edge,peak))
        var tip=p+d*r*1.28
        shard(p-d*14.,tip,mass*.84,tint(primary,peak*.96),.19)
        shard(p-d*8.,tip,mass*.55,tint(edge,peak*1.6),.21)
        shard(p-d*7.,tip-d*r*.14,mass*.32,tint(WHITE,peak*1.82),.12)
        shard(center-n*62*s*peak,center+n*62*s*peak,2.4*s,tint(edge,e*1.6),.5)
        shard(center-n*43*s*peak,center+n*43*s*peak,1.3*s,tint(WHITE,e*1.65),.5)
        if k in [1,4,5,6,12]:
            var g=8.+a*6.
            hoop(p+d*g,g*1.22*s,.27,d.angle(),2.5*peak,tint(primary,peak))
            hoop(p+d*g,(g*1.22-4.)*s,.27,d.angle(),1.6*peak,tint(IVORY,peak))
    bloom(center,80*s,64*s,edge,e*.87)
    bloom(center,47*s,44*s,WHITE,e*1.69)
    for i in 6:
        var r=h(id*61+i*8)
        var v=d.rotated((r-.5)*3.95)
        var f=a/13.
        var hpos=center+v*sqrt(f)*(49.+h(i*137)*70.)*s
        shard(hpos-v*17.*(1.-f),hpos,2.1*s*(1.-f),tint(edge if i%2 else IVORY,(1.-f)*.92))

func streak(begin,finish,a,delay,s,instant):
    var line=finish-begin
    var length=line.length()
    if length<2.:return
    var d=line/length
    var n=d.orthogonal()
    var u=clampf((a+1.)/(delay+1.),0.,1.)
    var end=begin.lerp(finish,u)
    var linger=a-delay
    var fade=1.-smoothstep(0.,4.7 if instant else 4.,linger)
    if fade<.001:return
    var head=begin.lerp(finish,clampf((a+1.)/(delay+1.)+.017,0.,1.))
    var tail=begin.lerp(finish,clampf((a-delay)/5.,0.,1.))
    var size=s*(.88 if rapid else 1.)
    # Spectre is hitscan. Her traces exist at both endpoints on the damage frame.
    var a1=1. if instant else .63
    var trail=end-tail
    if trail.length()>2.:
        shard(tail,end,14.*size,tint(primary,fade*.16*a1),.61)
        shard(tail,end,5.4*size,tint(DARK,fade*.64*a1),.64)
        shard(tail,end,4.*size,tint(primary,fade*a1),.69)
        shard(tail,end,1.68*size,tint(edge,fade*a1),.58)
        if instant:
            draw_line(tail,head,tint(ROSE,.72*fade),2.7*size,true)
            draw_line(tail,head,tint(HOT,.93*fade),1.2*size,true)
            var w=n*(4.+4.*linger)*size
            draw_line(tail+trail*.20+w,head+w,tint(primary,fade*.78),1.3*size,true)
            draw_line(tail-w,head-w-trail*.19,tint(edge,.72*fade),1.1*size,true)
    if instant or a>delay:return
    var width=(8.25 if breacher else 6.2)*s
    var gap=minf(length*u,(108. if breacher else 250.)*size)
    var back=end-d*gap
    bloom(end,91*s,82*s,primary,.95)
    shard(back,end+d*5.,width*1.9,tint(primary,.8),.9)
    shard(back,end+d*4.,width,tint(edge,1.),.86)
    shard(back.lerp(end,.13),end,width*.52,WHITE,.91)
    if k==1 or k==4:
        for i in [-1,1]:
            var v=n*i*8.*size
            shard(back+v*1.6,end+v*.45,2.*size,tint(primary,.93),.85)
            shard(back.lerp(end,.43)+v,end+v*.3,.94*size,tint(HOT,.9),.77)
    bloom(end,36*s,36*s,IVORY,1.)

func strike(shot,p,d,a,s):
    if a<0 or a>=29:return
    var intense=shot.pierce or breacher or k in [10,13] or (k==12 and shot.last)
    var fac=.87 if k==13 else 1.06 if intense else .91 if rapid else 1.08
    s*=fac
    var peak=exp(-.25*a)
    var n=d.orthogonal()
    var z=1. if int(shot.id)%2 else -1.
    var seed=shot.id*37.+k*29.
    var burst=1.-smoothstep(0.,11.,float(a))
    var stroke=d.rotated(.95*z)
    var pos=p+d*(5.-4.*peak)
    bloom(p,241*s,163*s,primary,.85*peak)
    bloom(p,376*s,25*s,edge,.76*peak)
    if burst>.01:
        var wing=32.*s*(.95+.56*sin(PI*a/11.))
        for i in (11 if intense else 7):
            var v=Vector2.from_angle(i*2.4+seed)
            var point=p+v*wing*(.7+1.6*h(seed+i))
            shard(p-v*9.,point,6.2*s*burst,tint(DARK,.47*burst))
            shard(p,point,5.*s*burst,tint(primary,.99*burst))
            shard(p,p.lerp(point,.73),3.*s*burst,tint(edge,burst))
        for i in [-1.,1.]:
            raze(pos,stroke*i,wing*1.82,4.6*s*burst,burst,HOT)
            raze(pos,stroke.orthogonal()*i,wing*1.36,3.85*s*burst,burst,HOT)
        if k==13 or shot.pierce or breacher:
            var size=(193. if shot.pierce else 275. if k==13 else 130.)*s
            raze(p,d,size*burst,3.*s*burst,burst,IVORY)
            for i in [-1.,1.]:
                shard(p+n*i*11.,p+n*i*18.+d*size*burst*.81,1.82*s,tint(primary,burst))
    if (intense or k==1 or k in [7,8,9]) and a<14:
        var x=a/14.
        var r=(14.+(1.-(1.-x)*(1.-x))*56.)*s
        var angle=d.angle() if not boss or k==13 else -.6*z
        var xs=.5 if not boss or k==13 else .86
        var loc=p+d*16.*x
        hoop(loc,r,xs,angle,4.*(1.-x),tint(primary,(1.-x)*.93),.37)
        hoop(loc,r-3.,xs,angle,2.*(1.-x),tint(IVORY,1.-x),.46)
        if k in [6,10,13] or shot.pierce:
            hoop(loc+d*26.*x,r*1.34,xs,angle,2.22*(1.-x),tint(edge,(1.-x)*.89),.78)
    bloom(pos,96*s,75*s,edge,peak*.97)
    bloom(pos,56*s,52*s,WHITE,peak*1.2)
    if a<6:draw_circle(pos,10.5*s*peak,IVORY,true,-1,true)
    # Spinning flecks and short jets in the opposite direction make contact
    # read even on the first frame of the short pistol and rifle flashes.
    if a<11:
        var fall=1.-a/11.
        for j in 9:
            var u=h(seed+j*23.)
            var v=d.rotated(lerpf(-2.87,2.87,u))
            var start=p+v*(6.+a*2.)*s
            var end=p+v*(27.+35.*h(seed+22*j)+a*4.)*s
            shard(start,end,2.35*s*fall,tint(edge,fall))
            shard(start,start.lerp(end,.72),1.37*s*fall,tint(HOT,fall*1.5))
    if k==6 or k==1:
        for i in 10:
            var f=a/(13.+h(seed+i)*15.)
            if f>=.86:continue
            var v=Vector2.from_angle(2.4*i+seed)
            var a1=pos+v*(27.+(1.-(1.-f)*(1.-f))*113.)*s+Vector2.DOWN*55.*f*f
            var b=Vector2.from_angle(seed+i+f*7.)*(1.-f)*s*8.
            var c=b.orthogonal()*.47
            draw_colored_polygon(PackedVector2Array([a1-b,a1+c,a1+b,a1-c]),tint(AMBER,1.-f))
            draw_colored_polygon(PackedVector2Array([a1-b,a1+c,a1+b*.3]),tint(HOT,1.-f))
    # Fast shards inherit the travel direction. A few chips ricochet back.
    for i in (25 if intense else 10 if rapid else 15):
        var r=h(seed+89.*i)
        var u=h(62.+i*9.+seed)
        var length=10.+18.*h(i*13+seed+75.)
        var t=a/length
        if t>=1.:continue
        var v=d.rotated(lerpf(-1.78,1.78,r)+(PI if i%5==1 else 0.))
        var speed=(90.+u*147.)*s
        var drag=1.-(1.-t)*(1.-t)
        var dp=v*speed*drag+Vector2(0,51.*t*t)
        var step=(v*speed*2.*(1.-t)+Vector2(0,102*t))/length
        var loc=pos+dp
        var fade=(1.-t)*(1.-t)
        var w=(2.2+2.7*u)*s*(1.-t)
        var tip=loc+step*.67
        shard(loc-step*1.38,tip,w*1.36,tint(primary,fade*1.43))
        shard(loc-step*.76,tip,w*.63,tint(HOT if i%3 else AMBER,fade*2.35))
        if shatter and i%3==0:
            var b=Vector2.from_angle(32.*r+a*.15)*s
            shard(loc-b*13.,loc+b*13.,4.3*s,tint(primary,fade))
        if i%4==0:bloom(loc,33*s,33*s,edge,.69*fade)
func casing(p,a):
    # The Enforcer's slide ejects one casing as the view closes in.
    if a<1. or a>=22.:return
    var u=a/22.
    var x=p+Vector2(45.+164.*u,-4.-244.*u+359.*u*u)
    var axis=Vector2.from_angle(13.*u)
    var n=axis.orthogonal()
    var f=1.-smoothstep(.59,1.,u)
    var shape=PackedVector2Array([x-axis*6.-n*3.,x+axis*6.-n*3.,x+axis*6.+n*3.,x-axis*6.+n*3.])
    draw_colored_polygon(shape,tint(Color("e18236"),f))
    draw_line(x-axis*6.+n*1.4,x+axis*6.+n*1.4,tint(IVORY,f),1.85,true)
    draw_line(x-axis*4.-n*3.,x-axis*4.+n*3.,tint(DARK,f),1.55,true)
    if a<10:
        var r=1.-a/10.
        shard(x-Vector2(0,20)*r,x+Vector2(0,20)*r,1.3,tint(IVORY,r),.5)
# All pellets are fixed rays in muzzle space. The close-up is free to move
# without dragging a pellet toward the defender's changing center.
func scatter(age,shot):
    var wide=k==6
    var m=1.2 if wide else .97
    var p=barrel
    var d=Vector2.LEFT
    var hit=age-11.
    var distance=maxf(114.,p.x-target.x)
    var center=Vector2(target.x,p.y)
    var release=age-4.
    var rise=smoothstep(-1.,5.,age)
    var fade=1.-smoothstep(8.,17.,age)
    var power=rise*fade
    var reach=minf(distance,45.+rise*(68. if wide else 44.))
    var fan=.48 if wide else .32
    var half=5 if wide else 3
    var speed=clampf((release+.4)/7.4,0.,1.)
    var front=p+d*speed*distance
    var w=fade*(.59+.42*rise)*m
    bloom(p+d*58.,260.*m,153.*m,primary,w*.81)
    if fade>.001:
        for i in range(-half,half+1):
            var r=h(1.+i*17.)
            var f=float(i)/half
            var ray=Vector2(-1.,fan*f)
            var len=reach*(1.-absf(f)*.38)*(.81+.44*r)
            var tip=p+ray*len
            var v=(8.+r*5.)*w
            shard(p-d*9.,tip,v*1.41,tint(primary,w*.89),.28)
            shard(p,tip,v*.76,tint(AMBER,w*1.21),.34)
            shard(p,p.lerp(tip,.85),v*.44,tint(HOT,w*1.49),.34)
            if release<0.:continue
            var travel=distance*speed*(.94+.08*r)
            var pellet=p+ray*travel
            var tail=p+ray*maxf(0.,travel-55.-r*67.)
            var fall=1.-smoothstep(10.,14.+r*2.,age)
            var a=(.92+.19*r)*fall
            shard(p, pellet, 3.35*m,tint(primary,.81*a),.63)
            shard(tail,pellet,5.1*m,tint(primary,a),.68)
            shard(tail,pellet,2.77*m,tint(AMBER,a),.71)
            shard(tail.lerp(pellet,.18),pellet,1.49*m,tint(IVORY,a),.81)
            bloom(pellet,23,17,AMBER,.72*a)
        if release>=0.:
            var r=(10.+fan*distance*speed)*.92
            var energy=power*(1.-smoothstep(9.,13.,age))
            hoop(front,r,.31,0.,3.6*m,tint(primary,.89*energy),.87)
            hoop(front,r-3.,.31,0.,2.2*m,tint(IVORY,energy),.93)
            if wide:hoop(front+Vector2(23.,0),r*.84,.31,0.,2.,tint(AMBER,energy),.96)
        bloom(p+d*32.,152.,65.,AMBER,w)
        bloom(p+d*15.,124.,45.,HOT,w)
    discharge(p,d,age,m,3)
    if hit<0.:return
    strike(shot,center,d,hit,.82*m)
    for i in [-2,-1,1,2]:
        if not wide and abs(i)==2:continue
        var start=center+Vector2(8.,i*distance*fan*.41)
        var a=hit-absf(i)*.56
        if a<0. or a>16.:continue
        var opacity=exp(-a*.22)
        bloom(start,88,79,AMBER,opacity*.88)
        for j in 6:
            var v=Vector2(-1.,.51*i).normalized().rotated((h(i+j*6.4)-.5)*2.)
            var pos=start+v*(1.-exp(-a*.15))*(60.+h(i*5.+j)*134.)
            shard(pos-v*37.*opacity,pos,3.8*m*opacity,tint(AMBER,opacity*1.58))
            shard(pos-v*24.*opacity,pos,1.6*m*opacity,tint(HOT,opacity*1.93))

func teleport(foot,t,arrive,sign_):
    if t<0. or t>1.:return
    var u=t if arrive else 1.-t
    var amt=sin(PI*t)
    var pos=foot+Vector2(12.,-157.)
    var seam=pos+Vector2(0.,148.-296.*u)
    var tilt=Vector2(.23,-1.).normalized()
    var v=Vector2(sign_,0.)
    bloom(pos,246.*amt,518.,primary,amt*.61)
    bloom(seam,385.*amt,106.,primary,amt*.95)
    bloom(seam,124.,62.,IVORY,amt*.86)
    var len=167.*pow(amt,.61)
    var half=7.*amt
    for side in [-1,1]:
        var l=pos+v*side*half+tilt*len
        var r=pos+v*side*half-tilt*len
        shard(l,r,5.*amt,tint(RED,amt*.83),.54)
        shard(l,r,1.52*amt,tint(HOT,amt*.73),.54)
    shard(seam-v*153.*amt,seam+v*172.*amt,3.,tint(primary,amt),.51)
    shard(seam-v*124.*amt,seam+v*112.*amt,1.31,tint(IVORY,amt),.51)
    hoop(foot,23.+99.*t,.15,PI*.5,4.*amt,tint(RED,amt))
    hoop(foot,19.+99.*t,.15,PI*.5,1.7*amt,tint(HOT,amt))
    bloom(foot,322.,41.,primary,amt*.93)
    for i in 45:
        var seed=h(i*17.+3.)
        var p=h(i*13.9+6.)
        var z=absf(p-u)
        if z>.36:continue
        var f=1.-z/.36
        var x=17.+91.*seed
        var y=304.*p
        var center=foot+Vector2((h(i*8.)-.5)*147.,-y)
        var a=amt*f
        var moving=center+v*pow(1.-u,2.)*(70.+111.*seed)
        var end=moving+v*x*f
        var w=(1.15+seed*3.4)*amt
        draw_line(moving,end,tint(primary,a),w*2.7,true)
        draw_line(moving,end,tint(ROSE,a*1.36),w*1.44,true)
        draw_line(moving.lerp(end,.23),end,tint(IVORY,a*1.35),w*.56,true)
        draw_rect(Rect2(end+v*7.,Vector2(6.,4.)*amt),tint(AMBER,a))
    for j in 17:
        var v1=Vector2(h(j+17.)-.45,-1.)
        var pt=foot+Vector2(h(j*23.)*152.-76.,0.)+v1*(34.+310.*h(j*41.))*t
        shard(pt,pt+v1*33.*amt,1.64*amt,tint(HOT if j%3 else primary,amt))

func execution():
    var u=lx
    if u>=-64. and u< -48.:teleport(home,(u+64.)/16.,false,-1.)
    if u>=-30. and u< -14.:teleport(site,(u+30.)/16.,true,1.)
    if u>=12. and u<23.:teleport(site,(u-12.)/11.,false,-1.)
    if u>=38. and u<52.:teleport(home,(u-38.)/14.,true,1.)
    if u>=-17 and u<0:
        var a=smoothstep(-17.,-3.,float(u))
        var tip=target-Vector2(64.*(1.-a)+6.,0.)
        var s=sin(PI*(u+17.)/17.)
        bloom(tip,128.,62.,RED,.53*a)
        shard(tip-Vector2(109.,0.)*a,tip+Vector2(96.,0.)*a,1.33,tint(RED,a),.5)
        lock(target,74.-51.*a,a*1.22,4,s*.93)
        bloom(tip,45.*a,35.*a,IVORY,a)
    if events.is_empty():return
    var shot=events[0]
    var p=shot.p
    var dir=Vector2.RIGHT
    var a=float(u)
    # A two-frame hit stop followed by a horizontal, tapering exit plume.
    a=maxf(0.,a-2.)
    var fall=exp(-a*.22)
    var len=430.+160.*(1.-fall)
    if a<14:
        var stretch=1.-smoothstep(3.,14.,a)
        var end=p+dir*len
        bloom(p+dir*133,802.,89.,primary,fall*.99)
        bloom(p+dir*103,448.,29.,IVORY,fall)
        shard(p-dir*135.,end,17.*fall,tint(RED,stretch),.32)
        shard(p-dir*109.,end,6.1*fall,tint(AMBER,stretch),.32)
        shard(p-dir*83.,end,3.55*fall,tint(WHITE,stretch),.35)
        for i in [-1.,1.]:
            var n=Vector2(0.,i)
            shard(p+n*10.,end+n*16.,1.92*stretch,tint(RED,stretch),.45)
            for j in 6:
                var pos=p+dir*(57.+h(j*3.+i)*143.+a*21.)+n*(12.+h(i+j*17.)*46.)
                shard(pos,pos+dir*(62.+104.*h(j*29.+i)),1.54*stretch,tint(ROSE if j%2 else IVORY,stretch))
        for j in 3:
            var x=(a+1.)/14.
            var center=p+dir*(32.+57.*j+55.*x)
            var r=(47.+67.*sqrt(x))*(1.-.24*j)
            hoop(center,r,.35,0.,4.*stretch,tint(RED,stretch))
            hoop(center,r-3.,.35,0.,1.75*stretch,tint(HOT,stretch),.31)
    discharge(p,dir,a,.87,1)
    strike(shot,p+dir*21.,dir,a,.94)

func _draw():
    if k==13:
        execution()
        return
    if breacher:
        prep()
        if events.is_empty():return
        var blast=events.front()
        # The close-up moves the actors, never the angle of the fan.
        if done:
            barrel=blast.p
            target=blast.q
        var age=11.+clock-blast.hit if blast.hit>=0. else minf(10.85,clock-blast.when)
        scatter(age,blast)
        return
    if k==10:
        if mark and not events.is_empty() or not mark and events.is_empty():
            var t=smoothstep(0.,15.,lx) if mark else 1.
            var c=0. if mark else smoothstep(-7.,0.,lx)
            var r=120.-51.*t-48.*c
            bloom(target,r*3.1,r*3.1,primary,.24)
            lock(target,r,t*.88+c*1.48,4,t)
            lock(target,r*.77,-1.2*t,3,t*.62)
        if mark:return
    prep()
    bloom(Vector2(target.x,floor_y),335,26,primary,damage*.58)
    bloom(Vector2(barrel.x,floor_y),261,14,primary,gunlight*.47)
    for shot in events:
        var age=clock-shot.when
        var hit_age=clock-shot.hit if shot.hit>=0. else -1.
        if hit_age>=30.:continue
        # The command's damage callback owns contact, including at fast play speed.
        var a=delay+hit_age if hit_age>=0. else minf(age,delay-.35)
        var p=shot.p
        var q=shot.q
        var dir=p.direction_to(q)
        var m=shot.m
        if k==2:
            var p2=shot.p2
            var q2=q+Vector2(6,-8)
            streak(p2,q2,a,delay,m*.82,false)
            discharge(p2,p2.direction_to(q2),age,m*.9,shot.id+3)
            q+=Vector2(0,7)
        if k==7:casing(p,age)
        streak(p,q,a,delay,m,boss)
        discharge(p,dir,age,m,shot.id)
        strike(shot,shot.q if k==2 else q,dir,hit_age,m)
