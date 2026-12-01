extends SceneTree
## Mirror stalkers keep real/echo markers AND warning tethers stable until hit.
const FOE=preload("res://mirror_enemy.gd")
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(PLAYER)
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(640,420)
    for echo in [false,true]:
        var enemy:Node2D=FOE.new()
        arena.add_child(enemy)
        enemy.set_process(false)
        enemy.global_position=Vector2(420,420)
        enemy.center=enemy.position
        enemy.target=hero
        enemy.reflected=echo
        enemy.mirror_axis_x=530.0
        enemy.cooldown=0.0
        enemy._process(.02)
        assert(is_equal_approx(enemy.warning,.92))
        var origin:Vector2=enemy.global_position
        var aim:Vector2=enemy.mirror_aim
        var phase:float=enemy.hover_clock
        var animation:float=enemy.clock
        assert(aim==hero.global_position)
        hero.global_position=Vector2(800,310)
        enemy._process(.32)
        assert(enemy.global_position==origin and enemy.mirror_aim==aim)
        assert(is_equal_approx(enemy.hover_clock,phase))
        assert(enemy.clock>animation)
        enemy._process(.52)
        assert(enemy.global_position==origin and enemy.warning>0)
        # The two strike centers are the marked original and its axis reflection.
        var expected_echo:Vector2=Vector2(enemy.mirror_axis_x*2-aim.x,aim.y)
        if echo:
            hero.global_position=expected_echo
        else:
            hero.global_position=Vector2(800,310)
        hero._hurt_time=0.0
        hero.health=hero.max_health
        enemy._process(.10)
        assert(enemy.warning==0.0 and enemy.global_position==origin)
        if echo:
            assert(hero.health<hero.max_health)
        else:
            assert(hero.health==hero.max_health)
        enemy._process(.1)
        assert(enemy.global_position!=origin)
        print("MIRROR %s: WORLD-LOCKED WARNING, COMMITTED STRIKE, HOVER RECOVERY: PASS" % ("REFLECTION" if echo else "STALKER"))
        enemy.queue_free()
        await process_frame
        hero.global_position=Vector2(640,420)
    arena.queue_free()
    await process_frame
    quit(0)
