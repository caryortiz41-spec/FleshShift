extends SceneTree
## World-anchored attack warning unaffected by sprite-only hit recoil.
const ENEMY=preload("res://enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.position=Vector2(170,440)
    for kind in [1,2]:
        var foe:CharacterBody2D=ENEMY.new()
        foe.kind=kind
        arena.add_child(foe)
        foe.set_physics_process(false)
        foe.global_position=Vector2(480,400)
        foe.health=170
        foe.max_health=170
        foe._warn=.20 if kind==2 else .35
        var previous_warn:float=foe._warn
        var previous_position:Vector2=foe.global_position
        var previous_damage:float=foe.contact_damage
        var previous_cooldown:float=foe._contact_cooldown
        foe.take_damage(72)
        assert(foe._recoil_time==foe.RECOIL_DURATION)
        assert(foe._warn==previous_warn)
        assert(foe.global_position==previous_position)
        assert(foe.contact_damage==previous_damage)
        assert(foe._contact_cooldown==previous_cooldown)
        foe._physics_process(.04)
        assert(foe._warn<previous_warn and foe._warn>0)
        assert(foe._recoil_time>0)
        print("KIND %d WARNING TIMER/PHYSICS UNCHANGED DURING CRUSHING RECOIL: PASS" % kind)
        foe.queue_free()
        await process_frame
    print("WORLD-ANCHORED WARNING GAMEPLAY GEOMETRY AND TIMING: PASS")
    quit(0)
