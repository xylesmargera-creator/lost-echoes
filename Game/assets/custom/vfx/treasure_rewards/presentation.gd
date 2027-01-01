extends Node2D
# Elapsed time is local to each offer. An outgoing claim can finish after the next lift.
const PROFILES=preload("profiles.gd").ITEMS
const SPARKS=preload("sparks.gd")
const LIGHT=preload("chamber.gdshader")
const PIECE=preload("loot.gdshader")
const DOT=preload("res://assets/custom/vfx/abyssal_map_nova/textures/spark.png")
const GLOW=preload("res://assets/custom/vfx/abyssal_map_nova/textures/soft_light.png")
const TIERS={
    "Common":["c6d9fd","d0d5df"],"Uncommon":["28ec94","69d68a"],
    "Rare":["349bff","5aafff"],"Epic":["b952ff","bb7dff"]
}
const MID=Vector2(960,382)
const INV=Vector2(1680,99)
const PLAYER=Vector2(480,535)
const GUEST=Vector2(1440,535)
var wash:=ShaderMaterial.new()
var chamber:ColorRect
var clock:=3.
var active:Node2D
var closing:Node2D
var glint:Node2D
var layers:Array[Node2D]=[]
var tint:=Color("ffaa22")
var pulse_time:=2.
var inventory:Control

func _ready():
    wash.shader=LIGHT
    # The binding warm-up instantiates this scene without entering the tree.
    chamber=ColorRect.new()
    chamber.material=wash
    chamber.size=Vector2(1920,1080)
    chamber.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(chamber)
    paint_room(-1.,-1.,-1.,0.)

func open_chest():
    clock=0.
    glint=SPARKS.new()
    glint.dot=DOT
    glint.glow=GLOW
    glint.id=0
    glint.tone=tint
    glint.spec=PROFILES.gold
    glint.intro=true
    add_child(glint)

func clear_offer():
    if is_instance_valid(glint):
        glint.queue_free()
        glint=null
    if active:
        layers.erase(active)
        active.hide()
        active.queue_free()
        active=null

func offer(key:String,art:Texture2D,tier:String,fracture:bool,corrupt:bool,resume:bool,side:float,meeting:=false)->Dictionary:
    clear_offer()
    chamber.visible=not meeting
    var row:Dictionary=PROFILES[key].duplicate()
    row.key=key
    row.fractured=fracture
    row.corrupted=corrupt
    row.meeting=meeting
    if row.equip:
        var palette:Array=TIERS.get(tier,TIERS.Common)
        row.tier=tier
        row.light=palette[0]
        row.tint=palette[1]
        if not row.has("accent"):row.accent=row.light
    tint=Color(row.light)
    var group:=Node2D.new()
    group.name="Offer"
    active=group
    layers.append(group)
    add_child(group)
    var piece:=Sprite2D.new()
    piece.name="Artwork"
    piece.texture=art
    piece.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    var coat:=ShaderMaterial.new()
    piece.material=coat
    coat.shader=PIECE
    coat.set_shader_parameter("tint",tint)
    coat.set_shader_parameter("area",art.get_size())
    for front in [false,true]:
        var layer:=SPARKS.new()
        layer.dot=DOT
        layer.glow=GLOW
        layer.spec=row
        layer.front=front
        layer.name="Highlights" if front else "Trails"
        layer.id=row.id
        layer.tone=tint
        layer.accent=Color(row.accent)
        layer.side=maxf(148.,side)
        layer.meeting=meeting
        if meeting:layer.target=PLAYER
        group.add_child(layer)
        if not front:group.add_child(piece)
    row.age=3. if resume else 0.
    row.taken=-1.
    row.fit=float(row.diameter)/maxf(art.get_width(),art.get_height())
    group.set_meta("motion",row)
    animate(group,row)
    return {"impact":row.impact,"diameter":row.diameter,"title":Color("fffaf1"),"color":Color(row.tint).lightened(.28)}

