extends SceneTree
## Both clockwork variants hold their aim-ray origin while charging two bolts.
const CLOCKWORK=preload("res://clockwork_enemy.gd")
const BOLT=preload("res://clockwork_bolt.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(700,450)
    for numeral in [false,true]:
        var enemy:Node2D=CLOCKWORK.new()
        enemy.numeral_enemy=numeral
        arena.add_child(enemy)
        enemy.set_process(false)
        enemy.global_position=Vector2(420,450)
        enemy.center=enemy.position
        enemy.target=hero
        enemy.cooldown=0.0
        enemy._process(.02)
        assert(is_equal_approx(enemy.warning,.85))
        var origin:Vector2=enemy.global_position
        var warned_aim:Vector2=enemy.aim
        var hover:float=enemy.clock
        var beat:float=enemy.motor_beat
        hero.global_position=Vector2(260,300)
        enemy._process(.30)
        assert(enemy.global_position==origin and enemy.aim==warned_aim)
        assert(is_equal_approx(enemy.clock,hover))
        assert(enemy.motor_beat>beat)
        enemy._process(.40)
        assert(enemy.global_position==origin and enemy.warning>0)
        enemy._process(.16)
        assert(enemy.warning==0.0)
        assert(enemy.global_position==origin)
        var shots:Array=[]
        for child in arena.get_children():
            if child.get_script()==BOLT and not child in shots:
                if child.global_position==origin:
                    shots.append(child)
        assert(shots.size()==2)
        for i in 2:
            shots[i].set_process(false)
            assert(shots[i].velocity.is_equal_approx(warned_aim.rotated([-.23,.23][i])*290.0))
        enemy._process(.10)
        assert(enemy.global_position!=origin)
        enemy.warning=.55
        var paused:Vector2=enemy.global_position
        enemy._process(.11)
        assert(enemy.global_position==paused)
        enemy.take_damage(enemy.STAGGER_DAMAGE_THRESHOLD)
        assert(enemy.warning==0.0 and enemy.stagger_count==1)
        enemy._process(.32)
        enemy._process(.06)
        assert(enemy.global_position!=paused)
        print("CLOCKWORK %s: ANIMATED STATIONARY WARNING, TWO BOLTS, STAGGER RELEASE: PASS" % ("NUMERAL" if numeral else "GEAR"))
        enemy.queue_free()
        for shot in shots:shot.queue_free()
        await process_frame
    arena.queue_free()
    await process_frame
    quit(0)
