extends Node

# Owned by one combat sprite. Each effect is reused by that sprite only.
const STYLES = {
 "fire": preload("res://assets/custom/player_attacks/fire.gd"),
 "water": preload("res://assets/custom/player_attacks/water.gd"),
 "wind": preload("res://assets/custom/player_attacks/wind.gd"),
 "crystal": preload("res://assets/custom/player_attacks/crystal.gd")
}
var pool = {}
var running = []
var style = ""
var last_contact: Node2D
var original: Material
var rest: Vector2
var staged = false
var clip: StringName

func _ready():
 get_parent().animation_changed.connect(_check_clip)

func _check_clip():
 # An interrupt can also arrive directly from the animation player.
 var current=get_parent().animation
 if current!=clip and not running.is_empty():finish(current=="idle_loop")

func begin(kind: String, targets: Array[Control], speed: float, focused: bool):
 finish(false)
 if not STYLES.has(kind) or targets.is_empty():return
 var body=get_parent()
 style=kind
 clip=body.animation
 last_contact=null
 original=body.material
 rest=body.get_parent().position
 staged=focused and kind in ["wind","crystal"]
 if not pool.has(kind):pool[kind]=[]
 var available=pool[kind]
 # For an area effect, charge once and send an independent projectile to each receiver.
 var count=targets.size() if kind in ["wind","crystal"] else 1
 for i in count:
  if i==available.size():
   var node=STYLES[kind].new()
   body.add_child(node)
   available.append(node)
  var effect=available[i]
  running.append(effect)
  effect.foe=targets[i]
  effect.primary=i==0
  effect.staged=staged
  effect.rate=speed
  effect.contact=null
  effect.start_cast()

func contact(bounds: Control, impact: Node2D) -> bool:
 for effect in running:
  if effect.active and effect.foe==bounds:
   last_contact=impact
   # Secondary hits retain their individual native impact. The splash from
   # the swing replaces only the first matching water impact.
   if not effect.received:
    effect.received=true
    effect.contact=impact
    return style=="water"
 return false

func finish(idle: bool):
 if running.is_empty():return
 var body=get_parent()
 body.material=original
 if idle and style=="wind" and running[0].active:
  for effect in running:effect.idle=true
  return
 for effect in running:
  effect.active=false
  effect.hide()
  effect.foe=null
  effect.contact=null
 if staged:body.get_parent().position=rest
 running.clear()
 style=""
 last_contact=null

func retire(effect):
 effect.active=false
 effect.hide()
 effect.foe=null
 effect.contact=null
 if settled():finish(false)

func showing(kind: String) -> bool:
 return kind==style and not running.is_empty() and running[0].active and running[0].is_visible_in_tree()

func bound(impact: Node2D) -> bool:
 return last_contact==impact

func settled() -> bool:
 return running.all(func(effect):return not effect.active and not effect.visible)
