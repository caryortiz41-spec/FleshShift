extends CharacterBody2D
## Two fungal enemies: capcrawler patrol and a dangerous spore spitter.
signal defeated(xp: int)
var kind: int = 0
var health: float = 60.0
var max_health: float = 60.0
var home := 0.0
var facing := -1.0
var clock := 0.0
var warning := 0.0
var cooldown := 0.0
var flash := 0.0
var target: CharacterBody2D

func _ready() -> void:
    add_to_group("enemy")
    add_to_group("spore_enemy")
    home = global_position.x
    max_health = 65.0 if kind == 0 else 84.0
    health = max_health
    var hit := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(39,42)
    hit.shape = shape
    add_child(hit)
    target = get_tree().get_first_node_in_group("player") as CharacterBody2D

func _physics_process(delta: float) -> void:
    clock += delta
    cooldown = maxf(0.0,cooldown-delta)
    flash = maxf(0.0,flash-delta)
    if not is_instance_valid(target):
        target = get_tree().get_first_node_in_group("player") as CharacterBody2D
    if absf(global_position.x-home)>125.0:
        facing = signf(home-global_position.x)
    velocity.x = facing*(84.0 if kind==0 else 41.0)
    velocity.y = minf(680.0,velocity.y+1150.0*delta)
    move_and_slide()
    if is_on_wall():
        facing *= -1.0
    if is_instance_valid(target):
        var distance := global_position.distance_to(target.global_position)
        if kind == 1:
            if warning>0:
                warning -= delta
                if warning<=0 and distance<215:
                    target.take_damage(14.0)
            elif distance<290 and cooldown<=0:
                warning=.85
                cooldown=3.2
        if cooldown<=0 and distance<39:
            target.take_damage(11.0 if kind==0 else 9.0)
            cooldown=1.2
    queue_redraw()

func take_damage(amount: float) -> void:
    if health<=0:
        return
    health=maxf(0.0,health-amount)
    flash=.2
    if health<=0:
        defeated.emit(32 if kind==0 else 48)
        remove_from_group("enemy")
        remove_from_group("spore_enemy")
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    var cap := Color("e4ffdb") if flash>0 else (Color("9865a0") if kind==0 else Color("b85d69"))
    var bob := sin(clock*6.0)*2.0
    for side in [-1.0,1.0]:
        draw_line(Vector2(side*10,10),Vector2(side*16,25),Color("92ae82"),5,true)
    draw_rect(Rect2(-13,-14+bob,26,29),Color("b2ba85"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-29,-13+bob),Vector2(-20,-37+bob),
        Vector2(0,-46+bob),Vector2(20,-37+bob),
        Vector2(29,-13+bob)
    ]),cap)
    for side in [-1.0,1.0]:
        draw_circle(Vector2(side*8,-5+bob),4,Color("1c2830"))
        draw_circle(Vector2(side*9,-6+bob),1.5,Color("c9ff8e"))
    if kind==0:
        for spot in [-12.0,0.0,12.0]:
            draw_circle(Vector2(spot,-30+bob+sin(spot)*3),4,Color("edc7e4"))
    else:
        for i in range(5):
            var a := float(i)*TAU/5.0+clock
            draw_circle(Vector2.from_angle(a)*24+Vector2(0,-23),4,Color("d0f9aa"))
        if warning>0:
            draw_arc(Vector2.ZERO,210.0,0,TAU,52,Color(.8,1.0,.55,.52),3,true)
    draw_rect(Rect2(-21,-59,42,5),Color("1c2724"))
    draw_rect(Rect2(-20,-58,40*health/max_health,3),Color("bef2a0"))
