extends SceneTree
## Gear and numeral recoil must leave projectile aim and attack timing unchanged.
const CLOCKWORK=preload("res://clockwork_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,450)
    for numeral in [false,true]:
        for damage in [10.0,40.0,72.0]:
            var enemy:Node2D=CLOCKWORK.new()
            enemy.numeral_enemy=numeral
            arena.add_child(enemy)
            enemy.set_process(false)
            enemy.global_position=Vector2(450,450)
            enemy.center=enemy.position
            enemy.target=hero
            enemy.health=150.0
            enemy.max_health=150.0
            enemy.aim=Vector2(.6,.8)
            var before:Vector2=enemy.global_position
            var original_aim:Vector2=enemy.aim
            var original_cooldown:float=enemy.cooldown
            enemy.take_damage(damage)
            assert(is_equal_approx(enemy.health,150.0-damage))
            assert(enemy.body_hit_recoil_time==enemy.BODY_HIT_RECOIL_DURATION)
            assert(enemy.body_hit_recoil_direction>0.0)
            assert(is_equal_approx(enemy.body_hit_recoil_strength,.30 if damage<32.0 else (.62 if damage<70.0 else 1.0)))
            assert(enemy.global_position==before and enemy.center==before)
            assert(enemy.aim==original_aim and enemy.cooldown==original_cooldown)
            enemy._process(.12)
            assert(enemy.body_hit_recoil_time>0.0)
            enemy._process(.20)
            assert(enemy.body_hit_recoil_time==0.0)
            enemy.queue_free()
            await process_frame
        print("CLOCKWORK %s: ALL HIT TIERS RECOVER WITHOUT AIM DRIFT: PASS"%("NUMERAL" if numeral else "GEAR"))
    hero.global_position=Vector2(700,450)
    var opposite:Node2D=CLOCKWORK.new()
    arena.add_child(opposite)
    opposite.set_process(false)
    opposite.global_position=Vector2(450,450)
    opposite.target=hero
    opposite.take_damage(8.0)
    assert(opposite.body_hit_recoil_direction<0.0)
    print("CLOCKWORK RECOIL REVERSES WITH ATTACKER: PASS")
    quit(0)