func take():
    if not active:return
    var row:Dictionary=active.get_meta("motion")
    row.taken=0.
    active.name="Collecting"
    closing=active
    active=null
    if row.kind!="Gold" and not row.meeting:
        inventory=get_parent().get_node("Inventory")
        inventory.pivot_offset=inventory.size*.5
        pulse_time=0.

func bell(x:float)->float:return exp(-x*x)

func animate(group:Node2D,row:Dictionary):
    var piece:Sprite2D=group.get_child(1)
    var a:float=row.age
    var h:float=a-row.impact
    var b:float=row.taken
    var key:=clampf(a/float(row.impact),0.,1.)
    var r:=1.-pow(1.-key,2.1)
    var launch:=smoothstep(.0,.58,b)
    var jolt:=bell((h-.009)*10.)
    var breath:=sin(h*3.1)*6.*smoothstep(.03,.54,h)
    var pull:=bell((b-.05)*18.)
    var point:=Vector2(960,874).lerp(MID,r)+Vector2(0,breath-20*jolt+17*pull)
    if row.meeting:point=GUEST.lerp(MID,r)+Vector2(0,breath-20*jolt+17*pull-106.*sin(r*PI))
    var spin:float=row.spin*(1.-r)+.064*jolt
    var size:=lerpf(.18,1.,r)*(1.+.129*jolt-.044*bell((h-.146)*14.))
    if row.kind=="Amulet":spin+=.10*sin(h*5.2)*exp(-maxf(h,0.)*1.35)
    if row.kind=="Gem":spin+=.064*sin(h*3.7)
    var fade:=smoothstep(.505,.59,b)
    if row.kind=="Gold":
        fade=smoothstep(.005,.245,b)
        size*=1.-.11*pull+.40*fade
    else:
        point=point.lerp(PLAYER if row.meeting else INV,launch)-Vector2(44.,92.)*(4.*launch*(1.-launch))
        spin+=(TAU if row.kind=="Ring" or row.kind=="Consumable" else .51)*launch
        size*=(1.-.776*sqrt(launch)-.16*pull)
    piece.position=point
    piece.rotation=spin
    piece.scale=Vector2.ONE*size*float(row.fit)
    piece.visible=fade<1.
    piece.material.set_shader_parameter("born",smoothstep(.005,.14,a)*(1.-fade))
    piece.material.set_shader_parameter("flare",.76*(1.-smoothstep(.11,.84,key))+.34*jolt+.66*(fade if row.kind=="Gold" else launch))
    piece.material.set_shader_parameter("sweep",(h-.20)*1.69)
    for i in [0,2]:
        group.get_child(i).setup(clock,a,h,b,r,point,spin,size*row.diameter)
    if chamber.visible and (group==active or not active):
        paint_room(a,h,b,3.-2.4*smoothstep(.14,.88,b))

func paint_room(a:float,h:float,b:float,tail:float):
    wash.set_shader_parameter("t",clock)
    wash.set_shader_parameter("tint",tint)
    wash.set_shader_parameter("h",h)
    wash.set_shader_parameter("a",a)
    wash.set_shader_parameter("b",b)
    wash.set_shader_parameter("tail",tail)
    wash.set_shader_parameter("lip",540.+130.*smoothstep(1.09,1.79,clock)+208.)

func _process(delta:float):
    clock+=delta
    if glint:glint.setup(clock,clock-1.28,clock-1.78,-1.,0.,MID,0.,0.)
    if layers.is_empty() and chamber.visible:
        paint_room(clock-1.28 if glint else -1.,-1.,-1.,3. if glint else .0)
    if pulse_time<1.:
        pulse_time+=delta
        inventory.scale=Vector2.ONE*(1.+.079*bell((pulse_time-.58)*15.))
    for group in layers:
        var row:Dictionary=group.get_meta("motion")
        row.age+=delta
        if row.taken>=0.:row.taken+=delta
        animate(group,row)
    if closing and closing.get_meta("motion").taken>1.10:
        layers.erase(closing)
        closing.queue_free()
        closing=null

