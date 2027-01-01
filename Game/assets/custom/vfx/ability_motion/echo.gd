extends Node2D
# All resources are resolved in the combat asset plan. Drawing never reads files.
const ART="res://assets/custom/"
const V=ART+"vfx/"
const AUDIO=ART+"audio/combat/"
const GLOW=V+"first_seraph/effekseer/textures/soft_light.png"
const RUNE=V+"the_unwritten/effekseer/textures/rune_circle.png"
const ARC=V+"first_seraph/effekseer/textures/sunflare_arc.png"
const GOLD=Color("ffb735")
const ICE=Color("53ebff")
const PINK=Color("ff64b9")
const BONE=Color("fff0ce")
const FLOW=preload("echo_flow.gdshader")
const SKIN=preload("echo_skin.gdshader")
const POWER=ART+"ui/powers/"
const AB=preload("echo_veil.gdshader")
const BURST=V+"first_seraph/effekseer/textures/solar_ground_burst.png"
const TOME=V+"the_unwritten/book/book_"
const WARD=V+"the_unwritten/effekseer/textures/ward_shield.png"
const IRON=ART+"enemies/branding_bailiff/branding_bailiff_special_2.png"
const MAUVE=Color("f79afa")
const ORCHID=Color("c945ff")
const MAW=POWER+"open_maw.png"
const BLADE=preload("sunsteel.gdshader")
const BOUNDS={
    "bookward_sentinel_ability_1":[129, 12, 1321, 998],
    "bookward_sentinel_ability_2":[148, 9, 1226, 1005],
    "bookward_sentinel_attack_1":[151, 10, 1272, 989],
    "bookward_sentinel_attack_2":[26, 11, 1499, 988],
    "bookward_sentinel_hurt":[302, 8, 1223, 1007],
    "bookward_sentinel_idle":[55, 2, 1167, 1246],
    "bookward_sentinel_special_1":[240, 8, 1159, 1009],
    "bookward_sentinel_special_2":[78, 16, 1302, 993],
    "branding_bailiff_ability_1":[134, 11, 1090, 1179],
    "branding_bailiff_ability_2":[55, 6, 1252, 1179],
    "branding_bailiff_attack_1":[125, 5, 1184, 1185],
    "branding_bailiff_attack_2":[15, 16, 1507, 987],
    "branding_bailiff_hurt":[181, 1, 1180, 990],
    "branding_bailiff_idle":[17, 11, 1007, 1512],
    "branding_bailiff_special_1":[244, 12, 1204, 998],
    "branding_bailiff_special_2":[19, 8, 1512, 995],
    "briarjaw_ability_1":[79, 16, 1173, 1229],
    "briarjaw_ability_2":[177, 180, 967, 949],
    "briarjaw_attack_1":[62, 83, 1190, 1142],
    "briarjaw_attack_2":[12, 56, 1241, 1170],
    "briarjaw_hurt":[130, 62, 1099, 1163],
    "briarjaw_idle":[72, 31, 1167, 1199],
    "briarjaw_special_1":[100, 8, 1144, 1241],
    "briarjaw_special_2":[36, 45, 1217, 1188],
    "duchess_of_doors_ability_1":[10, 6, 1162, 1321],
    "duchess_of_doors_ability_2":[4, 4, 1176, 1322],
    "duchess_of_doors_attack_1":[7, 5, 1169, 1322],
    "duchess_of_doors_attack_2":[22, 4, 1154, 1324],
    "duchess_of_doors_hurt":[9, 22, 1164, 1302],
    "duchess_of_doors_idle":[6, 5, 1169, 1322],
    "duchess_of_doors_special_1":[11, 166, 1007, 1343],
    "duchess_of_doors_special_2":[5, 6, 1174, 1317],
    "runehollow_ability_1":[9, 14, 1317, 1142],
    "runehollow_ability_2":[18, 9, 1290, 1150],
    "runehollow_attack_1":[12, 15, 1305, 1151],
    "runehollow_attack_2":[12, 12, 1311, 1133],
    "runehollow_hurt":[24, 19, 1301, 1130],
    "runehollow_idle":[21, 9, 1301, 1151],
    "runehollow_special_1":[11, 2, 1305, 1162],
    "runehollow_special_2":[23, 16, 1498, 991],
    "scrollbound_scribe_ability_1":[154, 18, 1344, 983],
    "scrollbound_scribe_ability_2":[84, 12, 1386, 998],
    "scrollbound_scribe_attack_1":[78, 26, 1413, 974],
    "scrollbound_scribe_attack_2":[22, 22, 1493, 962],
    "scrollbound_scribe_hurt":[229, 28, 1126, 982],
    "scrollbound_scribe_idle":[102, 31, 1043, 1191],
    "scrollbound_scribe_special_1":[309, 3, 1014, 1018],
    "scrollbound_scribe_special_2":[53, 10, 1454, 999],
    "sun_sworn_champion_ability_1":[15, 41, 1009, 1398],
    "sun_sworn_champion_ability_2":[15, 6, 1507, 984],
    "sun_sworn_champion_attack_1":[35, 8, 1490, 992],
    "sun_sworn_champion_attack_2":[29, 6, 1503, 963],
    "sun_sworn_champion_hurt":[10, 11, 1515, 962],
    "sun_sworn_champion_idle":[8, 5, 1524, 973],
    "sun_sworn_champion_special_1":[234, 12, 1290, 986],
    "sun_sworn_champion_special_2":[13, 11, 1519, 999],
}

var mob
var hero
var ally
var kind=""
var principal=true
var t=0.
var age={}
var count={}
var values={}
var fixed={}
var triggered={}
var pool={}
var wave=[]
var skin=[]
var slot=0
var coating=0
var pose=""
var images
var emitter_count=0
var portal: Sprite2D
var followers=[]
var state=0
var peak=0
var blocked=false
var gate=Vector2.ZERO
var card_origin=Vector2.ZERO
var palm=Vector2.ZERO
var charged=0.
var brand_heat=0.
var last_charge=0
var paused=false
var front=-1.

