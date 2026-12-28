extends Node2D
# Bind coordinates are pixels on the original v3 combat distance glass.
const ROOT := "res://assets/custom/environments/"
const FX := "res://shaders/custom/fractured_menu_"
const FOCUS := Vector2(1382,487)
const FRAME := Vector2(1920,1080)
const DEPTH := 1330.
const TRACES := [
 [3,67, 55,3, 104,1, 150,30, 240,85, 370,148, 561,252, 681,318, 883,444, 591,402, 441,385, 246,357, 151,282, 74,229],
 [966,1, 1351,1, 1487,116, 1539,163, 1614,238, 1669,307, 1670,361, 1489,314, 1269,267, 1212,242, 1060,167],
 [40,424, 168,412, 276,401, 469,472, 621,527, 716,558, 896,770, 702,749, 633,756, 430,706, 377,695, 220,606, 75,495],
 [1143,605,1187,574,1224,550,1279,513,1326,484,1381,457,1442,431,1542,398,1581,414,1604,440,1634,466,1589,554,1520,611,1432,679,1332,651,1276,637],
 [103,782,163,675,293,689,423,727,552,782,529,888,457,908,366,879,286,848,208,809],
 [594,138,687,138,716,141,763,152,809,169,926,283,850,267,823,259,770,245,715,232,680,223,648,214,623,202,604,181],
 [824,280,862,295,900,309,944,327,982,342,1019,352,1067,363,1094,375,1042,373,1012,364,981,373,900,386,839,377,790,363,807,319],
 [756,541,826,489,884,456,946,435,1078,462,1036,494,966,540,877,542],
 [826,618,960,544,1070,505,1150,495,1210,495,1063,645,944,618,902,601],
 [888,624,943,656,1029,686,1092,716,1159,751,1025,747,955,738,922,701],
 [598,445,673,433,720,454,767,477,767,533,713,511,650,478],
 [851,158,898,166,922,175,967,205,1030,254,1058,284,983,274,906,254,888,246],
 [549,23,591,56,599,94,582,136,542,148,551,96],
 [810,774,922,801,1010,822,1030,891,967,853,941,907,882,850],
 [1000,915,1190,808,1350,758,1480,728,1378,840,1270,858],
 [176,4,247,2,362,13,436,35,497,124,578,259,398,164,293,112],
 [278,661,415,708,579,764,696,816,619,790,493,750],
 [1110,222, 1135,239, 1062,255, 1087,239],
 [1281,441,1320,383,1358,352,1357,391,1336,417,1304,432],
 [809,570,820,545,817,618,805,594],
 # Raw reflected scenery inserts. Keep the important landmarks in the widest facet.
 [91,92, 586,56, 1031,293, 1341,576, 736,682, 278,558, 125,451],
 [88,625, 423,194, 754,114, 1314,91, 1570,214, 1241,394, 644,573],
 [248,467, 729,219, 1363,87, 1558,134, 1330,529, 574,631],
]
const WORLDS := [
    preload(ROOT+"fractured/echelon_fractured.png"),
    preload(ROOT+"fractured/ashen_foundry_fractured.png"),
    preload(ROOT+"fractured/golden_sanctuary_fractured.png")
]
var media: Array[Texture2D]=[]
var paint: Texture2D
var far_mat: ShaderMaterial
var shader: Shader
var sheets: Array[Dictionary]=[]
var motes: Array[Dictionary]=[]
var rng := RandomNumberGenerator.new()
var time := 0.
var air: Node2D
var front: Node2D

func layer(s:Shader,tex:Texture2D):
    var rect:=TextureRect.new()
    rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
    rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    rect.size=FRAME
    rect.texture=tex
    rect.material=ShaderMaterial.new()
    rect.material.shader=s
    add_child(rect)
    return rect.material

