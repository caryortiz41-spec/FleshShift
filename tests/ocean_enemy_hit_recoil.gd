extends SceneTree
## Ocean species recoil visually without altering center, movement or attack state.
const OCEAN=preload("res://ocean_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,400)
    for kind in range(4):
        for damage in [10.0,40.0,72.0]:
            var foe:Node2D=OCEAN.new()
            foe.kind=kind
            arena.add_child(foe)
            foe.set_process(false)
            foe.global_position=Vector2(450,400)
            foe.target=hero
            foe.health=150.0
            foe.max_health=150.0
            var before:Vector2=foe.global_position
            var center:Vector2=foe.center
            var strike:float=foe._strike_timer
            foe.take_damage(damage)
            assert(is_equal_approx(foe.health,150.0-damage))
            assert(foe._impact_recoil_time==foe.IMPACT_RECOIL_DURATION)
            assert(foe._impact_recoil_direction>0.0)
            assert(is_equal_approx(foe._impact_recoil_strength,.34 if damage<32 else (.66 if damage<70 else 1.0)))
            assert(foe.global_position==before and foe.center==center)
            assert(foe._strike_timer==strike)
            foe._process(.12)
            assert(foe._impact_recoil_time>0.0)
            foe._process(.20)
            assert(foe._impact_recoil_time==0.0)
            foe.queue_free()
            await process_frame
        print("OCEAN SPECIES %d: DAMAGE-SCALED RECOIL WITHOUT COMBAT DISPLACEMENT: PASS"%kind)
    hero.global_position=Vector2(700,400)
    var reverse:Node2D=OCEAN.new()
    arena.add_child(reverse)
    reverse.global_position=Vector2(450,400)
    reverse.target=hero
    reverse.take_damage(8.0)
    assert(reverse._impact_recoil_direction<0.0)
    print("OCEAN HIT RECOIL REVERSES WITH ATTACKER POSITION: PASS")
    quit(0)