func arm(name_,body,player,support,assets,primary):
    z_index=2
    kind=name_
    mob=body
    hero=player
    ally=support
    principal=primary
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    images=assets
    if kind=="duchess":
        portal=Sprite2D.new()
        portal.name="WonderlandPassage"
        portal.texture=images["door"]
        portal.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        # The panel seam and the end of the card tween share the same pivot.
        portal.offset=Vector2(1,-175)
        portal.scale=Vector2.ONE*.238
        portal.material=ShaderMaterial.new()
        portal.material.shader=images["door_shader"]
        portal.visible=false
        add_child(portal)
    if kind=="cells":note("Corruption")
    else:set_process(false)

func freeze(value):
    paused=value
    for ch in get_children():
        if ch is AudioStreamPlayer:ch.stream_paused=value
        elif ch.is_class("EffekseerEmitter2D") and ch.has_method("set_paused"):ch.call("set_paused",value)
        elif ch is Node2D:
            for timer in ch.get_children():
                if timer is Timer:timer.paused=value

func point(global):
    palm=to_local(global)
    fixed["finger"]=palm
    note("point")

func image_(path):
    return images[path]

func read_state(next):
    var old=state
    state=next
    match kind:
        "maw":
            if state>0 and old<=0:
                peak=state
                note("regrow")
                age.erase("wilt")
                age.erase("DEVOURING_BLOOM")
                age.erase("closed")
                age.erase("tendon")
            elif old>0 and state<old and state!=0:
                note("tendon")
                if state==-2:note("wilt")
            elif state==-2 and old==0 and age.has("regrow"):note("wilt")
            if state==0:age.erase("regrow")
        "duchess":
            if state>0:
                if not age.has("WHICH_WAY"):
                    age["WHICH_WAY"]=t-2.
                age.erase("expire")
            elif old>0:note("expire")
        "rune","brand":
            if state>0:
                note("ready")
                if kind=="rune":age.erase("RUNE_BEAM")
                else:age.erase("CROWN_BRAND")
        "champion":
            if state>0 and old==0:note("charged")
    if state>0 or old>0 or state==-2:
        set_process(true)

func cue_event(id):
    if id=="WHICH_WAY":
        age.erase("expire")
        age.erase("theft")
        count["theft"]=0
    if id=="DEVOURING_BLOOM":age.erase("closed")
    if id=="RUNE_BEAM":
        age.erase("fire")
        if not age.has("ready"):note("ready")
    if id=="CROWN_BRAND":
        age.erase("sear")
        if not age.has("ready"):note("ready")
    if id=="slash":
        age.erase("raise")
        age.erase("hit_sun")
        last_charge=state
    if id in ["sacrifice","renew"]:
        age.erase("slash")
        age.erase("hit_sun")
        age.erase("renew")
        age.erase("sacrifice")
    if id in ["CROWN_BRAND","RUNE_BEAM"]:blocked=false
    note(id)
    set_process(true)

func note(id):
    age[id]=t
    count[id]=hits(id)+1

func _process(delta):
    if paused:return
    if not is_instance_valid(hero) or (kind!="cells" and not is_instance_valid(mob)) or (kind=="bookward" and not is_instance_valid(ally)):
        queue_free()
        return
    if not visible:return
    t+=delta
    for i in range(followers.size()-1,-1,-1):
        var link=followers[i]
        if not is_instance_valid(link[0]):followers.remove_at(i)
        else:link[0].position=(tohero() if link[1] else bodypt())+link[2]
    if kind=="champion":
        var target=1. if state>0 else 0.
        if since("slash")>=0 and since("slash")<.45 and last_charge>0:target=1.
        charged=move_toward(charged,target,delta*3.1)
    if kind=="brand":
        brand_heat=move_toward(brand_heat,1. if state>0 or live(since("CROWN_BRAND"),-.1,.55)>0 else 0.,delta*3.5)
    queue_redraw()
    if state<=0 and kind not in ["bookward","cells"] and followers.is_empty():
        var recent=false
        for stamp_ in age.values():
            if t-stamp_<2.45:
                recent=true
                break
        if not recent:set_process(false)

func _draw():
    if paused or not is_instance_valid(hero):return
    if kind!="cells" and (not is_instance_valid(mob) or not mob.texture):return
    slot=0
    coating=0
    for obj in pool.values():obj.hide()
    var p=tohero()
    if kind=="cells":cells(p)
    else:
        pose=mob.texture.resource_path.get_file().get_basename()
        var q=bodypt()
        match kind:
            "champion":champion(q,p)
            "duchess":duchess(q,p)
            "rune":rune(q,p)
            "maw":
                maw(q,p)
                bloom(q,p)
            "bookward":
                if is_instance_valid(ally) and ally.texture:bookward(q,p)
            "brand":brand(q,p)
    for i in range(slot,wave.size()):wave[i].hide()
    for i in range(coating,skin.size()):skin[i].hide()

func since(id):
    return t-age[id] if age.has(id) else -999.
func hits(id):return count.get(id,0)
func once(id,threshold=0.,key=""):
    if since(id)<threshold:return false
    var token=str(id,"/",hits(id),"/",threshold,key)
    if triggered.has(token):return false
    triggered[token]=true
    return true
func bodypt(w=.5,h=.5,b=null):
    if b==null:b=mob
    var rect=b.get_rect()
    var v=BOUNDS.get(b.texture.resource_path.get_file().get_basename())
    var xy=Vector2(w,h)
    if v!=null:xy=(Vector2(v[0],v[1])+Vector2(v[2],v[3])*xy)/b.texture.get_size()
    if b.flip_h:xy.x=1.-xy.x
    if b.flip_v:xy.y=1.-xy.y
    return to_local(b.to_global(rect.position+rect.size*xy))
