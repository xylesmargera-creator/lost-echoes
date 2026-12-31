extends Node2D
# Tracks the loaded near glove, including the crossover at release.
const CORE=Color("230519")
const SCARLET=Color("f30b36")
const HOT=Color("ffc1a8")
var clock=0.
var level=0.
var burst=0.
var source=Vector2.ZERO
var hand=Vector2.ZERO
var draw_in=0.
func h(j):return fposmod(sin(53.22*j+32.76)*1452.98,1.)
func render(palm,glove,elapsed,strength,pull,hit):
    hand=palm
    position=glove
    clock=elapsed
    level=strength
    burst=hit
    draw_in=pull
    visible=level>.01 or burst>.01
    if visible:queue_redraw()

func _draw():
    var phase=int(clock*17.)
    var c=level
    var intensity=clampf(c,0.,1.)
    var rad=12.+10.*c+7.*burst
    # Short arcs leave the wrist, forearm and clenched glove visible.
    for j in 8:
        var a=TAU*j/8.+clock*(1.9+.43*h(j+1))
        var line=PackedVector2Array()
        for k in 8:
            var u=k/7.
            var b=a+.88*u
            var r=rad*(.66+.86*h(phase+j*113))*(.82+.41*h(j*32+phase*81+k))
            line.append(Vector2.from_angle(b)*r)
        draw_polyline(line,Color(CORE,.89*intensity),3.7,true)
        draw_polyline(line,Color(SCARLET,intensity),1.85,true)
        if j%3==0:draw_polyline(line,Color(HOT,intensity),.76,true)
    for j in 27:
        var life=fposmod(clock*(.77+.68*h(j))+h(j*311),1.)
        var unit=Vector2.from_angle(TAU*h(j+31)+life*1.1)
        var r=rad*(.78+2.7*pow(1.-life,2.))
        var v=unit*r
        var strength=sin(life*PI)*intensity
        draw_line(v,v+unit.rotated(-.6)*strength*9.,Color(SCARLET,strength),1.4,true)
        draw_circle(v,.82,Color(HOT,strength))
    if draw_in>.02:
        var axis=hand-source
        var dir=axis.normalized()
        for j in 46:
            var u=fposmod(clock*1.18+h(43*j),1.)
            var y=(h(j*37)-.5)*(.16+.48*sin(u*PI))*axis.length()
            var pos=source+axis*u+dir.orthogonal()*y-position
            var color=Color(SCARLET if j%5 else HOT,draw_in*sin(PI*u)*.73)
            draw_line(pos,pos+dir.rotated(-.0029*y)*(.25+h(j))*51.,color,1.45,true)
    if burst>.005:
        # A tilted pressure front travelling out through the far side of the
        # player. Keep the knuckles, forearm and both faces legible.
        var u=1.-burst
        for j in 17:
            var a=PI+(h(j+41)-.5)*2.12
            var dir=Vector2.from_angle(a)
            var v=dir*(12.+u*(48.+93.*h(11*j)))
            var tip=v+dir*(15.+h(j*4)*98.)*sqrt(burst)
            var width=dir.orthogonal()*(.63+1.9*h(35*j))*burst
            if width.length()>.12:
                draw_colored_polygon(PackedVector2Array([v-width,v+width,tip]),Color(SCARLET,.89*burst))
                draw_line(v,lerp(v,tip,.61),Color(HOT,burst),1.2*burst,true)
        for k in 3:
            var trace=PackedVector2Array()
            var tints=PackedColorArray()
            var span=32.+(68.+24.*k)*u
            for j in 49:
                var b=j/48.
                var angle=(b-.5)*(3.48-.42*k)
                trace.append(Vector2(-.52*cos(angle),sin(angle))*span+Vector2(-14.*u,0.))
                tints.append(Color(HOT if k==0 else SCARLET,sin(PI*b)*sqrt(burst)*.86))
            draw_polyline_colors(trace,tints,(2.5+.54*k)*sqrt(burst),true)
        draw_circle(Vector2.ZERO,24.*burst,Color(SCARLET,.36*burst))
        draw_circle(Vector2.ZERO,11.*burst,Color(HOT,.83*burst))
