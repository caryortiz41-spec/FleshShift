extends SceneTree
const VOID=preload("res://void_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,460)
    for damage in [12.0,40.0,78.0]:
        var foe:Node2D=VOID.new()
        arena.add_child(foe)
        foe.set_process(false)
        foe.position=Vector2(470,455)
        foe.origin=foe.position
        foe.health=240
        foe.max_health=240
        foe.target=hero
        foe.marked=Vector2(710,450)
        var old_origin:Vector2=foe.origin
        var old_mark:Vector2=foe.marked
        var old_position:Vector2=foe.position
        foe.take_damage(damage)
        assert(is_equal_approx(foe.health,240-damage))
        assert(is_equal_approx(foe.void_hit_strength,
            .34 if damage<32 else (.69 if damage<70 else 1.0)))
        assert(foe.void_hit_time==foe.VOID_HIT_DURATION)
        assert(foe.position==old_position and foe.origin==old_origin and foe.marked==old_mark)
        foe._process(.16)
        assert(foe.void_hit_time>0 and foe.void_hit_time<foe.VOID_HIT_DURATION)
        foe._process(.21)
        assert(foe.void_hit_time==0)
        print("VOID %.0f DAMAGE: RECOVERABLE FRAGMENT RECOIL, RIP TARGET/PATROL PRESERVED: PASS" % damage)
        foe.queue_free()
        await process_frame
    var warned:Node2D=VOID.new()
    arena.add_child(warned)
    warned.set_process(false)
    warned.health=220
    warned.max_health=220
    warned.warning=.6
    warned.marked=Vector2(880,470)
    warned.take_damage(77)
    assert(warned.warning==.6)
    assert(warned.marked==Vector2(880,470))
    print("VOID REALITY RIP TARGET AND WARNING REMAIN FIXED AFTER CRUSHING HIT: PASS")
    quit(0)