func build():
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    rng.seed=427201
    paint=preload(ROOT+"fractured_mirror/fractured_mirror_distance_v3.png")
    media.append(paint)
    for w in WORLDS:
        media.append(w)
    far_mat=layer(preload(FX+"depth.gdshader"),preload(ROOT+"fractured_mirror/fractured_mirror_void_plate.png"))
    far_mat.set_shader_parameter("distance_art",paint)
    shader=preload(FX+"facet.gdshader")
    air=Node2D.new()
    add_child(air)
    air.draw.connect(flakes.bind(air,false))
    for k in 225:
        var r:=rng.randf_range(42.,1160.)
        var rad:=rng.randf()*TAU
        motes.append({"pos":FOCUS+Vector2.from_angle(rad)*r,"r":r,"angle":rad,"seed":rng.randf()*TAU,"s":rng.randf_range(1.,9.)*(.25+.0013*r),"foreground":k>180})
    # Slivers in the receding tunnel follow a loose spiral. The near
    # reflections use separate hand-set positions to preserve the menu lane.
    for k in 59:
        var a:=k*2.39996+rng.randf_range(-.29,.29)
        var r:=95.+k*8.9
        var here:=FOCUS+Vector2.from_angle(a)*r*Vector2(1.46,1.)
        var id:=rng.randi_range(5,19)
        var dif:=Vector2(TRACES[id][0]-TRACES[id][4],TRACES[id][1]-TRACES[id][5])
        var orient:=a-dif.angle()+rng.randf_range(-.42,.42)
        add_piece(id,here.x,here.y,(.105+r*.00085)*rng.randf_range(.62,1.1),orient,rng.randf_range(.39,.92),.04,0)
    # Rear arc, red slashes and upper rim.
    add_piece(13,1162,51,.93,-.26,.77,.0,1)
    add_piece(15,885,32,.90,-.28,1.05,.05,1)
    add_piece(12,1393,135,1.31,.20,1.22,.08,1)
    add_piece(5,1162,451,.77,-.06,1.28,.0,1)
    add_piece(11,1549,354,.80,-1.13,1.0,.0,1)
    add_piece(7,942,503,.82,.08,.91,.2,1)
    add_piece(8,1329,704,.78,-.34,1.16,.22,1)
    add_piece(6,1150,594,.74,-.55,1.2,.0,1)
    add_piece(14,1503,826,.96,.08,1.32,.06,1)
    add_piece(9,1137,900,1.14,.0,1.1,.04,1)
    add_piece(10,764,541,.93,-.17,.92,.07,1)
    add_piece(22,1839,840,.26,-.18,.79,.03,1)
    add_piece(21,734,909,.30,.21,.81,.09,1)
    add_piece(18,1567,482,1.34,.3,1.17,.05,1)
    add_piece(4,993,1037,1.35,.04,1.2,.0,2)
    add_piece(20,1466,977,.39,-.27,.85,.19,2)
    add_piece(3,1720,574,1.08,-.08,1.31,.0,2)
    add_piece(1,1729,149,1.19,-.09,1.20,.0,2)
    add_piece(2,955,722,.952,-.145,1.24,.0,2)
    add_piece(0,1095,241,.856,.033,1.50,.17,2)
    # Near black crystal crossing the edges of the camera.
    add_piece(15,514,1026,1.39,.15,.68,.13,3)
    add_piece(16,554,-18,.92,.17,1.25,.04,3)
    add_piece(13,1822,1052,2.25,-.99,.85,.07,3)
    add_piece(16,1937,886,1.41,-.66,.87,.0,3)
    front=Node2D.new()
    add_child(front)
    front.draw.connect(flakes.bind(front,true))
    layer(preload(FX+"shade.gdshader"),paint)

func add_piece(id:int,x:float,y:float,s:float,angle:float,gain:float,warm:float,tier:int):
    var trace=TRACES[id]
    var uv:=PackedVector2Array()
    for j in range(0,trace.size(),2):
        uv.append(Vector2(trace[j],trace[j+1]))
    var box:=Rect2(uv[0],Vector2.ZERO)
    for v in uv: box=box.expand(v)
    var center:=box.get_center()
    var raw:=id>=20
    var shell:=Polygon2D.new()
    shell.color=Color("0c0d1855")
    shell.antialiased=true
    add_child(shell)
    var pane:=Polygon2D.new()
    pane.uv=uv
    pane.texture=media[id-19 if raw else 0]
    pane.antialiased=true
    var mat:=ShaderMaterial.new()
    mat.shader=shader
    pane.material=mat
    add_child(pane)
    var edges:=uv.duplicate()
    edges.resize(16)
    mat.set_shader_parameter("tex",pane.texture.get_size())
    mat.set_shader_parameter("pivot",center)
    mat.set_shader_parameter("border",edges)
    mat.set_shader_parameter("count",uv.size())
    mat.set_shader_parameter("power",gain)
    mat.set_shader_parameter("raw",float(raw))
    mat.set_shader_parameter("red",warm)
    mat.set_shader_parameter("amount",.70 if tier==0 else 1.)
    var seed:=rng.randf()*TAU
    mat.set_shader_parameter("phase",seed)
    sheets.append({"id":id,"uv":uv,"c":center,"rest":Vector2(x,y),"s":s,"angle":angle,"mat":mat,"pane":pane,"shell":shell,"tier":tier,"phase":seed,"tilt":rng.randf_range(-.21,.21),"width":s*box.size.x,"edge":rng.randi_range(0,uv.size()-1)})