func tohero():return to_local(hero.global_position)
func polar(theta,len_=1.):return Vector2.from_angle(theta)*len_
func ease_(x):return smoothstep(0.,1.,x)
func cue(u,x,y):return ease_((u-x)/(y-x))
func live(u,lo,hi,d=.16):return cue(u,lo,lo+d)*(1.-cue(u,hi-d,hi))
func hit(u,rate=7.):return exp(-u*rate) if u>=0 else 0.
func z(j):return fposmod(sin(j*72.544+6.78)*91355.128,1.)
func a(c,alpha):return Color(c,clampf(alpha*c.a,0.,1.))
func efx(id,p,r,tint=Color.WHITE,rot=0.,speed=1.,ttl=1.85):
    if not ClassDB.class_exists("EffekseerEmitter2D"):return null
    var node=ClassDB.instantiate("EffekseerEmitter2D")
    node.set("autoplay",false)
    node.set("autofree",false)
    node.set("effect",images[id])
    node.position=p
    node.rotation=rot
    node.scale=Vector2.ONE*r
    node.modulate=tint
    add_child(node)
    node.call("play")
    if speed!=1.:node.call("set_speed",speed)
    if kind not in ["cells","duchess","bookward"]:
        var da=p.distance_to(bodypt())
        var db=p.distance_to(tohero())
        if minf(da,db)<322.:
            followers.append([node,da>db,p-(tohero() if da>db else bodypt())])
    emitter_count+=1
    var life=Timer.new()
    life.one_shot=true
    node.add_child(life)
    life.timeout.connect(func():
        if is_instance_valid(node):
            node.call("stop")
            node.queue_free())
    life.start(ttl)
    return node
func sound(id,db=-12.,pitch=1.):
    if not principal and id=="the_unwritten/book_page":return
    var who=AudioStreamPlayer.new()
    who.bus="SFX"
    who.stream=image_(AUDIO+id+".wav")
    who.volume_db=db
    who.pitch_scale=pitch
    add_child(who)
    who.finished.connect(who.queue_free)
    who.play()
func at(p,key):
    if not fixed.has(key):fixed[key]=p
    return fixed[key]
func glow(p,r,c,power=1.,aspect=1.,rot=0.):
    if r<1. or power<=.003:return
    stamp(GLOW,p,r*2.,rot,a(c,power),aspect)
func stamp(id,p,width,rot=0.,color=Color.WHITE,ratio=1.,flip=false):
    if width<=.5 or color.a<.004:return
    var im=image_(id) if id is String else id
    var size=Vector2(width,width*im.get_height()/im.get_width()*ratio)
    draw_set_transform(p,rot,Vector2(-1,1) if flip else Vector2.ONE)
    draw_texture_rect(im,Rect2(-size*.5,size),false,color)
    draw_set_transform(Vector2.ZERO)
func gleam(p,r,c,f=1.,ang=0.):
    glow(p,r*1.25,c,f*.72)
    glow(p,r*1.56,c,f,.069,ang)
    glow(p,r*.77,BONE,f,.063,ang+1.57)
    glow(p,r*.33,Color.WHITE,f)
func skinfx(c,f,kind=1,center=Vector2(.5,.46),sz=1.,b=null):
    if f<.01:return
    if b==null:b=mob
    if skin.size()<=coating:
        var w=Sprite2D.new()
        w.material=ShaderMaterial.new()
        w.material.shader=SKIN
        w.z_index=-1
        add_child(w)
        skin.append(w)
    var copy=skin[coating]
    coating+=1
    copy.visible=true
    copy.texture=b.texture
    copy.centered=b.centered
    copy.flip_h=b.flip_h
    copy.flip_v=b.flip_v
    copy.offset=b.offset
    copy.global_transform=b.global_transform
    copy.material.set_shader_parameter("tint",c)
    copy.material.set_shader_parameter("mixval",f)
    copy.material.set_shader_parameter("age",t)
    copy.material.set_shader_parameter("focus",center)
    copy.material.set_shader_parameter("kind",kind)
    copy.material.set_shader_parameter("size",sz)
func pathfx(p,l,m,q,c,width,amount=1.,mode=0,scatter=.51,speed=1.,start=0.,stop=1.,pulse=0.):
    if amount<.012 or width<1. or stop-start<.002:return
    if wave.size()<=slot:
        var n=Line2D.new()
        n.texture_mode=Line2D.LINE_TEXTURE_STRETCH
        n.material=ShaderMaterial.new()
        n.material.shader=FLOW
        n.joint_mode=Line2D.LINE_JOINT_BEVEL
        add_child(n)
        wave.append(n)
    var n=wave[slot]
    slot+=1
    n.visible=true
    n.width=width
    var pts=PackedVector2Array()
    for i in 40:
        var v=lerpf(start,stop,i/39.)
        var w=p.bezier_interpolate(l,m,q,v)
        w.y+=pulse*sin(v*PI)*sin(t*6.-v*12.)
        pts.append(w)
    n.points=pts
    n.material.set_shader_parameter("hue",c)
    n.material.set_shader_parameter("heart",c.lerp(Color.WHITE,.82))
    n.material.set_shader_parameter("time",t+.61*slot)
    n.material.set_shader_parameter("scatter",scatter)
    n.material.set_shader_parameter("speed",speed)
    n.material.set_shader_parameter("mode",mode)
    n.material.set_shader_parameter("fade",amount)
