extends SceneTree
## Damage-scaled skeletal recoil must never move the bone-rain strike marker.
const SKULL=preload("res://bone_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,450)
    for damage in [12.0,40.0,72.0]:
        var skull:Node2D=SKULL.new()
        arena.add_child(skull)
        skull.set_process(false)
        skull.global_position=Vector2(450,450)
        skull.origin=skull.position
        skull.target=hero
        skull.health=150.0
        skull.max_health=150.0
        skull.warning=.55
        skull.aiming=Vector2(710,410)
        var where:Vector2=skull.global_position
        var zone:Vector2=skull.aiming
        skull.take_damage(damage)
        assert(is_equal_approx(skull.health,150.0-damage))
        assert(skull.body_recoil_time==skull.BODY_RECOIL_DURATION)
        assert(skull.body_recoil_direction>0.0)
        assert(is_equal_approx(skull.body_recoil_strength,.33 if damage<32.0 else (.65 if damage<70.0 else 1.0)))
        assert(skull.global_position==where and skull.aiming==zone)
        assert(skull.warning==.55 if damage<32 else skull.warning==0.0)
        skull._process(.12)
        assert(skull.body_recoil_time>0.0)
        skull._process(.20)
        assert(skull.body_recoil_time==0.0)
        skull.queue_free()
        await process_frame
        print("BONE HIT %.0f: RECOIL SETTLES WITHOUT MOVING TARGET MARKER: PASS"%damage)
    hero.global_position=Vector2(700,450)
    var reverse:Node2D=SKULL.new()
    arena.add_child(reverse)
    reverse.set_process(false)
    reverse.global_position=Vector2(450,450)
    reverse.target=hero
    reverse.take_damage(8.0)
    assert(reverse.body_recoil_direction<0.0)
    print("BONE RECOIL FOLLOWS ATTACKER DIRECTION: PASS")
    quit(0)
