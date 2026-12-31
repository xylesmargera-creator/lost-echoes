extends RefCounted
# In source coordinates. Keep the trailing scarf, both greaves, crown and every
# opening in the robe on the original plate. The rear wing repair fills the gaps.
const BODY=[
 699,170,718,224,724,230,736,196,742,228,756,220,756,233,780,200,776,229,790,241,818,233,800,250,801,264,835,271,802,278,799,289,802,301,828,297,848,296,833,318,845,330,854,333,852,346,864,368,863,377,881,398,894,407,945,452,985,472,1018,485,1048,509,1069,547,1051,534,1031,525,975,518,945,509,889,478,893,502,914,527,950,552,995,579,1048,605,1072,614,1128,625,1166,653,1194,692,1219,737,1219,759,1201,784,1229,806,1227,833,1206,859,1171,883,1131,905,1131,922,1117,885,1099,866,1085,883,1071,907,1062,945,1057,982,1046,946,1050,909,1072,871,1091,859,1048,839,1050,885,1027,929,993,950,965,984,977,933,978,888,973,858,946,840,917,828,903,811,920,855,957,900,963,935,947,908,918,894,872,883,836,852,811,810,808,879,770,837,739,814,738,851,750,885,760,914,749,933,752,952,710,1012,705,974,708,918,682,966,673,932,671,888,673,868,663,868,666,835,658,788,640,743,617,713,599,722,597,750,619,778,640,805,633,855,625,817,604,798,565,788,530,767,519,751,515,716,475,767,498,785,542,797,575,818,590,858,594,924,572,888,546,865,486,836,459,820,439,780,436,753,447,730,506,673,506,627,516,603,544,584,564,573,546,561,519,502,504,461,495,410,470,394,467,386,437,379,407,335,415,337,421,329,439,336,447,350,458,348,454,326,457,315,461,315,467,331,479,343,489,356,495,355,497,363,509,363,532,378,552,372,579,377,584,373,586,370,593,362,600,359,608,356,616,348,620,341,626,339,632,333,639,332,642,329,645,330,656,324,659,327,668,321,684,314,691,312,699,315,694,288,685,277,690,254,690,229,700,252,705,234]
const OPENINGS=[
 [897,596,945,617,981,641,1029,657,1083,670,1124,678,1146,691,1164,729,1162,769,1141,796,1135,815,1114,832,1113,795,1094,761,1040,724,1012,693,987,674,935,663,926,647,893,632],
 [763,441,782,482,794,510,782,499,768,481],
 [470,776,479,753,501,719,517,702,520,749,540,770,510,786]]
# Wing cuts travel through alpha valleys and meet beneath the breastplate.
const CUT_A=[[0,257],[150,260],[265,236],[381,243],[440,263],[504,268],[550,280],[618,301],[670,329],[700,351],[723,363],[749,377],[768,389]]
const CUT_B=[[0,704],[120,671],[175,594],[225,555],[280,537],[321,518],[361,496],[396,478],[459,438],[515,431],[610,443],[652,434],[680,423],[709,402],[734,392],[768,389]]
static func at(line,x):
    for i in range(1,line.size()):
        if line[i][0]>=x:
            var a=line[i-1]
            var b=line[i]
            return lerpf(a[1],b[1],float(x-a[0])/(b[0]-a[0]))
    return line.back()[1]
static func fill(im, data, alpha):
    # Source points are whole pixels. Each non-horizontal edge crosses
    # precisely the half-pixel scanlines between its two doubled Y values.
    var ink = Color(alpha, alpha, alpha, 1.)
    var rows = {}
    for n in range(0, data.size(), 2):
        var x0: int = data[n-2]
        var y0: int = data[n-1]
        var x1: int = data[n]
        var y1: int = data[n+1]
        for line in range(2*mini(y0,y1), 2*maxi(y0,y1)):
            if not rows.has(line): rows[line] = []
            var y: float = (line+.5)/2.
            rows[line].append(roundi(2.*(x0+(y-y0)*(x1-x0)/(y1-y0))))
    for line in rows:
        var span: Array = rows[line]
        span.sort()
        for i in range(0, span.size(), 2):
            im.fill_rect(Rect2i(span[i],line,span[i+1]-span[i],1),ink)
