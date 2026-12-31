extends RefCounted

# All distances are in the approved sprite's 1037 x 1516 coordinate system.
const HZ=120
const CYCLE=12*HZ
const DT=1.0/HZ
const CHANNELS=["bobX","lockX","bobY","lockY","sashX","sashY","stance","ribs","chin","trims"]

static func phrase(t:float,a:float,b:float,c:float,d:float)->float:
    return smoothstep(a,b,t)*(1.0-smoothstep(c,d,t))

static func pulse(t:float,at:float,width:float)->float:
    var phase=(fposmod(t-at+6.0,12.0)-6.0)/width
    return exp(-0.5*phase*phase)

# A slow inhale, one deliberate challenge, a pause and a light reseating of the frames.
static func breathe(t:float)->float:
    var u=TAU*t/12.0
    var a=3.0*u+0.29*sin(u-0.18)
    return sin(a+0.29*sin(a))*(0.91+0.09*sin(2.0*u-1.3))

static func keys(t:float)->Array:
    var u=t*TAU/12.0
    var b=breathe(t)
    var follow=breathe(t-0.145)
    var offer=phrase(t,2.1,3.54,5.63,7.1)
    var set_down=pulse(t,2.58,0.27)+0.62*pulse(t,6.51,0.22)
    var tip=pulse(t,1.25,0.28)+pulse(t,6.93,0.25)
    var weight=0.76*sin(u+0.63)+0.21*sin(2.0*u-1.6)-1.04*offer
    var hip=Vector2(18.6*weight,4.6+3.1*sin(2.0*u-1.23)-2.5*b+3.7*set_down)
    var roll=1.6*weight-0.39*follow
    var lean=-0.96*weight+0.64*b-2.85*offer+0.63*set_down
    var lift=Vector2(1.2*follow,-8.6*b-3.1*offer+1.6*tip)
    var nod=5.8*phrase(t,2.68,3.81,5.23,6.38)+1.16*follow-2.55*tip-1.5*pulse(t,9.3,0.39)-1.13*pulse(t,4.96,0.2)
    var shoulder=0.68*sin(3*u-0.84)-0.58*weight-0.62*offer
    var waist=Vector2(443,551)
    var neck=Vector2(471,254)
    var yaw=deg_to_rad(lean+nod)
    var head=hip+lift+(neck-waist).rotated(deg_to_rad(lean))-(neck-waist)+Vector2(0.9*follow,-2.0*follow)
    var root_delta=head+(Vector2(545,78)-neck).rotated(yaw)-(Vector2(545,78)-neck)
    var ear_delta=head+(Vector2(503,175)-neck).rotated(yaw)-(Vector2(503,175)-neck)
    var train_delta=hip+lift+Vector2(-56,-206).rotated(deg_to_rad(lean))-Vector2(-56,-206)
    return [Vector4(hip.x,hip.y,roll,lean),Vector4(lift.x,lift.y,lean+nod,shoulder),Vector4(head.x,head.y,b,weight),root_delta,train_delta,ear_delta]

static func accel(sheet:Array,i:int,k:int)->Vector2:
    # Symmetric difference over 50 ms either side. Suppress subpixel rounding noise.
    return ((sheet[(i+6)%CYCLE][k]-sheet[i][k])+(sheet[(i+CYCLE-6)%CYCLE][k]-sheet[i][k]))*400.0

static func cache() -> Array:
    var sheet=[]
    for i in CYCLE:sheet.append(keys(i*DT))
    var result=[]
    var pos=PackedVector2Array()
    var vel=PackedVector2Array()
    pos.resize(14)
    vel.resize(14)
    var residual=0.0
    for lap in 7:
        var previous=pos.duplicate()
        var speed=vel.duplicate()
        for i in CYCLE:
            var u=i*TAU/CYCLE
            var tie_acc=accel(sheet,i,3).limit_length(620.0)
            var belt_acc=accel(sheet,i,4).limit_length(420.0)
            var ear_acc=accel(sheet,i,5).limit_length(450.0)
            # Bob, sidelock and coat chains have distinct inertia, drag and wind.
            for chain in 3:
                var fabric=chain==2
                var root_acc=belt_acc if fabric else (tie_acc if chain==0 else ear_acc)
                var parent=Vector2.ZERO
                for j in 4:
                    var idx=4*chain+j
                    var w=[19.0,16.0,15.0][chain]-j*[1.65,1.5,1.32][chain]
                    var zeta=[0.78,0.71,0.85][chain]
                    var phase=0.31*chain+0.18*j
                    var wind=Vector2(2.85*sin(3*u-phase)+1.1*sin(5*u-phase-0.5), 4.1*sin(4*u-1.15-phase)+1.4*sin(7*u-phase))
                    if chain==1:
                        wind=Vector2(1.8*sin(3*u-phase)+0.8*sin(5*u-phase),0.53*sin(4*u-phase))
                    if fabric:
                        wind=Vector2(3.75*sin(2*u-0.33-phase)+2.6*sin(5*u-phase),-2.0*sin(2*u-0.12-phase)+2.4*sin(3*u-phase))
                    var acc=w*w*(parent+wind-pos[idx])-2.0*w*zeta*vel[idx]-root_acc*(0.68+0.11*j)
                    vel[idx]+=acc*DT
                    pos[idx]+=vel[idx]*DT
                    parent=pos[idx]
            # Shorter lock lags the cheek. The zipper lags the hem.
            var target=Vector2(-0.77*sheet[i][1].z+0.85*sin(5*u),3.7*sin(4*u-0.5)+1.6*sin(7*u))
            var force=Vector2(ear_acc.x*1.35,-ear_acc.x)
            var acc=176.0*(target-pos[12])-14.8*vel[12]+force
            vel[12]+=DT*acc
            pos[12]+=DT*vel[12]
            var drape=Vector2(1.8*sin(3*u-1.1),1.2*sin(4*u-2.4))
            vel[13]+=DT*(141.0*(drape-pos[13])-13.0*vel[13]-0.83*belt_acc)
            pos[13]+=DT*vel[13]
            if lap==6:
                var row=[]
                for axis in 2:
                    for part in [0,4]:
                        row.append(Vector4(pos[part][axis],pos[part+1][axis],pos[part+2][axis],pos[part+3][axis]))
                for axis in 2:row.append(Vector4(pos[8][axis],pos[9][axis],pos[10][axis],pos[11][axis]))
                row.append_array(sheet[i].slice(0,3))
                row.append(Vector4(pos[12].x,pos[12].y,pos[13].x,pos[13].y))
                result.append(row)
        residual=0.0
        for j in 14:
            residual=maxf(residual,maxf(pos[j].distance_to(previous[j]),vel[j].distance_to(speed[j])))
    print("CYCLE_RESIDUAL ",residual)
    assert(residual<0.005)
    return result

static func sample(seq:Array,time:float) -> Array:
    var u=fposmod(time*HZ,CYCLE)
    var j=floori(u)
    var idx=(j+1)%CYCLE
    var row=[]
    for k in CHANNELS.size():
        row.append(seq[j][k].lerp(seq[idx][k],u-j))
    return row
