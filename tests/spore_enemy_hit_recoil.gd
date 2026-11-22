extends SceneTree
## Visual-only mushroom impact recoil preserves aim, warning and physics state.
const SPORE=preload("res://spore_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,400)
    for kind in range(2):
        for damage in [10.0,40.0,72.0]:
            var foe:CharacterBody2D=SPORE.new()
            foe.kind=kind
            arena.add_child(foe)
            foe.set_physics_process(false)
            foe.global_position=Vector2(450,400)
            foe.target=hero
            foe.health=150.0
            foe.max_health=150.0
            foe.aim_position=Vector2(760,370)
            var start:Vector2=foe.global_position
            var original_aim:Vector2=foe.aim_position
            var original_cooldown:float=foe.cooldown
            foe.take_damage(damage)
            assert(is_equal_approx(foe.health,150.0-damage))
            assert(foe.spore_hit_recoil_time==foe.SPORE_HIT_RECOIL_DURATION)
            assert(foe.spore_hit_recoil_direction>0.0)
            assert(is_equal_approx(foe.spore_hit_recoil_strength,.34 if damage<32.0 else (.67 if damage<70.0 else 1.0)))
            assert(foe.global_position==start and foe.aim_position==original_aim)
            assert(foe.cooldown==original_cooldown)
            foe._physics_process(.10)
            assert(foe.spore_hit_recoil_time>0.0)
            foe._physics_process(.24)
            assert(foe.spore_hit_recoil_time==0.0)
            foe.queue_free()
            await process_frame
        print("SPORE KIND %d: HIT RECOIL RECOVERS WITHOUT CHANGING AIM: PASS"%kind)
    hero.global_position=Vector2(700,400)
    var reverse:CharacterBody2D=SPORE.new()
    arena.add_child(reverse)
    reverse.set_physics_process(false)
    reverse.global_position=Vector2(450,400)
    reverse.target=hero
    reverse.take_damage(8.0)
    assert(reverse.spore_hit_recoil_direction<0.0)
    print("SPORE RECOIL DIRECTION REVERSES: PASS")
    quit(0)
