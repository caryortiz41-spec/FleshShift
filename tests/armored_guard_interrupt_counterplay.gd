extends SceneTree
## A timed shield breaker must interrupt a telegraphed melee thrust.
## Frontal gear blocks alone do not permanently lock the guard.
const ARMOR=preload("res://armored_reliquary.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(20,30)
    var guard:CharacterBody2D=ARMOR.new()
    arena.add_child(guard)
    guard.set_physics_process(false)
    guard.global_position=Vector2(105,30)
    guard.target=hero
    guard.facing=-1
    guard.cooldown=0
    guard._physics_process(.016)
    assert(guard.warning>0)
    guard._physics_process(.32)
    assert(guard.warning>0 and guard.attack_count==0)
    var hp:float=guard.health
    assert(guard.receive_signature_hit(1,35,1))
    assert(guard.health<hp and guard.shield_health==0)
    assert(guard.warning==0 and guard.stagger_time>0 and guard.cooldown>=1)
    guard._physics_process(.35)
    assert(guard.attack_count==0)
    guard._physics_process(.65)
    assert(guard.attack_count==0)
    guard._physics_process(.2)
    assert(guard.attack_count==0)
    print("GOLEM HEAD SHATTERS GUARD AND INTERRUPTS THRUST WITHOUT FREE ATTACK: PASS")
    var guard2:CharacterBody2D=ARMOR.new()
    arena.add_child(guard2)
    guard2.set_physics_process(false)
    guard2.global_position=Vector2(180,30)
    guard2.target=hero
    guard2.facing=-1
    guard2.cooldown=0
    hero.global_position=Vector2(125,30)
    guard2._physics_process(.016)
    assert(guard2.warning>0)
    var warning:float=guard2.warning
    assert(not guard2.receive_signature_hit(0,25,1))
    assert(guard2.shield_health==guard2.SHIELD_HEALTH)
    assert(guard2.warning==warning)
    guard2._physics_process(.14)
    assert(guard2.warning>0 and guard2.warning<warning)
    print("BLOCKED GEAR BRIEFLY RATTLES SHIELD WITHOUT ERASING WINDUP: PASS")
    quit(0)