func flecks(p,u,c,amount,rad,vec=Vector2(0,-95),life=.72,fall=350.,size=6.):
    if u<0 or u>life*1.23:return
    for i in amount:
        var v=u/life-.12*z(i+7)
        var f=live(v,0.,.59+.49*z(i+15),.17)
        if f<=0:continue
        var dir=polar(2.4*i+1.64)*rad*(.16+.86*z(i+21))+vec
        var q=p+dir*(1.-exp(-v*1.84))+Vector2(0,fall*u*u)
        var r=(.34+z(i+5))*size
        var ang=(dir+Vector2(0,fall*u*2.)).angle()
        glow(q,3*r,c,.73*f)
        glow(q,2.1*r,BONE,f,.21,ang)
func sweep(p,rot,r,c,f=1.,ratio=1.):
    stamp(ARC,p,r,rot,a(c,f),ratio)
func aura(key,pt,extent,shape,c,strength,pressure=0.,rot=0.):
    if strength<.007 or extent.x<.4 or extent.y<.4:return
    if not pool.has(key):
        var layer=ColorRect.new()
        layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
        layer.material=ShaderMaterial.new()
        layer.material.shader=AB
        layer.z_index=-2
        add_child(layer)
        pool[key]=layer
    var n=pool[key]
    n.visible=true
    n.size=extent
    n.pivot_offset=extent*.5
    n.position=pt-extent*.5
    n.rotation=rot
    n.material.set_shader_parameter("shape",shape)
    n.material.set_shader_parameter("time",t)
    n.material.set_shader_parameter("amount",strength)
    n.material.set_shader_parameter("pressure",pressure)
    n.material.set_shader_parameter("glow_tint",c)

func fragment(key,p,shape,anchor,scale_,angle,tint=Color.WHITE):
    if absf(scale_.x)<6. or absf(scale_.y)<6. or tint.a<=.01:return
    var im=image_(key)
    var verts=PackedVector2Array()
    var uv=PackedVector2Array()
    for pt in shape:
        var v=Vector2(pt[0],pt[1])
        verts.append(p+((v-anchor)*scale_).rotated(angle))
        uv.append(v)
    draw_polygon(verts,PackedColorArray([tint]),uv,im)

# These points are the blade root and tip in each pose's visible bounds.
func sword():
    if pose.ends_with("ability_1"):return [bodypt(.124,.51),bodypt(.197,.955)]
    if pose.ends_with("ability_2"):return [bodypt(.349,.555),bodypt(.003,.954)]
    if pose.ends_with("attack_1"):return [bodypt(.461,.098),bodypt(.97,.396)]
    if pose.ends_with("special_1"):return [bodypt(.405,.102),bodypt(.902,.399)]
    if pose.ends_with("attack_2"):return [bodypt(.406,.514),bodypt(.004,.951)]
    if pose.ends_with("special_2"):return [bodypt(.446,.552),bodypt(.004,.965)]
    if pose.ends_with("hurt"):return [bodypt(.32,.454),bodypt(.003,.892)]
    return [bodypt(.361,.563),bodypt(.004,.947)]

func sunsteel(h,tip,amount,radiant,reach):
    if amount<.012:return
    # Leave the hilt untouched. Begin just above the crossguard.
    h=h.lerp(tip,.088)
    var edge=tip-h
    var length_=edge.length()
    var axis=edge.normalized()
    var side=axis.orthogonal()
    var spin=edge.angle()
    if not pool.has("steel"):
        var n=ColorRect.new()
        n.mouse_filter=Control.MOUSE_FILTER_IGNORE
        n.material=ShaderMaterial.new()
        n.material.shader=BLADE
        add_child(n)
        pool["steel"]=n
    var blade=pool["steel"]
    blade.show()
    blade.size=Vector2(length_/.82,clampf(length_*.78,157.,241.))
    blade.pivot_offset=blade.size*.5
    blade.position=(h+tip)*.5-blade.pivot_offset
    blade.rotation=spin
    blade.material.set_shader_parameter("charge",amount)
    blade.material.set_shader_parameter("age",t)
    blade.material.set_shader_parameter("edge",reach)
    blade.material.set_shader_parameter("consecrate",radiant)
    var c=Color("ffb01d").lerp(Color("ffe071"),radiant)
    var breath=.75+.21*sin(t*5.4)
    glow(tip,41.,c,amount*breath,.13,spin)
    for j in [-1,1]:
        var b=h+edge*.29+side*(j*(66+14*sin(t*3.+j)))
        var d=h+edge*.68+side*(j*(7.+9.*cos(t*3.5)))
        pathfx(h,b,d,tip,c,21,amount*.67,0,.19,.81,0.,minf(1.,reach))
        for i in 12:
            var u=fmod(t*.64+z(i+j*17),1.)
            var ember=h.bezier_interpolate(b,d,tip,u)
            var lift=fmod(t*(.66+.3*z(i))+z(32-i),1.)
            ember+=Vector2(-16*sin(lift*3.),-92.*lift*lift)
            gleam(ember,3.+z(i+42)*13.,c,amount*sin(lift*PI)*.92,spin)

