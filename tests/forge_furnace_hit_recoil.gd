extends SceneTree
const FORGE=preload("res://forge_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,460)
    for damage in [12.0,40.0,78.0]:
        var foe:Node2D=FORGE.new()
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
        assert(is_equal_approx(foe.furnace_hit_strength,
            .32 if damage<32 else (.66 if damage<70 else 1.0)))
        assert(foe.furnace_hit_time==foe.FURNACE_HIT_DURATION)
        assert(foe.position==old_position and foe.origin==old_origin and foe.marked==old_mark)
        foe._process(.16)
        assert(foe.furnace_hit_time>0 and foe.furnace_hit_time<foe.FURNACE_HIT_DURATION)
        foe._process(.21)
        assert(foe.furnace_hit_time==0)
        print("FORGE %.0f DAMAGE: RECOVERABLE SHELL RECOIL, AIM/PATROL PRESERVED: PASS" % damage)
        foe.queue_free()
        await process_frame
    var disruption:Node2D=FORGE.new()
    arena.add_child(disruption)
    disruption.set_process(false)
    disruption.health=220
    disruption.max_health=220
    disruption.warning=.7
    disruption.take_damage(12)
    assert(disruption.warning==.7 and disruption.vent_count==0)
    disruption.take_damage(disruption.PRESSURE_VENT_THRESHOLD)
    assert(disruption.warning==0 and disruption.vent_count==1)
    print("FORGE ORIGINAL PRESSURE VENT THRESHOLD UNCHANGED: PASS")
    quit(0)
