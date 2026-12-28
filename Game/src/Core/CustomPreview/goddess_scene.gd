extends Control

# Narrative is drawn in the scene's fitting canvas, beneath the native title and controls.
const STORY=preload("res://fonts/spectral_bold.ttf")
const INK=preload("res://fonts/kreon_bold.ttf")
const DEEP=Color("050212")
const PEARL=Color("fff3e5")
const LILAC=Color("e5c4ff")
var mode="arrival"
var lines=[]
var elapsed=0.
var age=0.
var shade=0.
var glow
var outcome_text=""

func _ready():
    size=Vector2(1920,1080)
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    var g=Gradient.new()
    g.offsets=PackedFloat32Array([0,.27,.54,.79,1])
    g.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.76),Color(1,1,1,.37),Color(1,1,1,.087),Color.TRANSPARENT])
    glow=GradientTexture2D.new()
    glow.gradient=g
    glow.width=384
    glow.height=384
    glow.fill=GradientTexture2D.FILL_RADIAL
    glow.fill_from=Vector2(.5,.5)
    glow.fill_to=Vector2(1,.5)

func phase(key):
    mode=key
    age=0.
    outcome_text=""
    queue_redraw()

func verse(first,second,cost):
    lines=[first,second,cost]

func notice(message):
    outcome_text=message

func _process(dt):
    if not is_visible_in_tree() or mode=="cards":return
    age+=dt
    elapsed+=dt
    shade=move_toward(shade,1. if mode in ["lore","payment"] else .62 if mode=="choices" else .28 if mode=="result" else 0.,dt*1.35)
    queue_redraw()

func light(where,w,h,col,op):
    draw_texture_rect(glow,Rect2(where-Vector2(w,h)*.5,Vector2(w,h)),false,Color(col,op))

func write(s,y,font,n,col,fade,limit=1670):
    if fade<=.001 or s.is_empty():return
    var length=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
    if length>limit:
        n=int(n*limit/length)
        length=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
    var origin=Vector2(roundf(960.-length*.5),roundf(y+(font.get_ascent(n)-font.get_descent(n))*.5+14.*(1.-fade)))
    draw_string_outline(font,origin+Vector2(0,4),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,15,Color(DEEP,.5*fade))
    draw_string_outline(font,origin,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,6,Color(DEEP,.92*fade))
    draw_string(font,origin,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,Color(col,fade))

func ornament(y,w,fade,c):
    for i in [-1,1]:
        var start=Vector2(960,y)
        var tip=start+Vector2(i*w*fade,0)
        var ink=Color(c,.85*fade)
        draw_line(start+Vector2(i*21,0),tip,ink,1.4,true)
        draw_colored_polygon(PackedVector2Array([start+Vector2(i*15,0),start+Vector2(0,-8),start+Vector2(0,8)]),ink)
        draw_colored_polygon(PackedVector2Array([tip-Vector2(i*55,0),tip+Vector2(0,-4),tip+Vector2(i*23,0),tip+Vector2(0,4)]),ink)
    light(Vector2(960,y),226,32,c,.5*fade)

func _draw():
    if mode=="cards":return
    # Soft falloff behind the text keeps the upper silhouette and moon intact.
    var gradient=PackedVector2Array()
    var colors=PackedColorArray()
    for i in 2:
        for j in 17:
            var u=(j if i==0 else 16-j)/16.
            gradient.append(Vector2(1920*i,1080*u))
            var density=.04+.29*smoothstep(.45,1.,u)+shade*(.12+.55*smoothstep(.22,.62,u))
            colors.append(Color(DEEP,minf(.96,density)))
    draw_polygon(gradient,colors)
    if mode=="lore":
        light(Vector2(960,705),2350,710,DEEP,.87*shade)
        light(Vector2(960,731),1840,556,Color("51086f"),.23*shade)
    elif mode=="payment":
        light(Vector2(960,674),2140,730,DEEP,.95*shade)
        light(Vector2(753,686),850,316,Color("600986"),.32*shade)
    elif mode=="choices":
        light(Vector2(960,745),2600,910,DEEP,.95*shade)
    elif mode=="result":
        light(Vector2(960,895),1960,420,DEEP,.94*smoothstep(0.,.6,age))
    # Slow wisps near the stones and edge-only drift, with a bright surge on contact.
    var power=.24+.39*shade
    if mode=="lore" or mode=="choices":power+=.28*(1.-smoothstep(.15,.83,age))
    for side in [-1,1]:
        var foot=Vector2(960+side*864,913)
        light(foot,1120,420,Color("6921ca"),.64*power)
        for k in 3:
            var pts=PackedVector2Array()
            var tints=PackedColorArray()
            for j in 49:
                var u=j/48.
                var angle=7.*u+elapsed*(.56+.07*k)+k*1.45+side*2.
                pts.append(foot+Vector2(side*(-490.+u*802.),83.-264.*u+40.*sin(angle)+42.*k))
                tints.append(Color("c07aff",maxf(0.,sin(u*PI)*power*.65)))
            draw_polyline_colors(pts,tints,2.+k*1.6,true)
    for i in 69:
        var u=fposmod(i*.385+elapsed*(.052+.009*(i%5)),1.)
        var x=960.+(-1 if i%2 else 1)*(282.+fposmod(i*193.,713.))+32.*sin(u*5.+i)
        var p=Vector2(x,1080.-u*(422.+fposmod(349.*i,568.)))
        var f=maxf(0.,sin(PI*u))*power
        var dir=Vector2.from_angle(1.47+.62*sin(i+elapsed*.8))
        light(p,34,32,Color("b458ff"),f)
        draw_line(p-dir*(3+i%6),p+dir*(2+i%4),Color(LILAC,f*1.32),1.+i%3,true)
    if mode=="lore" and lines.size()==3:
        ornament(554,316,smoothstep(.06,.68,age),LILAC)
        write(lines[0],621,STORY,43,PEARL,smoothstep(.07,.67,age))
        write(lines[1],687,STORY,42,LILAC,smoothstep(.43,1.05,age))
        var f=smoothstep(.72,1.20,age)
        var red=Color("ff9cbe")
        light(Vector2(960,799),720,116,Color("a61653"),.27*f)
        write(lines[2],796,INK,34,red,f)
        for i in [-1,1]:
            var p=Vector2(960+i*273,796)
            draw_colored_polygon(PackedVector2Array([p+Vector2(0,-10),p+Vector2(6,0),p+Vector2(0,10),p-Vector2(6,0)]),Color(red,f))
    elif mode=="payment":
        var f=smoothstep(.22,.62,age)*(1.-smoothstep(1.88,2.18,age))
        ornament(767,172,f,LILAC)
        write(outcome_text,832,STORY,48,Color("ebbeff"),f)
    elif mode=="choices":
        write("Choose a gift",628,INK,50,PEARL,smoothstep(0.,.42,age))
        ornament(674,208,smoothstep(.01,.50,age),LILAC)
        write(outcome_text,995,INK,32,Color("ffb3cf"),1.)
    elif mode=="result":
        var f=smoothstep(.24,.74,age)
        ornament(866,179,f,LILAC)
        write(outcome_text,924,STORY,40,PEARL,f,1060)