func champion(q,p):
    var ritual=maxf(since("sacrifice"),since("renew"))
    var up=pose.ends_with("attack_1") or pose.ends_with("special_1")
    var down=pose.ends_with("attack_2") or pose.ends_with("special_2")
    var strike=since("slash")
    var renew=(state&2)!=0 or (strike>=0 and (last_charge&2)!=0)
    var blade=sword()
    var h=blade[0]
    var tip=blade[1]
    var blood=Color("df0525") if since("renew")<0 else Color("ff9212")
    var hot=Color("ff690c")
    var sun=Color("ffcf4c")
    var chest=bodypt(.41,.44)
    var u=ritual
    var feed=live(u,.02,1.16,.27) if strike<0 else 0.
    if once("sacrifice",.11) or once("renew",.11):
        sound("blackflame_grasp_furnace",-16,1.16)
        efx("black_kingdom_charge",chest,136,Color(1.,.56 if renew else .17,.026,.64),0.,1.4)
    if feed>.0:
        skinfx(hot,feed*.81,0)
        for i in 6:
            var v=(i-2.5)*.4
            var b=chest+Vector2(-137-62*sin(i),-156*v)
            var blade_point=h.lerp(tip,.26+.60*z(i+32))
            var d=blade_point+Vector2(128*v,-121.-v*65)
            pathfx(chest,b,d,blade_point,blood.lerp(hot,z(i)),51.,feed*.87,1,.77,1.55,0.,cue(u,.06,.41))
            var w=fmod(i*.61+t*1.76,1.)
            gleam(chest.bezier_interpolate(b,d,blade_point,w),18.+sin(w*3.)*12,hot,feed)
        gleam(chest,104,hot,feed)
    if strike>=0 and up and not age.has("raise"):
        note("raise")
        if last_charge!=0:sound("blackflame_sword_heavy_swing",-14,1.1)
    if strike>=0 and down and not age.has("hit_sun") and last_charge!=0:
        note("hit_sun")
        sound("first_seraph/solar_impact",-11,.91 if renew else 1.15)
        efx("solar_ground_impact",p+Vector2(0,114),198 if renew else 142,Color(1.,.76,.49))
        efx("sunflare_arc",p+Vector2(66,-40),178,Color(1.,.61,.39))
    var dt=since("hit_sun")
    var strength=maxf(charged,.87*feed)
    var reach=1.09
    if u>=0 and u<.88 and strike<0:reach=cue(u,.13,.71)*1.09
    sunsteel(h,tip,strength,1. if renew else .53,reach)
    if dt<0 or dt>.96:return
    var col=sun if renew else hot

    var m=live(dt,-.06,.5,.122)
    var point=p+Vector2(10,135)
    if renew and once("hit_sun",.073):efx("heavenly_ray",p,180,Color(1.,.82,.5))
    var foot=1.-exp(-dt*7.)
    stamp(BURST,point-Vector2(0,47),190+432*foot,0.,a(Color.WHITE,m))
    sweep(p+Vector2(77,-58),-.62-dt*3.,544+foot*249.,Color.WHITE,m)
    pathfx(p+Vector2(241,-361),p+Vector2(-203,-93),p+Vector2(-200,141),p+Vector2(162,163),hot,153,m,1,.4,2.)
    if renew:pathfx(p+Vector2(130,-632),p+Vector2(52,-264),p,point,sun,212,m,2,.22)
    flecks(point,dt,col,70,289,Vector2(-56,-277),.81,558.,10.)


func duchess(q,p):
    var u=since("WHICH_WAY")
    var dt=since("theft")
    var leave=cue(since("expire"),0.,.48)
    var f=cue(u,.146,.52)*(1.-leave)
    portal.visible=f>.003
    if u<.01:return
    var transfer=live(dt,-.013,.92,.19)*(1.-cue(dt,.47,.89))
    var swing=live(u,.345,1.91,.37)*(1.-cue(u,1.21,1.83)) if hits("theft")==0 else transfer
    var impact=hit(dt-.23,7.)
    var hand=bodypt(.086,.308)
    var pull=live(u,.012,1.05,.26)
    var top=gate-Vector2(0,153)
    for i in [-1,1]:
        var b=hand+Vector2(-61,-141+66*i)
        var d=top+Vector2(102,-77*i)
        var x=cue(u,.01,.46)
        pathfx(hand,b,d,top,GOLD if i>0 else ORCHID,41,pull,0,.37,1.28,cue(u,.53,1.04),x,6.)
        gleam(hand.bezier_interpolate(b,d,top,x),38,BONE,pull)
    if f<.003:return
    portal.position=gate
    portal.self_modulate=Color(1.,1.,1.,f)
    portal.material.set_shader_parameter("age",t)
    portal.material.set_shader_parameter("angle",swing*1.382)
    portal.material.set_shader_parameter("strike",impact)
    portal.material.set_shader_parameter("arrival",pull)
    glow(gate-Vector2(0,43),207,Color("5524a9"),.83*f,1.24)
    glow(gate,144,Color("4394ff"),(.42+.51*swing)*f)
    var blue=Color("82ccff")
    for j in 17:
        var w=fmod(t*.56+z(j),1.)
        var sign_=1 if j%2==0 else -1
        var px=gate+Vector2(sign_*(119+sin(t*.72+j)*16),116.-291.*w)
        gleam(px,6+8*z(j+14),GOLD if j%3==0 else blue,sin(w*PI)*f,.88)
    if once("WHICH_WAY",.38):
        efx("rune_ring",gate,149,Color(.72,.72,1.,.50))
        sound("duchess_key_form",-16,.82)
    if once("theft",.229):
        efx("card_rupture",gate,128,Color(.65,.48,1.,.91))
        sound("reflection_card_shatter",-18,1.47)
    if dt<0 or dt>.93:return
    for i in 6:
        var w=cue(dt,-.038+.009*i,.212+.014*i)
        var turn=-1 if i%2==0 else 1
        var start=card_origin+Vector2(21*i-47,32*turn)
        var b=start+Vector2(turn*(146.+28*i),-79)
        var c=gate+Vector2(-turn*(68.+15*i),94)
        pathfx(start,b,c,gate,ORCHID if turn<0 else GOLD,48 if i%2==0 else 23,sin(w*PI)*f,0,.62,1.55,maxf(0.,w-.62),w,9.)
        gleam(start.bezier_interpolate(b,c,gate,w),27.,BONE,sin(w*PI))
    flecks(gate,dt-.215,GOLD,27,178)

