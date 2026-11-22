extends SceneTree
const SPORE=preload("res://spore_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.global_position=Vector2(210,0)
    var spitter:CharacterBody2D=SPORE.new()
    spitter.kind=1
    arena.add_child(spitter)
    spitter.set_physics_process(false)
    spitter.global_position=Vector2(50,0)
    spitter.target=hero
    spitter.cooldown=0
    spitter._physics_process(.016)
    assert(spitter.warning>0)
    var before:float=spitter.warning
    spitter.take_damage(11)
    assert(spitter.warning==before and spitter.forced_cough_time==0)
    print("SMALL HIT DOES NOT CANCEL SPORE SPITTER: PASS")
    spitter.take_damage(27)
    assert(spitter.warning==0 and spitter.forced_cough_time>0)
    assert(spitter.interrupted_spits==1 and not spitter.spore_flying)
    spitter._physics_process(.2)
    assert(spitter.warning==0 and not spitter.spore_flying)
    print("HEAVY HIT CAUSES COUGH AND CANCELS WARNED SPORE: PASS")
    spitter._physics_process(.34)
    assert(spitter.forced_cough_time==0)
    spitter._physics_process(3.4)
    assert(spitter.warning>0)
    spitter._physics_process(.92)
    assert(spitter.spore_flying)
    print("RECOVERED SPITTER CAN RELEASE A NORMAL WARNED PROJECTILE: PASS")
    var crawler:CharacterBody2D=SPORE.new()
    crawler.kind=0
    arena.add_child(crawler)
    crawler.set_physics_process(false)
    crawler.warning=.6
    crawler.take_damage(27)
    assert(crawler.forced_cough_time==0 and crawler.interrupted_spits==0)
    print("CAPCRAWLER DOES NOT INHERIT SPITTER COUNTERPLAY: PASS")
    quit(0)
