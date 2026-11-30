extends SceneTree
## The wraith must launch three shards from the origin shown in the warning.
const WRAITH=preload("res://library_enemy.gd")
const BOLT=preload("res://library_ink_bolt.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(710,420)
    var wraith:Node2D=WRAITH.new()
    arena.add_child(wraith)
    wraith.set_process(false)
    wraith.global_position=Vector2(415,420)
    wraith.center=wraith.position
    wraith.target=hero
    wraith.cooldown=0.0
    wraith._process(.02)
    assert(is_equal_approx(wraith.warning,.85))
    var origin:Vector2=wraith.global_position
    var ray:Vector2=wraith.aim
    var hover:float=wraith.hover_clock
    var animation:float=wraith.elapsed
    hero.global_position=Vector2(300,210)
    wraith._process(.34)
    assert(wraith.global_position==origin)
    assert(wraith.aim==ray)
    assert(is_equal_approx(wraith.hover_clock,hover))
    assert(wraith.elapsed>animation)
    wraith._process(.38)
    assert(wraith.global_position==origin and wraith.aim==ray)
    wraith._process(.14)
    assert(wraith.warning==0.0)
    assert(wraith.global_position==origin)
    var velocities:Array[Vector2]=[]
    for child in arena.get_children():
        if child.get_script()==BOLT:
            assert(child.global_position==origin)
            child.set_process(false)
            velocities.append(child.velocity)
    assert(velocities.size()==3)
    for i in 3:
        var angle:float=[-.18,0.0,.18][i]
        assert(velocities[i].is_equal_approx(ray.rotated(angle)*290.0))
    wraith._process(.1)
    assert(wraith.global_position!=origin)
    print("LIBRARY WRAITH: CHANT ANIMATES, LOCKED WARNING, 3 PREDICTED SHARDS, HOVER RECOVERS: PASS")
    wraith.warning=.6
    var locked:Vector2=wraith.global_position
    wraith._process(.1)
    assert(wraith.global_position==locked)
    wraith.take_damage(wraith.COUGH_THRESHOLD)
    assert(wraith.warning==0.0 and wraith.interrupted_spells==1)
    wraith._process(.6)
    wraith._process(.1)
    assert(wraith.global_position!=locked)
    print("LIBRARY WRAITH: HEAVY-HIT COUGH RELEASES STATIONARY CHARGE: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
