extends Node2D
const LENS=preload("res://assets/custom/vfx/luminaria_invitation/void_lens.gdshader")
const CLOSE=preload("res://assets/custom/vfx/luminaria_invitation/close.gdshader")
const ROOT2=[.382,.401,.396,.448,.502,.59,.68,.76,.79,.82,.82,.79,.71,.56,.355,.17,.17,.30,.34]
const ROOT3=[.59,.60,.58,.51,.385,.265,.195,.21,.35,.52,.70,.81,.86,.865,.63,.57,.53,.535,.57]
# Each arm follows its own 3D curve. The foreshortening and trailing bend
# continue after the tip has passed the edge of the viewport.
# start, span, launch angle, final angle, bend, size, texture, signed curl, depth
const ARMS=[
 [1.209,.64,-2.14,-2.01,-.245,.84,0,1,.26],
 [1.235,.71,-.68,-.48,.29,.82,1,1,.36],
 [1.292,.62,2.38,2.65,-.42,1.08,1,-1,.49],
 [1.360,.56,.68,.96,.35,1.14,0,-1,.53],
 [1.458,.63,3.04,3.62,.36,1.24,0,1,.58],
 [1.552,.58,.13,-.23,-.33,1.40,1,-1,.62],
 [1.658,.53,2.48,2.17,.23,1.66,1,1,.66],
 [1.793,.49,.59,.37,-.31,1.74,0,1,.67]]
var face
var dims:Vector2
var tex=[]
var lens
var shutter
var anchor=Vector2(.5,.32)
var age=0.
var breathed=false
var struck=false
var mouth
var lashes
var closed=false
var ribbons
const SAMPLES=36
var strips=[]
var indices=PackedInt32Array()
func surface(shader,layer):
    var quad=ColorRect.new()
    quad.mouse_filter=Control.MOUSE_FILTER_IGNORE
    quad.size=dims
    quad.z_index=layer
    quad.material=ShaderMaterial.new()
    quad.material.shader=shader
    add_child(quad)
    return quad
func arm(body,size0,a,b,opening_audio,tendril_audio):
    dims=size0
    face=body
    tex=[a,b]
    mouth=opening_audio
    lashes=tendril_audio
    var copy=BackBufferCopy.new()
    copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
    add_child(copy)
    lens=surface(LENS,0)
    ribbons=Node2D.new()
    ribbons.z_index=1
    ribbons.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    add_child(ribbons)
    ribbons.draw.connect(draw_arms)
    for k in SAMPLES:
        var n=k*2
        indices.append_array(PackedInt32Array([n,n+2,n+3,n,n+3,n+1]))
    for k in ARMS.size():
        strips.append(ArrayMesh.new())
    shutter=surface(CLOSE,2)
    RenderingServer.frame_pre_draw.connect(camera)
    visibility_changed.connect(sync_audio)
func sync_audio():
    for node in get_children():
        if node is AudioStreamPlayer:
            node.stream_paused=not is_visible_in_tree()
func play_cue(clip):
    var player=AudioStreamPlayer.new()
    player.stream=clip
    player.bus="SFX"
    add_child(player)
    player.play()
    player.finished.connect(player.queue_free)
func sample_at(seconds):
    age=seconds
    if age>=.34 and not breathed:
        breathed=true
        play_cue(mouth)
    if age>=1.15 and not struck:
        struck=true
        play_cue(lashes)
    var wait_=smoothstep(.38,1.09,age)
    var surge=1.-pow(1.-smoothstep(1.195,1.57,age),2.6)
    var final=smoothstep(1.87,2.45,age)
    var shake=exp(-max(0.,age-1.29)*6.)*surge
    anchor=Vector2(.5,.319-.016*wait_+.023*surge+.08*final)
    anchor+=Vector2(sin(age*53.)*.0047,cos(age*67.)*.008)*shake
    for q in [lens,shutter]:
        q.material.set_shader_parameter("phase",age)
        q.material.set_shader_parameter("focus",anchor)
    lens.visible=age<2.51
    ribbons.queue_redraw()
