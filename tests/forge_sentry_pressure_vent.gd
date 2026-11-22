extends SceneTree
const FURNACE=preload("res://forge_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(210,40)
    var sentry:Node2D=FURNACE.new()
    arena.add_child(sentry)
    sentry.set_process(false)
    sentry.global_position=Vector2(0,40)
    sentry.origin=sentry.position
    sentry.target=hero
    sentry.cooldown=0
    sentry._process(.02)
    assert(sentry.warning>0)
    var warned:float=sentry.warning
    sentry.take_damage(11)
    assert(sentry.warning==warned and sentry.vent_count==0)
    print("WEAK HIT LEAVES MARKED MOLTEN STRIKE ACTIVE: PASS")
    sentry.take_damage(40)
    assert(sentry.warning==0 and sentry.vent_time>0)
    assert(sentry.vent_count==1)
    var hp:float=hero.health
    sentry._process(.69)
    assert(sentry.warning==0 and sentry.vent_time==0)
    assert(hero.health==hp)
    print("HEAVY HIT VENTS FURNACE WITHOUT STRIKING MARKED PLAYER: PASS")
    sentry._process(3.0)
    assert(sentry.warning>0)
    sentry._process(.97)
    assert(hero.health<hp)
    assert(sentry.strike_recoil>0)
    print("COOLED FURNACE RECOVERS AND USES ITS ORIGINAL WARNING: PASS")
    quit(0)
