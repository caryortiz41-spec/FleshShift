extends SceneTree
## The outlined corridor warning must exactly reflect its damaging rectangle.
const HAZARD=preload("res://extended_encounter_hazard.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var hazard:Node2D=HAZARD.new()
    arena.add_child(hazard)
    hazard.set_process(false)
    hazard.global_position=Vector2(500,500)
    hazard.player=hero
    assert(hazard.danger_contains(Vector2(565.9,604.9)))
    assert(hazard.danger_contains(Vector2(434.1,395.1)))
    assert(not hazard.danger_contains(Vector2(566,500)))
    assert(not hazard.danger_contains(Vector2(500,605)))
    assert(not hazard.danger_contains(Vector2(434,500)))
    print("RECTANGULAR WARNING HAS EXACT DANGER BOUNDARIES: PASS")
    hero.global_position=Vector2(550,550)
    hero.health=hero.max_health
    hazard._process(.02)
    assert(hazard.state==1 and hazard.timer>0)
    hazard._process(hazard.WARN_TIME+.01)
    assert(hazard.state==2 and hero.health<hero.max_health)
    var damaged:float=hero.health
    hazard._process(.08)
    assert(hero.health==damaged)
    print("WARNING DELAY, ONE CONTACT AND NO MULTIHIT: PASS")
    hazard._process(hazard.ACTIVE_TIME+.01)
    assert(hazard.state==3)
    hazard._process(hazard.REST_TIME+.01)
    assert(hazard.state==0)
    hero._hurt_time=0
    hero.health=hero.max_health
    hero.global_position=Vector2(566.1,500)
    hazard.state=2
    hazard.timer=hazard.ACTIVE_TIME
    hazard.has_hit=false
    hazard._process(.03)
    assert(hero.health==hero.max_health)
    hero.global_position=Vector2(500,605.1)
    hazard._process(.03)
    assert(hero.health==hero.max_health)
    print("EXACT SIDE AND TOP/BOTTOM ESCAPES STAY SAFE: PASS")
    hero.global_position=Vector2(500,500)
    hero.transport_locked=true
    hazard._process(.02)
    assert(hero.health==hero.max_health and not hazard.has_hit)
    hero.transport_locked=false
    hero._hurt_time=0
    hazard._process(.02)
    assert(hero.health<hero.max_health)
    print("TRANSPORT LOCK PREVENTS DAMAGE UNTIL HERO CAN MOVE: PASS")
    quit(0)