func rune(q,p):
    var u=since("RUNE_BEAM")
    if not age.has("ready") and u<0:return
    var g=since("ready")
    if once("ready"):efx("glass_laser_charge",q,148,Color(.25,1.,.98,.83))
    if once("RUNE_BEAM"):sound("riftwatcher/riftbeam_charge",-19,1.49)
    if pose.ends_with("special_2") and u>=0 and not age.has("fire"):note("fire")
    var dt=since("fire") if age.has("fire") else (-.08 if pose.ends_with("special_1") else -1.)
    var charge=cue(g,0.,.49) if u<0 else (1.-cue(dt,.16,.53))
    if (u<0 and state==0) or (u>1.3 and dt<0):return
    var center=bodypt(.626,.458) if pose.ends_with("special_2") else bodypt(.421,.458)
    var dst=p+Vector2(61 if blocked else 0,-16)
    var c=Color("2beec5")
    if charge>.005:
        var w=149+charge*136+14*sin(t*9.)
        stamp(RUNE,center,w,t*1.52,a(Color(.51,1.15,.88),charge*.8))
        stamp(RUNE,center,w*.74,-t*2.7,a(ICE,charge*.57))
        for i in 12:
            var x=fmod(t*1.6+i*.618,1.)
            var s0=center+polar(i*2.4+t*.86,171.)
            var s1=s0.lerp(center,.45)+polar(i*2.4+t*.86+1.57,41.)
            var tip=s0.bezier_interpolate(s1,s1,center,x)
            gleam(tip,11,c,charge*sin(x*PI))
        gleam(center,88*charge,c,.87)
    skinfx(c,.49*charge,1)
    if dt<-.1 or dt>.88:return
    var reach=cue(dt,-.077,.019)
    var amp=live(dt,-.082,.49,.136)
    var tip=center.lerp(dst,reach)
    var side=(tip-center).normalized().orthogonal()
    var mid=center.lerp(tip,.5)
    if once("fire"):
        efx("glass_laser_flash",dst,185,Color(.21,1.,1.,.93))
        efx("rune_ring",center,110,Color(.29,1.,1.,.86))
        sound("riftwatcher/riftbeam",-16,1.21)
    if amp>.01:
        pathfx(center,center.lerp(tip,.34),center.lerp(tip,.68),tip,c,135*amp,amp,2,.2,2.)
        for sign_ in [-1,1]:
            var n=side*sign_*(85+39*sin(dt*18))
            pathfx(center,center.lerp(tip,.31)-n,center.lerp(tip,.77)+n,tip,ICE,41,amp,0,.49,2.4,0.,1.,9.)
        for j in 5:
            var r=fmod(dt*2.5+j*.2+1.,1.)
            var x=center.lerp(tip,r)
            stamp(RUNE,x,(97+sin(r*6.28)*32)*amp,t*5+j,a(Color(.63,1.4,1.38),amp*.81),1.)
        gleam(tip,172,c,amp)
        gleam(center,134,ICE,amp)
    flecks(dst,dt,c,46,216,Vector2(60,-50),.56,213)


func maw(q,p):
    var c=Color("d4ef30")
    var bite=since("DEVOURING_BLOOM")-.20
    var over=since("wilt")
    var strike=since("tendon")
    var stage_=clampi(3-ceili(3.*maxf(state,0)/maxf(1,peak)),0,3)
    var ready=cue(since("regrow"),0.,.32) if state>0 else 0.
    if over>=0 and over<.32:ready=1.-cue(over,0.,.32)
    if bite>=0:ready=1.-cue(bite,.08,.28)
    if once("regrow"):efx("crownroot_pollen",bodypt(.37,.73),97,Color(.88,1.,.59,.77))
    if ready>.01:
        var jaw=bodypt(.27,.34)
        glow(jaw,111,Color("421109"),.3*ready)
        skinfx(c,.28*ready,2,Vector2(.33,.4),2.03)
        for j in range(stage_,3):
            var x=.134+j*.082
            var up=bodypt(x,.151+.068*j)
            var lo=bodypt(x-.041,.56-j*.014)
            var off=Vector2(3.5*sin(t*7.+j),0)
            pathfx(up,up.lerp(lo,.23)+off,up.lerp(lo,.72)+off,lo,Color("e85636"),11.+j*3,ready*.81,3,.24,.64)
        for i in 7:
            var top=bodypt(.058+i*.048,.594-.011*i)
            var y=fmod(z(i+18)+t*.91,1.)
            var len_=50.+35*z(i)
            var end0=top+Vector2(4.*sin(4*t+i),len_*pow(y,2.))
            pathfx(top,top,top.lerp(end0,.61),end0,c,7.3,ready*(1.-cue(y,.56,.98)),0,.12)
            stamp(V+"the_unwritten/effekseer/textures/ink_drop.png",end0,13.*sin(PI*y),0.,a(Color(8,3.8,.26),ready))
            glow(end0,12,c,sin(y*PI)*ready)
    if once("tendon"):
        efx("crownroot_impact",bodypt(.2,.44),65,Color(.96,.75,.2,.77),0,1.57)
        sound("the_unwritten/ink_splash",-16,.85)
    if once("wilt"):
        efx("glowcap_poison",bodypt(.26,.52),87,Color(.67,1.,.24,.62),.1,1.44)
        sound("crownroot/gallop",-15,1.2)
    if once("DEVOURING_BLOOM",.34):
        efx("crownroot_impact",p,131,Color(.9,1.,.57))
        sound("diarite_maw/emergence_roar",-14,1.49)
    var v=live(bite,.015,.52,.15)
    if v>0:
        for i in [-1,1]:
            var start=bodypt(.13,.41)
            pathfx(start,start+Vector2(-156,193*i),p+Vector2(40,128*i),p,c,68,v,1,.62,2.)
        stamp(V+"the_unwritten/effekseer/textures/ink_splash.png",p,319*v,-.8,a(Color(6,5,.56),v*.8))
    flecks(q-Vector2(68,18),strike,c,22,121,Vector2(-77,-51),.6)
    flecks(p,bite-.19,c,38,220,Vector2(-59,-128),.81)


