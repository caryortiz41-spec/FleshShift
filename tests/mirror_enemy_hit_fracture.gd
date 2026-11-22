extends SceneTree
## Mirror hit fracture preserves both real and reflected strike targets.
const FOE=preload("res://mirror_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.position=Vector2(200,480)
    for damage in [11.0,39.0,79.0]:
        var enemy:Node2D=FOE.new()
        arena.add_child(enemy)
        enemy.set_process(false)
        enemy.position=Vector2(470,460)
        enemy.center=enemy.position
        enemy.target=hero
        enemy.health=230
        enemy.max_health=230
        enemy.mirror_aim=Vector2(870,485)
        enemy.mirror_axis_x=300
        enemy.reflected=true
        enemy.warning=.65
        var old_pos:Vector2=enemy.position
        var old_center:Vector2=enemy.center
        var old_aim:Vector2=enemy.mirror_aim
        var old_axis:float=enemy.mirror_axis_x
        enemy.take_damage(damage)
        assert(enemy.hit_shatter_time==enemy.HIT_SHATTER_DURATION)
        assert(is_equal_approx(enemy.hit_shatter_strength,
            .35 if damage<32 else (.7 if damage<70 else 1.0)))
        assert(enemy.hit_shatter_direction>0)
        assert(enemy.position==old_pos and enemy.center==old_center)
        assert(enemy.mirror_aim==old_aim and enemy.mirror_axis_x==old_axis)
        assert(enemy.warning==.65 and enemy.reflected)
        assert(is_equal_approx(enemy.health,230-damage))
        enemy._process(.12)
        assert(enemy.hit_shatter_time>0)
        enemy._process(.23)
        assert(enemy.hit_shatter_time==0)
        print("MIRROR %.0f HIT: FRACTURE RECOVERS; ORIGINAL TWIN STRIKE MARKERS INTACT: PASS" % damage)
        enemy.queue_free()
        await process_frame
    hero.position=Vector2(700,480)
    var reverse:Node2D=FOE.new()
    arena.add_child(reverse)
    reverse.set_process(false)
    reverse.position=Vector2(460,450)
    reverse.target=hero
    reverse.take_damage(12)
    assert(reverse.hit_shatter_direction<0)
    print("MIRROR FRACTURE RECOILS AWAY FROM EITHER ATTACKER SIDE: PASS")
    quit(0)