func pose(sec:float):
    time=TAU*fposmod(sec,12.)/12.
    var recoil:=pow(clampf((-sec-0.16)*.76,0.,1.),3.)
    far_mat.set_shader_parameter("angle",time)
    far_mat.set_shader_parameter("recoil",recoil)
    for it in sheets:
        var seed:float=it.phase
        var tier:int=it.tier
        var p:=time+seed
        var rad:Vector2=it.rest-FOCUS
        var d:=rad.normalized()
        var tumble:float=[.66,.35,.235,.28][tier]
        var motion:float=[14.,28.,35.,51.][tier]
        var drift:=(Vector2(cos(p+.33)*.68,sin(p))+.28*Vector2(cos(2.*p-seed),sin(2.*p+seed)))*motion
        var lift:float=1.+.055*cos(p+.89)-recoil*(.11+.045*tier)
        var pos:Vector2=FOCUS+rad*(1.-recoil*.112)+drift+d*motion*.4*sin(p+.7)
        var yaw:float=it.tilt+tumble*sin(p+.46)+.063*cos(2.*p)+.29*recoil*d.x
        var pitch:float=tumble*.82*cos(p+seed)+.23*recoil*d.y
        var turn:float=it.angle+tumble*.34*sin(p-.58)+.17*recoil
        var rot:=Basis(Vector3.BACK,turn)*Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)
        var span:float=it.s*lift
        var pts:=PackedVector2Array()
        for v in it.uv:
            var u:Vector2=(v-it.c)*span
            var xyz:=rot*Vector3(u.x,u.y,0.)
            pts.append(pos+Vector2(xyz.x,xyz.y)/(1.-xyz.z/DEPTH))
        var shift:=Vector2(1.1+sin(yaw)*4.,1.4+sin(pitch)*6.)*(.3+tier*.43)
        it.pane.polygon=pts
        it.shell.polygon=pts
        it.shell.position=shift
        var shade:=.5+.5*cos(p+seed)
        it.shell.color=Color(.011+.082*shade,.012+.09*shade,.028+.130*shade,.94)
        it.mat.set_shader_parameter("span",span)
        it.mat.set_shader_parameter("z_slope",Vector2(rot.x.z,rot.y.z)*span/DEPTH)
        it.mat.set_shader_parameter("gaze",Vector2(sin(p+.46),cos(p+seed)))
        it.mat.set_shader_parameter("turn",it.width*.78*sin(p-.4))
        var e:int=it.edge
        var a:Vector2=it.uv[e]
        var b:Vector2=it.uv[(e+1)%it.uv.size()]
        it.mat.set_shader_parameter("lamp",a.lerp(b,.50+.49*cos(2.*p)))
    air.queue_redraw()
    front.queue_redraw()

func flakes(node:Node2D,near:bool):
    for it in motes:
        if it.foreground!=near: continue
        var t:float=time+it.seed
        var size:float=it.s*(1.4 if near else .8)
        var pos:Vector2=it.pos+Vector2(24.*cos(t),36.*sin(t+.3))*(.12+it.r*.0016)
        var a:=Vector2.from_angle(it.angle+.72*cos(t+1.))*size
        var b:=a.orthogonal()*(.13+.21*sin(2.*t))
        var lit:=pow(.5+.5*sin(t*2.+it.seed),9.)
        node.draw_primitive(PackedVector2Array([pos-a,pos+a*.7+b,pos+a*.46-b]),PackedColorArray([Color(.63,.78,1.,.11+.64*lit)]),PackedVector2Array())
