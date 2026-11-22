extends SceneTree
## Gravity enemy visual hit wobble never moves its hover center or charged aim.
const SENTRY=preload("res://gravity_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(220,480)
    for damage in [12.0,36.0,72.0]:
        var sentry:Node2D=SENTRY.new()
        arena.add_child(sentry)
        sentry.set_process(false)
        sentry.position=Vector2(460,450)
        sentry.center=sentry.position
        sentry.health=180
        sentry.max_health=180
        sentry.target=hero
        sentry.aim=Vector2(800,460)
        sentry.warning=0.0
        var original_position:Vector2=sentry.global_position
        var original_center:Vector2=sentry.center
        var original_aim:Vector2=sentry.aim
        sentry.take_damage(damage)
        assert(is_equal_approx(sentry.health,180-damage))
        assert(is_equal_approx(sentry.hit_wobble_strength,
            .34 if damage<32 else (.68 if damage<70 else 1.0)))
        assert(sentry.hit_wobble_time==sentry.HIT_WOBBLE_DURATION)
        assert(sentry.global_position==original_position)
        assert(sentry.center==original_center and sentry.aim==original_aim)
        assert(sentry.hit_wobble_direction>0)
        sentry._process(.15)
        assert(sentry.hit_wobble_time>0 and sentry.hit_wobble_time<sentry.HIT_WOBBLE_DURATION)
        sentry._process(.21)
        assert(sentry.hit_wobble_time==0)
        print("GRAVITY %.0f DAMAGE: RECOIL FINITE, AIM/CENTER PRESERVED: PASS" % damage)
        sentry.queue_free()
        await process_frame
    var attacker_right:Node2D=SENTRY.new()
    arena.add_child(attacker_right)
    attacker_right.position=Vector2(450,450)
    attacker_right.target=hero
    attacker_right.set_process(false)
    hero.global_position=Vector2(680,450)
    attacker_right.take_damage(10)
    assert(attacker_right.hit_wobble_direction<0)
    print("GRAVITY RECOIL FACES AWAY FROM BOTH ATTACKER SIDES: PASS")
    # A light attack does not cancel disc warning, but a heavy blow still does.
    var warned:Node2D=SENTRY.new()
    arena.add_child(warned)
    warned.set_process(false)
    warned.health=180
    warned.max_health=180
    warned.warning=.6
    warned.take_damage(9)
    assert(warned.warning==.6 and warned.disruption_count==0)
    warned.take_damage(warned.DISRUPT_THRESHOLD)
    assert(warned.warning==0 and warned.disruption_count==1)
    print("GRAVITY ORIGINAL DISC INTERRUPTION THRESHOLD UNCHANGED: PASS")
    quit(0)
