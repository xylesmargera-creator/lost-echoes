extends "res://assets/custom/vfx/treasure_rewards/presentation.gd"

# Use the game's per-drop jewels, sparks, rarity palettes and glints. Only the
# concert owns this choreography. The chest's chamber and lid stay out of view.
func present(key: String, art: Texture2D, tier: String, side_width: float) -> Dictionary:
    var pass_in_hand := key == "encore_vip_ticket"
    var spec: Dictionary = offer("card_reward" if pass_in_hand else key, art, tier,
            false, false, false, side_width, true)
    var motion: Dictionary = active.get_meta("motion")
    var sprite: Sprite2D = active.get_child(1)
    motion.ticket = pass_in_hand
    if pass_in_hand:
        motion.diameter = 398
        motion.fit = 398.0 / art.get_width()
        motion.spin = -.49
        motion.spots = [[.192,-.192],[-.342,.195],[.285,.12]]
        var rose := Color("ff81d1")
        for i in [0,2]:
            var lights := active.get_child(i)
            lights.set("tone", rose)
            lights.set("accent", Color("8384ff"))
        sprite.material.set_shader_parameter("tint",rose)
        spec.color = rose
        spec.diameter = motion.diameter
    elif key == "card_reward":
        # The two cards and plus are a single illustration. Catch the foil on
        # the upper star and the gold cross in sequence as the pair lands.
        motion.diameter = 338
        motion.fit = 338.0 / maxf(art.get_width(),art.get_height())
        motion.spots = [[.227,-.38],[-.046,.274]]
        spec.diameter = motion.diameter
        for i in [0,2]:
            active.get_child(i).set("accent",Color("ffdc6b"))
    # Keep the orbit clear of the subtitle, independently of the actual art
    # size. Highlights still use the original artwork-relative coordinates.
    if motion.diameter > 298:
        for i in [0,2]:
            var orbit: Dictionary = motion.duplicate()
            orbit.diameter = 298
            active.get_child(i).set("spec",orbit)
    return spec

func animate(group: Node2D, row: Dictionary) -> void:
    super.animate(group,row)
    var piece: Sprite2D = group.get_child(1)
    var f := clampf(float(row.age)/float(row.impact),0.,1.)
    var h: float = row.age-row.impact
    if row.kind == "Gold":
        piece.scale.x *= maxf(.075,absf(cos(f*TAU)))
    elif row.motif == "gift" and h > 0.:
        piece.position.y -= 32.*absf(sin(h*11.))*exp(-4.3*h)
    elif row.key == "card_reward":
        if row.get("ticket",false):
            piece.position.x += 426.*(1.-f)*(1.-f)
            piece.position.y += 88.*sin(PI*f)
            piece.rotation += .14*sin(7.*h)*exp(-maxf(0.,h)*3.)
        elif h > 0.0:
            piece.rotation += .09*sin(h*12.)*exp(-4.4*h)
            piece.scale *= 1.0+.065*bell((h-.32)*9.)
