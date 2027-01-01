extends Node2D
# Cosmetic only. Time, native actions and the actual player target come from the overlay.
const MID:=Vector2(960,432)
const Marks=preload("res://assets/custom/vfx/expedition_effects/filigree.gd")
const SPARK=preload("res://assets/custom/vfx/abyssal_map_nova/textures/spark.png")
const BLUR=preload("res://assets/custom/vfx/abyssal_map_nova/textures/soft_light.png")
var dark:=false
var layers:=[]
var face:=ShaderMaterial.new()
var aurora:=ShaderMaterial.new()
var margins:=ShaderMaterial.new()
var card:Sprite2D
var shade:ColorRect
var black:=false
var labels:Array[Label]=[]
var anchors:Array[Vector2]=[]
var actions:Array[Button]=[]

func sheet(mat:ShaderMaterial,shader:Shader):
    mat.shader=shader
    var plate:=ColorRect.new()
    plate.material=mat
    plate.size=Vector2(1920,1080)
    plate.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(plate)

func canvas(layer:int):
    var ink=Marks.new()
    ink.layer=layer
    ink.dark=dark
    ink.spark=SPARK
    ink.blur=BLUR
    ink.position=MID
    add_child(ink)
    layers.append(ink)

func setup(portrait:Control,background:ColorRect,afflicted:bool):
    shade=background
    black=shade.color==Color.BLACK
    dark=afflicted
    for node in get_parent().get_children():
        if node is Label:
            labels.append(node)
            anchors.append(node.position)
        elif node is Button:
            actions.append(node)
    # The game's own portrait renderer draws the complete transparent card once.
    # Rotate its texture as one surface so neither title nor crop changes in flight.
    var vp:=SubViewport.new()
    vp.size=Vector2i(760,1064)
    vp.transparent_bg=true
    vp.disable_3d=true
    vp.gui_disable_input=true
    vp.render_target_update_mode=SubViewport.UPDATE_ONCE
    add_child(vp)
    portrait.size=vp.size
    vp.add_child(portrait)
    # Only a live receipt needs a sprite. Warm-up can free this scene before setup.
    card=Sprite2D.new()
    card.texture=vp.get_texture()
    sheet(aurora,preload("res://assets/custom/vfx/expedition_effects/radiance.gdshader"))
    if dark:canvas(0)
    canvas(1)
    face.shader=preload("res://assets/custom/vfx/expedition_effects/face.gdshader")
    card.material=face
    add_child(card)
    canvas(2)
    sheet(margins,preload("res://assets/custom/vfx/expedition_effects/margins.gdshader"))
    aurora.set_shader_parameter("dark",dark)
    face.set_shader_parameter("dark",dark)

func bell(x:float)->float:return exp(-x*x)

func paint(t:float,angle:float,e:float,target:Vector2):
    var dest:=target-MID
    var h:=t-.90
    var accept:=smoothstep(.0,.425,e)
    var fade:=1.-smoothstep(.0,.287,e)
    var awake:=smoothstep(-.018,.243,t)
    var hit:=bell(h*10.)
    var shake:=(12. if dark else 4.)*sin(h*117.)*exp(-maxf(0.,h)*14.) if h>.0 else .0
    if dark:
        shake+=6.*(bell((h-.332)*31.)-bell((h-.462)*31.)+.65*bell((h-.59)*31.))
    if not black:
        shade.modulate.a=awake*fade
    for sheet_material in [aurora,margins]:
        sheet_material.set_shader_parameter("time_s",t)
        sheet_material.set_shader_parameter("life",fade)
    var a:=clampf(t/.9,0.,1.)
    var settle:=1.+.139*hit-.032*bell((h-.17)*12.)
    var lift:=sin(h*2.39)*4.*smoothstep(.30,.73,h)
    var grow:=(1.-pow(1.-a,3.))*(.62+.38*smoothstep(.18,.95,t))
    var zoom:=grow*settle
    var xy:=Vector2(shake,(-131. if dark else 145.)*(1.-smoothstep(.0,.88,t))+lift+shake*.45)
    if not dark:
        xy+=dest*accept+Vector2(0.,-224.*sin(accept*PI))
        zoom*=1.+.069*bell((e-.041)*35.)-.967*pow(accept,.67)
    face.set_shader_parameter("side",sin(angle))
    face.set_shader_parameter("time_s",t)
    face.set_shader_parameter("lit",1.-smoothstep(.78,.97,t))
    face.set_shader_parameter("pick",.96*smoothstep(.024,.32,e) if not dark else 0.)
    card.visible=t>.001
    card.position=MID+xy
    card.scale=Vector2(maxf(.012,absf(cos(angle))),1.)*maxf(.001,zoom*.5)
    card.rotation=(.17 if dark else -.17)*(1.-a)+.022*sin(angle)+(.0 if dark else .31*sin(accept*PI))
    card.modulate.a=fade if dark else 1.-smoothstep(.358,.437,e)
    for fx in layers:
        fx.t=t
        fx.exit_age=e
        fx.tip=dest
        fx.position=MID+Vector2(shake*.37,0.)
        fx.cardxy=xy
        fx.modulate.a=(fade if dark or fx.layer!=2 else 1.-smoothstep(.67,.92,e))*awake
        fx.queue_redraw()
    var text_life:=1.-smoothstep(.0,.158,e)
    for j in labels.size():
        var show_line:=smoothstep(.08,.47,t) if j==0 else smoothstep(.028,.196,h) if j==1 else smoothstep(.015,.243,h)
        labels[j].modulate.a=show_line*text_life
        labels[j].position=anchors[j]+Vector2(0.,(-17. if j==0 else 14.)*(1.-show_line))
    for button in actions:
        button.modulate.a=smoothstep(.684,.9,t)*text_life
