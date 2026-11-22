extends SceneTree
## Skull bone-rain casts can be disrupted without allowing stun-locks.
const SKULL=preload("res://bone_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var skull:Node2D=SKULL.new()
    arena.add_child(skull)
    skull.set_process(false)
    skull.global_position=Vector2(450,460)
    skull.origin=skull.position
    hero.global_position=Vector2(660,460)
    skull.target=hero
    skull.warning=.42
    skull.aiming=hero.global_position
    skull.take_damage(12)
    assert(skull.warning==.42 and skull.interrupted_rains==0)
    skull.take_damage(skull.JAW_BREAK_DAMAGE)
    assert(skull.warning==0 and skull.interrupted_rains==1)
    assert(skull.jaw_break>0 and skull.cooldown>=1.25)
    print("LIGHT HIT LEAVES TELEGRAPH; HEAVY HIT BREAKS BONE RAIN: PASS")
    var hp:float=hero.health
    skull._process(.2)
    assert(skull.jaw_break>0 and hero.health==hp)
    skull._process(.28)
    assert(skull.jaw_break==0 and hero.health==hp)
    print("JAW BREAK RECOVERS WITHOUT AN UNWARNED HIT: PASS")
    skull.warning=.3
    skull.aiming=hero.global_position
    skull.take_damage(33)
    assert(skull.warning==.3 and skull.interrupted_rains==1)
    print("REPEATED HEAVY HIT DURING LOCKOUT CANNOT STUN-LOCK: PASS")
    skull._process(.31)
    assert(hero.health<hp)
    print("ORDINARY WARNED BONE RAIN STILL HITS: PASS")
    skull.warning=.22
    skull.aiming=hero.global_position
    skull.jaw_break_lockout=0.0
    skull.take_damage(32)
    assert(skull.warning==0 and skull.interrupted_rains==2)
    print("FRESH ATTACK CAN BE INTERRUPTED AFTER LOCKOUT: PASS")
    quit(0)