func bloom(q,p):
    var ready=since("regrow")
    var u=since("DEVOURING_BLOOM")
    var c=Color("adf330")
    if ready>=0 and u<0:
        var w=live(ready,-.03,.96,.29)
        aura("bud",q-Vector2(12,21),Vector2(312,325),4,Color("5ecc33"),w*.54)
        skinfx(c,w*.48,3)
        flecks(q+Vector2(0,81),ready,c,32,115,Vector2(0,-195),.77,123.)
    if u<0:return
    if pose.ends_with("special_2") and not age.has("closed"):note("closed")
    var v=since("closed")
    if v>=0 and once("closed"):
        efx("glowcap_poison",p,159,Color(.86,1.,.32,.82),0.,1.62)
        sound("clinker_wyvern/furnace_bite_impact",-11,.73)
    var f=cue(u,.026,.29)*(1.-cue(v,.085,.425))
    var clamp_=cue(v,-.023,.113)
    var pt=p+Vector2(22,-12)
    var force=live(v,-.078,.83,.21)
    aura("sap",pt,Vector2(405.,421.),4,Color("8ab711"),force*.43)
    var w=cue(u,.032,.31)
    var gum=Color("e4431b")
    var jaw=bodypt(.177,.37)
    for i in [-1,1]:
        var y=167.-clamp_*119.
        var left=pt+Vector2(-156,y*i*.51)
        var right=pt+Vector2(143,y*i*.55)
        var b0=pt+Vector2(-97,(y+41)*i)
        var b1=pt+Vector2(86,(y+42)*i)
        pathfx(jaw,jaw+Vector2(-101,171*i),b1,right,c,91,f*.79,1,.75,1.66,0.,w,11.)
        pathfx(left,b0,b1,right,gum,101,f*.65,1,.54,.62,1.-w,1.)
        pathfx(left,b0+Vector2(0,27*i),b1+Vector2(0,27*i),right,c,68,f*.63,3,.68,1.1,1.-w,1.)
        for j in 9:
            var x=.047+j*.114
            var appear=cue(u,.044+.014*(8-j),.209+.014*(8-j))
            if appear<.085:continue
            var hinge=left.bezier_interpolate(b0,b1,right,x)
            var twist=(x-.5)*1.25*i-.22*i
            var sz=Vector2(512.,457.)*appear*(1.17 if j%3==0 else .75)
            sz.y*=-i
            fragment(MAW,hinge,[[.257,.174],[.324,.19],[.325,.226],[.304,.253],[.285,.305],[.259,.29],[.246,.239]],Vector2(.29,.194),sz,twist,a(Color(1.05,1.,.89),f))
            gleam(hinge,21,c,f*.72)
    flecks(pt,v,c,58,224,Vector2(-86,-168),.79,384.,8.)
    for j in 12:
        var e=pt+polar(2.4*j,184*z(j)+43.)*cue(v,.015,.71)
        e.y+=183.*maxf(0.,v)*maxf(.0,v)
        aura(j,e,Vector2.ONE*(39+29*z(12+j)),4,c,force*.42)


func bookward(q,p):
    var partner=bodypt(.5,.46,ally)
    var w=since("BOOKWARD")
    if w<0:return
    var u=since("share")
    var dt=u
    var ink=Color("2d4cd3")
    var cast=cue(w,.07,.63)
    var open=live(w,.1,2.1,.42)
    var source=bodypt(.30,.39)
    var end0=partner-Vector2(88,1)
    var place=q.lerp(partner,.52)-Vector2(0,104+85*cast+6*sin(3*t))
    var protect=cue(w,.64,1.24)
    var dmg=live(dt,-.13,.56,.165)
    var reflect=live(dt,.095,.85,.23)
    if principal and once("BOOKWARD",.17):
        efx("book_emblem",place,103,Color(.7,.88,1.,.79))
        sound("the_unwritten/book_page",-13,.82)
    if once("BOOKWARD",.68):efx("ward_shield",end0,139,Color(.46,.79,1.,.86))
    if once("share",.0):
        efx("ink_splash",end0,99,Color(.56,.73,1.))
        sound("the_unwritten/ink_splash",-17,1.13)
    if once("share",.23):
        efx("rune_strike",source,91,Color(.68,.92,1.))
        sound("the_unwritten/book_close_loud",-15,.95)
    var length_=source.distance_to(end0)
    var c0=source.lerp(end0,.33)-Vector2(0,128+length_*.17)
    var c1=source.lerp(end0,.67)-Vector2(0,128+length_*.17)
    for i in [-1,1]:
        var lift=Vector2(0,i*17)
        pathfx(source,c0+lift,c1+lift,end0,ICE if i<0 else ink,42,cast*(.73+.27*reflect),3,.29,.69,0.,cue(w,.27,.87),7.)
    for j in 17:
        var v=fmod(t*.29+float(j)/17.,1.)
        var loc=source.bezier_interpolate(c0,c1,end0,v)
        var dir=source.bezier_interpolate(c0,c1,end0,v+.02)-loc
        gleam(loc,8.+z(j*9)*7.,GOLD,protect*sin(PI*v),dir.angle())
    if open>.01 or reflect>.01:
        var f=maxf(open,reflect)
        var page="closed" if w<.28 else ("half" if w<.42 or (dt>.22 and dt<.31) else "open")
        glow(place,112,ICE,f)
        stamp(TOME+page+".png",place,166*f,-.035+.06*sin(t*4.),a(Color.WHITE,f))
        gleam(place-Vector2(0,7),46.,GOLD,f)
    stamp(WARD,end0,155+32*dmg,-.06,a(Color.WHITE,(.68+.32*dmg)*protect))
    skinfx(ICE,.19*protect+.77*dmg,1,Vector2(.5,.44),1.,ally)
    skinfx(ICE,reflect,3)
    var v=cue(dt,-.03,.39)
    pathfx(end0,c1,c0,source,GOLD,85,reflect,1,.41,1.3,maxf(v-.52,0.),v)
    gleam(end0.bezier_interpolate(c1,c0,source,v),86,BONE,dmg)
    flecks(end0,dt,ICE,24,160,Vector2(-55,-125))
    flecks(source,dt-.32,GOLD,29,170)
    stamp(WARD,source,203,0.,a(BONE,reflect*.84))


