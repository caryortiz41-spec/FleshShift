extends Node2D
## A repeatable book changes the rules of gravity within a safe local field.
signal rewritten
const FIELD_DURATION := 6.5
const COOLDOWN := 2.2
var field_rect := Rect2(1615,120,205,410)
var active_remaining := 0.0
var cooldown_remaining := 0.0
var clock := 0.0
func is_rewriting() -> bool:
    return active_remaining>0
func can_activate() -> bool:
    return active_remaining<=0 and cooldown_remaining<=0
func activate() -> bool:
    if not can_activate():
        return false
    active_remaining=FIELD_DURATION
    rewritten.emit()
    queue_redraw()
    return true
func _process(delta:float)->void:
    clock+=delta
    if active_remaining>0:
        active_remaining=maxf(0,active_remaining-delta)
        if active_remaining<=0:
            cooldown_remaining=COOLDOWN
    elif cooldown_remaining>0:
        cooldown_remaining=maxf(0,cooldown_remaining-delta)
    queue_redraw()
func _draw()->void:
    var writing:bool=is_rewriting()
    var pulse:float=.6+.4*sin(clock*4)
    draw_circle(Vector2(0,-55),37,
        Color(.65,.55,1,.18 if writing else .09))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-30,-47),Vector2(-5,-40),Vector2(0,-52),
        Vector2(5,-40),Vector2(30,-47),Vector2(26,-23),
        Vector2(0,-13),Vector2(-26,-23)
    ]),Color("b7a4e5") if writing else Color("665481"))
    draw_line(Vector2(0,-48),Vector2(0,-16),Color("ead8ff"),3,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-12,-31),Vector2(0,-44),Vector2(12,-31),
        Vector2(0,-20)
    ]),Color("e7d5ff"))
    draw_circle(Vector2(0,-31),5,Color("6d579e"))
    for i in range(7):
        var a:float=clock*.65+TAU*float(i)/7
        var p:=Vector2(0,-34)+Vector2.from_angle(a)*(31+4*pulse)
        draw_circle(p,3,Color(.83,.73,1,.38+.3*pulse))
    draw_string(ThemeDB.fallback_font,Vector2(-69,-98),
        "GRAVITY REWRITTEN" if writing else "THE FALLING PAGE",
        HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e7d6ff"))
    if writing:
        draw_string(ThemeDB.fallback_font,Vector2(-47,-113),
            "%.1fs" % active_remaining,HORIZONTAL_ALIGNMENT_LEFT,-1,13,
            Color("fff1ff"))
    elif cooldown_remaining>0:
        draw_string(ThemeDB.fallback_font,Vector2(-55,-113),
            "INK REFILLING",HORIZONTAL_ALIGNMENT_LEFT,-1,12,
            Color("c8b7da"))
    var r:Rect2=Rect2(field_rect.position-global_position,field_rect.size)
    var strength:float=.9 if writing else .18
    draw_rect(r,Color(.61,.52,.93,.095*strength))
    for i in range(24):
        var x:float=r.position.x+fposmod(float(i)*49.0,r.size.x)
        var y:float=r.position.y+fposmod(float(i)*67.0-clock*(90 if writing else 15),r.size.y)
        draw_circle(Vector2(x,y),2.0+float(i%3),
            Color(.87,.73,1,.52*strength))
    draw_line(Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.end.y),
        Color(.81,.61,1,.82*strength),4,true)
    if writing:
        for i in range(5):
            var x:float=r.position.x+float(i+1)*r.size.x/6
            draw_line(Vector2(x,r.end.y-20),Vector2(x,r.end.y-75),
                Color(.9,.78,1,.55*pulse),3,true)
            draw_line(Vector2(x,r.end.y-75),Vector2(x-12,r.end.y-59),
                Color(.9,.78,1,.55*pulse),3,true)
            draw_line(Vector2(x,r.end.y-75),Vector2(x+12,r.end.y-59),
                Color(.9,.78,1,.55*pulse),3,true)
