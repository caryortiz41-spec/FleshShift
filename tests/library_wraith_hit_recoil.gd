extends SceneTree
const WRAITH=preload("res://library_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.position=Vector2(200,450)
    for damage in [10.0,38.0,75.0]:
        var wraith:Node2D=WRAITH.new()
        arena.add_child(wraith)
        wraith.set_process(false)
        wraith.position=Vector2(460,450)
        wraith.center=wraith.position
        wraith.health=180
        wraith.max_health=180
        wraith.target=hero
        wraith.aim=Vector2.RIGHT
        var pos:Vector2=wraith.position
        var aim:Vector2=wraith.aim
        var center:Vector2=wraith.center
        wraith.take_damage(damage)
        assert(is_equal_approx(wraith.health,180-damage))
        assert(is_equal_approx(wraith.hit_ink_recoil_strength,
            .35 if damage<32 else (.68 if damage<70 else 1.0)))
        assert(wraith.hit_ink_recoil_time==wraith.HIT_INK_RECOIL_DURATION)
        assert(wraith.position==pos and wraith.aim==aim and wraith.center==center)
        wraith._process(.13)
        assert(wraith.hit_ink_recoil_time>0)
        wraith._process(.20)
        assert(wraith.hit_ink_recoil_time==0)
        print("LIBRARY %d DAMAGE: INK RECOIL, AIM AND HOVER PRESERVED: PASS" % int(damage))
        wraith.queue_free()
        await process_frame
    var interrupted:Node2D=WRAITH.new()
    arena.add_child(interrupted)
    interrupted.set_process(false)
    interrupted.health=180
    interrupted.max_health=180
    interrupted.warning=.5
    interrupted.take_damage(10)
    assert(interrupted.warning==.5 and interrupted.interrupted_spells==0)
    interrupted.take_damage(interrupted.COUGH_THRESHOLD)
    assert(interrupted.warning==0 and interrupted.coughing>0)
    assert(interrupted.interrupted_spells==1)
    print("LIBRARY COUGH INTERRUPTION STILL NEEDS STRONG ATTACK: PASS")
    quit(0)