func camera():
    if closed or not is_instance_valid(face) or not face.visible or not face.texture or age>2.508:return
    var u=age
    var open_=smoothstep(.34,.80,u)
    var recoil=smoothstep(.70,1.14,u)
    var rush=1.-pow(1.-smoothstep(1.187,1.568,u),2.7)
    var strike=exp(-max(0.,u-1.381)*6.)*rush
    var final=smoothstep(1.87,2.45,u)
    var mag=1.+.098*open_-.135*recoil+1.246*rush+.217*strike+.147*smoothstep(1.6,2.,u)+2.32*final
    # Stage sets the exact base scale on every FramePreDraw. Register the iris
    # of each painted pose before the lens moves, keeping the player in front.
    var iris_y=.577
    if u<.83:iris_y=.578
    elif u<1.215:iris_y=.605
    var iris=face.offset+face.texture.get_size()*Vector2(.5,iris_y)
    face.scale*=mag
    var local=face.get_parent().get_global_transform().affine_inverse()*to_global(anchor*dims)
    face.position=face.position.lerp(local-face.scale*iris,open_)
    var hold=smoothstep(.83,1.12,u)*(1.-smoothstep(1.14,1.22,u))
    face.self_modulate=Color(1.-.19*hold,1.-.36*hold,1.+.15*hold,1.)
func finish():
    closed=true
    if RenderingServer.frame_pre_draw.is_connected(camera):
        RenderingServer.frame_pre_draw.disconnect(camera)
    if is_instance_valid(face):face.self_modulate=Color.WHITE
func _exit_tree():
    if not closed:finish()
func draw_arms():
    if age<1.2 or age>2.50:return
    for j in ARMS.size():
        var shot=ARMS[j]
        if age<=shot[0]:continue
        limb(j,shot)
func limb(j,d):
    var run=(age-d[0])/d[1]
    var travel=1.-pow(1.-clamp(run,0.,1.),1.56)
    var stretch=travel*(1.+.24*max(0.,run-1.))
    var centers=ROOT2 if d[6]==0 else ROOT3
    var phase=j*2.39+age*7.
    var origin=anchor*dims
    var base=dims.y
    var tangents=[]
    var ridge=[]
    var radii=[]
    var colors=[]
    var samples=SAMPLES
    for k in samples+1:
        var w=k/float(samples)
        var v=stretch*w
        var theta=lerp(d[2],d[3],travel)+.17*sin(phase-3.2*w)*w+.16*max(0.,run-1.)*d[7]
        var dir=Vector2.from_angle(theta)
        var ahead=Vector2(cos(theta)*1.23,sin(theta))
        var bend=d[4]*sin(w*4.85+phase*.28)*(.55+.55*w)+.085*sin(phase-7.*w)
        tangents.append(ahead.normalized())
        var xy=ahead*(.076+.69*v)+dir.orthogonal()*(bend*travel*w*.84)
        var depth=1./(1.-d[8]*pow(w,1.54)*travel)
        ridge.append(origin+xy*base*depth)
        radii.append(base*d[5]*(.166+.088*w)*depth*smoothstep(.0,.37,travel)*(1.-.63*smoothstep(.88,1.,w)))
        var alpha=smoothstep(.0,.214,w)*smoothstep(.03,.26,run)*(1.-smoothstep(.941,1.,w))
        var hue=Color(.71,.48,.91).lerp(Color(1.43,1.12,1.55),min(1.,.04+depth*w))
        colors.append(Color(hue,alpha))
    # Texture coordinates follow the centerline of each native illustration.
    var points=PackedVector2Array()
    var uv=PackedVector2Array()
    var tint=PackedColorArray()
    for k in samples+1:
        var u=k/float(samples)
        var path=(ridge[min(k+1,samples)]-ridge[max(k-1,0)]).normalized()
        var normal=tangents[k].lerp(path,.24).normalized().orthogonal()*radii[k]*d[7]
        var f=u*18.
        var index=min(17,int(f))
        var mid=lerp(centers[index],centers[index+1],f-index)
        var start=ridge[k]-normal*mid
        var end=start+normal
        points.append(start)
        points.append(end)
        uv.append(Vector2(u,0.))
        uv.append(Vector2(u,1.))
        tint.append(colors[k])
        tint.append(colors[k])
    var geom=[]
    geom.resize(Mesh.ARRAY_MAX)
    geom[Mesh.ARRAY_VERTEX]=points
    geom[Mesh.ARRAY_TEX_UV]=uv
    geom[Mesh.ARRAY_COLOR]=tint
    geom[Mesh.ARRAY_INDEX]=indices
    var strip=strips[j]
    strip.clear_surfaces()
    strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,geom)
    ribbons.draw_mesh(strip,tex[d[6]])
