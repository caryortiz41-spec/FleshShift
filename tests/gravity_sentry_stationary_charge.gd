extends SceneTree
## Royal Sentry holds the line origin fixed throughout its 0.95s warning.
const SENTRY=preload("res://gravity_enemy.gd")
const DISC=preload("res://gravity_disc.gd")
func _initialize()->void: call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(720,420)
    var sentry:Node2D=SENTRY.new()
    arena.add_child(sentry)
    sentry.set_process(false)
    sentry.global_position=Vector2(420,420)
    sentry.center=sentry.position
    sentry.target=hero
    sentry.cooldown=0.0
    sentry._process(.03)
    assert(is_equal_approx(sentry.warning,.95))
    var marked:Vector2=sentry.aim
    var anchored:Vector2=sentry.global_position
    var hover_clock:float=sentry.clock
    assert(marked==hero.global_position)
    hero.global_position=Vector2(750,300)
    sentry._process(.3)
    assert(sentry.global_position==anchored)
    assert(sentry.aim==marked)
    assert(is_equal_approx(sentry.clock,hover_clock))
    assert(sentry.warning>0.0)
    sentry._process(.4)
    assert(sentry.global_position==anchored and sentry.aim==marked)
    sentry._process(.26)
    assert(sentry.warning==0.0)
    assert(sentry.global_position==anchored)
    var disc:Node2D=null
    for child in arena.get_children():
        if child.get_script()==DISC:
            disc=child
    assert(is_instance_valid(disc))
    disc.set_process(false)
    assert(disc.global_position==anchored)
    assert(disc.direction.is_equal_approx((marked-anchored).normalized()))
    sentry._process(.12)
    assert(sentry.global_position!=anchored)
    print("GRAVITY SENTRY: STABLE WARNING ORIGIN, LOCKED AIM, DISC THEN HOVER RESUME: PASS")
    sentry.warning=.5
    var interrupt_origin:Vector2=sentry.global_position
    sentry._process(.12)
    assert(sentry.global_position==interrupt_origin)
    sentry.take_damage(sentry.DISRUPT_THRESHOLD)
    assert(sentry.warning==0.0 and sentry.disruption_count==1)
    sentry._process(.08)
    assert(sentry.global_position!=interrupt_origin)
    print("GRAVITY SENTRY: HEAVY-HIT INTERRUPTION RELEASES STATIONARY CAST: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