# The raised arm is cut only from first_seraph_idle.png. Seat the shared seam
# below the far pauldron and at the inside edge of the long waist panel.
const ARM_CUT=[373,295,542,294,578,377,584,378,586,374,592,370,601,366,606,365,614,365,611,369,599,378,611,378,624,379,637,375,648,370,643,387,641,411,645,430,648,437,644,453,645,468,638,485,622,507,609,525,592,544,568,564,546,581,518,599,482,620,376,552]
const SLEEVE=[497,397,507,376,512,376,518,378,531,382,541,383,545,377,552,374,558,373,570,375,579,377,586,379,593,378,601,379,625,372,656,361,655,403,661,444,648,485,627,521,569,576,561,575,548,569,534,550,522,516,512,490,507,470,504,450,501,423,498,410]
# The seam closes inside black leather, well beyond the cuff and knuckles.
const GLOVE=[409,340,412,340,419,344,415,335,420,336,419,332,424,332,429,338,432,344,431,335,434,335,439,340,441,348,446,350,448,346,451,350,460,348,462,345,461,337,456,331,454,323,456,315,459,314,463,320,466,327,471,332,474,337,479,341,484,348,486,358,492,357,496,361,504,366,503,371,515,379,520,384,525,392,531,407,534,427,530,431,524,432,514,422,503,412,487,401,479,398,474,397,470,394,470,386,460,383,449,380,438,374,432,368,423,361]
const SILK=[510,376,516,377,532,383,543,384,552,385,561,390,568,403,572,421,574,447,577,469,584,485,596,496,609,498,622,493,638,474,644,468,650,478,637,499,626,511,610,532,592,546,581,533,568,513,558,490,549,462,540,435,534,409,530,395,524,385,516,379]
static func matte(index):
    var im=Image.create(3072,2048,false,Image.FORMAT_L8)
    im.fill(Color.BLACK)
    if index==8:
        fill(im,SLEEVE,1.)
    elif index==9:
        fill(im,GLOVE,1.)
    elif index==11:
        fill(im,SILK,1.)
    else:
        fill(im,BODY,1.)
        for hole in OPENINGS:fill(im,hole,0.)
        fill(im,ARM_CUT,0.)
    im.resize(1536,1024,Image.INTERPOLATE_BILINEAR)
    im.generate_mipmaps()
    return ImageTexture.create_from_image(im)
static func grid(part):
    var wing=part<6
    # Rigid sun and gauntlet need only two triangles each.
    var steps=1 if part in [7,9] else 176 if part==6 else 76
    var u=144 if wing else steps
    var v=75 if wing else steps
    var verts=PackedVector2Array()
    var uv=PackedVector2Array()
    var indices=PackedInt32Array()
    indices.resize(u*v*6)
    for i in range(u+1):
        var x=float(i)/u
        var px=lerpf(0.,767.94,x)
        var a=at(CUT_A,px)
        var b=at(CUT_B,px)
        var borders=[0.,a,b,1024.]
        for j in range(v+1):
            var y=float(j)/v
            var point=Vector2(385.+x*863.,151.+y*873.)
            if wing:point=Vector2(px if part<3 else 1536.-px,lerpf(borders[part%3],borders[part%3+1],y))
            elif part==7:point=Vector2(616.+x*339.,y*228.)
            elif part==8 or part==11:point=Vector2(438.+x*247.,329.+y*361.)
            elif part==9:point=Vector2(397.+150.*x,302.+140.*y)
            verts.append(point)
            var clearance=min(y,1.-y)*(borders[part%3+1]-borders[part%3])
            # Bind position supplies the texture UV. Keep vertex color free for combat tint.
            uv.append(Vector2(clampf(clearance/60.,0.,1.),0.))
            if i<u and j<v:
                var z=i*(v+1)+j
                var at_index=(i*v+j)*6
                indices[at_index]=z
                indices[at_index+1]=z+1
                indices[at_index+2]=z+v+1
                indices[at_index+3]=z+1
                indices[at_index+4]=z+v+2
                indices[at_index+5]=z+v+1
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=verts
    arrays[Mesh.ARRAY_TEX_UV]=uv
    arrays[Mesh.ARRAY_INDEX]=indices
    var m=ArrayMesh.new()
    m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    return m
