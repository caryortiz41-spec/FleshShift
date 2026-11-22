extends SceneTree
## Validate explicit animated combat cues and their finite lifetimes.
const ARMOR=preload("res://armored_reliquary.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(260,400)
    var guard=ARMOR.new()
    arena.add_child(guard)
    guard.set_physics_process(false)
    guard.global_position=Vector2(320,400)
    guard.target=hero
    guard.facing=-1
    guard.cooldown=0.0
    guard._physics_process(.016)
    assert(guard.warning>0)
    var initial:float=guard.warning
    guard._physics_process(.25)
    assert(guard.warning<initial)
    assert(guard.breath_phase>0)
    assert(guard.attack_count==0)
    print("BREATH, WARNING AND SPEAR WINDUP ARE TIME-DRIVEN: PASS")
    guard._physics_process(guard.warning+.01)
    assert(guard.attack_count==1)
    assert(guard.strike_recoil>0)
    guard._physics_process(.35)
    assert(guard.strike_recoil==0)
    print("THRUST HAS VISIBLE RECOIL AND EXPIRES: PASS")
    guard.facing=-1
    guard.receive_signature_hit(0,30,1)
    assert(guard.guard_flash>0 and guard.stagger_time>0)
    print("SHIELD BLOCK PRODUCES HIT RESPONSE: PASS")
    guard.receive_signature_hit(1,35,1)
    assert(guard.shield_health==0)
    assert(guard.shield_break_time>.5)
    guard._physics_process(1.0)
    assert(guard.shield_break_time==0 and guard.stagger_time==0)
    print("GOLEM BREAKS SHIELD; SHATTER PARTICLES EXPIRE: PASS")
    quit(0)
