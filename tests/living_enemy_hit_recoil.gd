extends SceneTree
## Recoil is visual-only across all three Living World enemy silhouettes.
const CREATURE=preload("res://enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,400)
    for kind in range(3):
        for hit in [8.0,35.0,72.0]:
            var creature:CharacterBody2D=CREATURE.new()
            creature.kind=kind
            arena.add_child(creature)
            creature.set_physics_process(false)
            creature.global_position=Vector2(450,400)
            var original_position:Vector2=creature.global_position
            var original_speed:float=creature.move_speed
            var original_warn:float=creature._warn
            creature.health=130
            creature.max_health=130
            creature.take_damage(hit)
            var strength:float=.36 if hit<32 else (.67 if hit<70 else 1.0)
            assert(is_equal_approx(creature._recoil_strength,strength))
            assert(creature._recoil_direction>0)
            assert(creature._recoil_time==creature.RECOIL_DURATION)
            assert(creature.global_position==original_position)
            assert(creature.move_speed==original_speed and creature._warn==original_warn)
            assert(is_equal_approx(creature.health,130-hit))
            creature._physics_process(.10)
            assert(creature._recoil_time<creature.RECOIL_DURATION)
            creature._physics_process(.26)
            assert(creature._recoil_time==0)
            print("KIND %d HIT %.0f: FINITE SPRITE RECOIL, ORIGINAL COMBAT PRESERVED: PASS" % [kind,hit])
            creature.queue_free()
            await process_frame
    hero.global_position=Vector2(700,400)
    var reverse:CharacterBody2D=CREATURE.new()
    arena.add_child(reverse)
    reverse.set_physics_process(false)
    reverse.global_position=Vector2(450,400)
    reverse.take_damage(8)
    assert(reverse._recoil_direction<0)
    print("RECOIL DIRECTION FOLLOWS SOURCE LEFT OR RIGHT: PASS")
    quit(0)
