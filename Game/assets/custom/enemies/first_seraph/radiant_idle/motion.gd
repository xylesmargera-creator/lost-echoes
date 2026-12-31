extends RefCounted
const STEPS=1440
var table=[]
var seam=0.
func _init():
    var x=Vector4.ZERO
    var v=x
    var finish_x=x
    var finish_v=v
    var dt=1./120.
    for i in range(-STEPS*5,STEPS):
        var u=TAU*posmod(i,STEPS)/STEPS
        var swing=4.*u+.19*sin(2.*u)
        var wind=19.*sin(swing-.96)+6.*cos(u*2.)+6.*sin(u)
        if i==0:
            finish_x=x
            finish_v=v
        if i>=0:table.append(x)
        var next=x
        for j in range(4):
            var omega=14.-j*1.22
            var target=wind if j==0 else x[j-1]+wind*.16
            var acceleration=omega*omega*(target-x[j])-1.47*omega*v[j]
            v[j]+=acceleration*dt
            next[j]+=v[j]*dt
        x=next
    seam=max((x-finish_x).length(),(v-finish_v).length())
func key(t):
    var u=t*TAU/12.
    var p=4.*u+.19*sin(u*2.)
    var swell=.91+.09*cos(u)
    var swing=sin(p-.82)
    var pressure=pow(max(0.,cos(p)),4.)
    var breath=.91*sin(u*3.-.43)+.09*sin(u*6.-.3)
    var lift=-30.*swell*swing-3.4*sin(2.*p-1.6)+6.*cos(u*2.)
    var hand=.015*sin(u*3.-1.07)+.007*sin(p-1.39)+.012*pow(max(0.,cos(u-2.15)),8.)
    var turn=.016*sin(u*2.-.67)+.009*sin(3.*u-.5)+.003*sin(p-.6)
    return {"phase":u,"sec":t,"breath":breath,"power":pressure,"hover":lift,"nod":turn,"wind":sin(p-1.5),"wrist":hand,"cloth":table[roundi(t*120.)%STEPS],"shoulder":Vector2(-1.85*breath+1.6*sin(u),-3.1*breath)}
func wing(t,piece):
    var j=piece%3
    var u=t*TAU/12.
    var side=-1. if piece<3 else 1.
    var phi=4.*u+.19*sin(u*2.)-.245*j+.052*side
    var s=phi+.205*sin(phi+.84)
    var swelling=.91+.09*cos(u)+.03*sin(u*2.+side)
    var stroke=sin(s)*swelling
    var ride=[.271,.298,.212][j]*stroke
    var bend=.15*(sin(s-.89)-stroke)*swelling
    var flicker=13.*sin(2.*s-2.0)+9.*cos(s+.62)
    var yaw=.145+.21*(1.+cos(s-.24))+.015*side
    var outer=.084*cos(s-.97)
    return [Vector3(ride,bend,flicker),Vector4(yaw,outer,.049*sin(s-.7),0)]