func brand(q,p):
    var u=since("CROWN_BRAND")
    if not age.has("ready"):return
    var heat=Color("ff4505")
    var up=pose.ends_with("special_1") or pose.ends_with("attack_1")
    var down=pose.ends_with("special_2") or pose.ends_with("attack_2")
    var end0=bodypt(.074,.247)
    if up:end0=bodypt(.065,.114)
    if down:end0=bodypt(.059,.217)
    var f=brand_heat
    if once("ready"):
        sound("blackflame_grasp_furnace",-16,.82)
    if down and u>=0 and not age.has("sear"):
        note("sear")
        sound("blackflame_grasp_brand",-8,.89 if not blocked else 1.24)
        efx("molten_contact",p,167,Color(1.,.63,.32))
        efx("ruler_stab_aftershock",p,157,Color(1.,.38,.16))
    var dt=since("sear")

    var dest=p+Vector2(4.,-29.)
    var white=cue(u,.06,.37)*(1.-cue(dt,.02,.28))
    var charge=f*(1.-cue(dt,.09,.55))
    var power=charge*(.48+.38*white+sin(t*16.)*.068)
    var tip=end0+Vector2(11.,-2.)
    aura(9,tip-Vector2(12.,69),Vector2(182.,282.),4,heat,.57*charge)
    glow(tip,86+white*72,heat,power)
    gleam(tip,52+white*33,GOLD,power,.07)
    for i in 36:
        var w=fmod(t*(.72+z(3*i))+z(i),1.)
        var pt=tip+Vector2((z(17+i)-.5)*55.+sin(w*7.+i)*18.*w,-(92.+z(20+i)*91.)*w*w)
        glow(pt,3.+z(i+42)*12,heat.lerp(GOLD,z(i)),sin(PI*w)*power,.26,-1.47+.4*cos(t*3.+i))
    if dt<0 or dt>1.45:return
    var flash=hit(dt,6.)
    var scar=live(dt,-.06,1.34,.27)
    var scale_=Vector2(1011,674)*(1.+flash*.48)
    if down:pathfx(tip,tip.lerp(dest,.24),dest,dest+Vector2(-38,0),GOLD,147,flash,2,.48,2.)
    aura("smoke",dest+Vector2(-dt*27,-dt*180),Vector2(274.,362.)*(.6+dt),4,Color("d46132"),scar*.87)
    glow(dest,156,heat,flash+scar*.49)
    fragment(IRON,dest,[[.006,.125],[.119,.126],[.117,.236],[.106,.266],[.014,.259]],Vector2(.062,.211),scale_,-.112,a(Color(.48+.91*scar,.11+.96*scar,.07+.63*scar),scar))
    var tint=GOLD if not blocked else ICE
    gleam(dest,181,tint,flash,.12)
    flecks(dest,dt,heat,99,284,Vector2(-144,-199),.83,534.,8.)
    flecks(dest,dt-.094,tint,42,231,Vector2(-94,-142),.71,289.,6.)


func cells(p):
    var u=since("Corruption")
    if u<.12:return
    var dt=since("point")
    var origin=palm
    var home=p+Vector2(1,-144)
    var col=Color("a629f8")
    if once("Corruption",.15):sound("abyssal_inhale",-19,1.35)
    if once("point"):
        fixed["finger"]=palm
        efx("abyssal_eye_pulse",palm,120,Color(.78,.32,1.))
    if dt<0:return
    origin=fixed["finger"]
    var flux=cue(dt,.03,.69)
    var split=cue(dt,.53,1.26)
    var shell=live(dt,.02,1.81,.24)
    var loc=origin.lerp(home,flux)
    var y=cue(dt,1.37,1.81)
    if once("point",.67):
        sound("the_unwritten/ink_splash",-14,.62)
        efx("ink_splash",loc,112,Color(.7,.26,1.))
    if once("point",1.41):efx("card_rupture",loc,131,Color(.64,.19,1.))
    for j in 5:
        var x=sin(j*4.+t*4.)*(61+j*12.)
        var p0=origin+Vector2(x,126.)
        var p1=loc-Vector2(x,144.)
        pathfx(origin,p0,p1,loc,PINK if j==2 else col,55.,shell*(1.-cue(dt,.71,1.24)),3,.639,.89,0.,1.,13.)
    var l=loc-Vector2(split*153.,26*sin(split*PI))
    var r=loc+Vector2(split*153.,26*sin(split*PI))
    pathfx(l,l+Vector2(96,-36),r+Vector2(-115,37),r,col,137-90*split,live(dt,.77,1.52,.23),1,.71,.89)
    for i in [-1,1]:
        var core=(r if i==1 else l)+Vector2(40*i*y,186*y*y)
        var rad=(176.+28*sin(dt*4.))*(1.-y*.87)*shell
        aura(i,core,Vector2(rad*(1.16-.24*split),rad*(.97+.16*split)),1,ORCHID if i<0 else PINK,shell,0.,-i*.28+dt*i)
        for j in 8:
            var theta=t*2.+3.14159*j*.25
            var sat=core+polar(theta,rad*(.43+.32*z(4+j)))
            aura(20+10*i+j,sat,Vector2.ONE*rad*(.09+.18*z(j)),1,ORCHID,shell)
            glow(sat,rad*.17,ORCHID,shell*.55)
        flecks(core,dt-1.338,ORCHID,31,116,Vector2(i*79,-105),.75,217.)
    gleam(loc,114.,MAUVE,hit(dt-.927,7.))

