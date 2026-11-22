extends SceneTree
const TOY=preload("res://toybox_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,460)
    for kind in range(2):
        for hit in [10.0,40.0,72.0]:
            var enemy:CharacterBody2D=TOY.new()
            enemy.kind=kind
            arena.add_child(enemy)
            enemy.set_physics_process(false)
            enemy.global_position=Vector2(450,460)
            enemy.health=150
            enemy.max_health=150
            var home:float=enemy._home_x
            var position_before:Vector2=enemy.global_position
            var clock:float=enemy._attack_clock
            enemy.take_damage(hit)
            var strength:float=.3 if hit<32 else (.62 if hit<70 else 1.0)
            assert(is_equal_approx(enemy._hit_reaction_strength,strength))
            assert(enemy._hit_reaction_direction>0)
            assert(enemy._hit_reaction_time==enemy.HIT_REACTION_DURATION)
            assert(enemy.global_position==position_before and enemy._home_x==home)
            assert(enemy._attack_clock==clock and is_equal_approx(enemy.health,150-hit))
            enemy._physics_process(.14)
            assert(enemy._hit_reaction_time>0 and enemy._hit_reaction_time<enemy.HIT_REACTION_DURATION)
            enemy._physics_process(.21)
            assert(enemy._hit_reaction_time==0)
            print("TOY KIND %d HIT %.0f: RECOVERABLE SPRITE RECOIL WITHOUT PHYSICS CHANGE: PASS" % [kind,hit])
            enemy.queue_free()
            await process_frame
    hero.global_position=Vector2(700,460)
    var reverse:CharacterBody2D=TOY.new()
    arena.add_child(reverse)
    reverse.global_position=Vector2(450,460)
    reverse.set_physics_process(false)
    reverse.take_damage(9)
    assert(reverse._hit_reaction_direction<0)
    print("TOY IMPACT RECOIL REVERSES WITH ATTACKER POSITION: PASS")
    quit(0)
