extends SceneTree
## Ranged enemy attack release is visibly animated but cannot add extra shots.
const CLOCK=preload("res://clockwork_enemy.gd")
const WRAITH=preload("res://library_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.global_position=Vector2(0,0)
    for kind in ["clockwork","library"]:
        var enemy:Node2D=CLOCK.new() if kind=="clockwork" else WRAITH.new()
        arena.add_child(enemy)
        enemy.set_process(false)
        enemy.global_position=Vector2(230,0)
        enemy.center=enemy.position
        enemy.target=hero
        enemy.aim=Vector2.LEFT
        enemy.cooldown=2.4
        enemy.warning=.05
        var children_before:int=arena.get_child_count()
        enemy._process(.06)
        var shots:int=2 if kind=="clockwork" else 3
        assert(arena.get_child_count()==children_before+shots)
        var duration:float=enemy.MUZZLE_RECOIL_DURATION if kind=="clockwork" else enemy.SPIT_RECOVERY_DURATION
        var remaining:float=enemy.muzzle_recoil if kind=="clockwork" else enemy.spit_recovery
        assert(is_equal_approx(remaining,duration))
        assert(enemy.warning==0)
        print("%s FIRING PRODUCES %d SHOTS AND VISIBLE RELEASE STATE: PASS" % [kind.to_upper(),shots])
        enemy._process(duration*.5)
        var mid:float=enemy.muzzle_recoil if kind=="clockwork" else enemy.spit_recovery
        assert(mid>0 and mid<duration)
        enemy._process(duration*.6)
        var done:float=enemy.muzzle_recoil if kind=="clockwork" else enemy.spit_recovery
        assert(done==0)
        assert(arena.get_child_count()==children_before+shots)
        print("%s RELEASE RECOVERS WITHOUT DUPLICATE VOLLEY: PASS" % kind.to_upper())
        enemy.queue_free()
        await process_frame
    quit(0)
