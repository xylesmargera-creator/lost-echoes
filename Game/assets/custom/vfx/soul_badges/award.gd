extends Control
# NSoulMeeting supplies the localized visitor, title and real dialogue action before entering the tree.
const MID=Vector2(960,432)
var resonance:=false
var elapsed:=0.0
@onready var aurora:ShaderMaterial=$Glow.material
@onready var magic=$Trails
@onready var wreath:Sprite2D=$Bond
@onready var badge:Sprite2D=$Resonance
@onready var name_tag:Label=$Award/Name
@onready var claim:Label=$Award/Title
@onready var action:Button=$Award/Accept

func _ready():
    aurora.set_shader_parameter("ascend",resonance)
    magic.ascend=resonance
    paint(0.)

func _process(delta:float):
    # Remain in the gentle idle state until the player acknowledges the award.
    elapsed+=delta
    paint(elapsed)

func paint(t:float):
    var h:=t-(1.65 if resonance else 1.5)
    aurora.set_shader_parameter("t",t)
    magic.t=t
    magic.queue_redraw()
    var bob:=sin(h*2.35)*5.5*smoothstep(.22,.96,h)
    var spring:=pow(maxf(0.,1.-maxf(h,0.)/.48),3.)
    var land:=1.+.21*spring-.044*exp(-pow((h-.245)*11.,2.))
    var sp:=1.+.118*exp(-pow((t-.31)*18.,2.))+.18*exp(-pow((t-.89)*16.,2.))
    var grow:=smoothstep(-.072,.09,h)
    var dia:float=(424. if resonance else 406.)*land*lerpf(.18,1.,grow)
    if resonance:
        var lift:=smoothstep(.88,1.58,t)
        wreath.visible=t<1.61
        wreath.scale=Vector2.ONE*(292./wreath.texture.get_width())*sp*(1.+.14*lift-.84*smoothstep(1.13,1.55,t))
        wreath.position=MID+Vector2(0,9-32*lift)
        wreath.material.set_shader_parameter("born",smoothstep(.0,.28,t)*(1.-smoothstep(1.47,1.61,t)))
        wreath.material.set_shader_parameter("sheen",5.)
        wreath.material.set_shader_parameter("heat",sp-1.+.91*lift)
    else:
        wreath.visible=h>-.11
        wreath.position=MID+Vector2(0,bob)
        wreath.scale=Vector2.ONE*dia/wreath.texture.get_width()
        wreath.material.set_shader_parameter("born",smoothstep(-.115,.11,h))
        wreath.material.set_shader_parameter("sheen",(h-.54)*1.45)
        wreath.material.set_shader_parameter("heat",.91*spring)
    badge.visible=resonance and h>-.08
    if badge.visible:
        badge.scale=Vector2.ONE*dia/badge.texture.get_width()
        badge.position=MID+Vector2(0,bob)
        badge.material.set_shader_parameter("born",smoothstep(-.079,.07,h))
        badge.material.set_shader_parameter("wings",smoothstep(.02,.53,h))
        badge.material.set_shader_parameter("sheen",(h-1.25)*1.47)
        badge.material.set_shader_parameter("heat",.93*spring+.16*exp(-pow((h-.595)*14.,2.)))
    var start:=.67 if resonance else .37
    var caption:=smoothstep(start,start+.46,h)
    var visitor:=smoothstep(start+.09,start+.50,h)
    name_tag.modulate.a=visitor
    name_tag.position.y=678.-61.+14.*(1.-visitor)
    claim.position.y=744.-61.+28.*(1.-caption)
    claim.modulate.a=caption
    var show_button:=smoothstep(start+.52,start+.91,h)
    action.modulate.a=show_button
    action.position.y=832.+15.*(1.-show_button)
    action.visible=show_button>.015
