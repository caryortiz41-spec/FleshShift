extends SceneTree
## A heavy blow interrupts a warned clockwork bolt, but tiny hits do not.
const SENTRY=preload("res://clockwork_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero=CharacterBody2D.new()
    arena.add_child(hero)
    hero.global_position=Vector2(0,0)
    var foe:Node2D=SENTRY.new()
    arena.add_child(foe)
    foe.set_process(false)
    foe.global_position=Vector2(200,0)
    foe.center=foe.position
    foe.target=hero
    foe.cooldown=0
    foe._process(.01)
    assert(foe.warning>0)
    var before:float=foe.warning
    foe.take_damage(12.0)
    assert(foe.warning==before)
    assert(foe.stagger_remaining==0)
    print("LIGHT ATTACK DOES NOT INTERRUPT TELEGRAPH: PASS")
    foe.take_damage(35.0)
    assert(foe.warning==0.0 and foe.stagger_count==1)
    assert(foe.stagger_remaining>0 and foe.misfire_sparks>0)
    assert(foe.cooldown>=.95)
    var children_before:int=arena.get_child_count()
    foe._process(.31)
    assert(foe.warning==0 and foe.stagger_remaining==0)
    assert(arena.get_child_count()==children_before)
    print("HEAVY ATTACK CANCELS WINDUP WITHOUT UNWARNED BOLTS: PASS")
    foe._process(.2)
    assert(foe.warning==0)
    foe._process(2.5)
    assert(foe.warning>0)
    foe._process(.86)
    assert(arena.get_child_count()==children_before+2)
    print("CLOCKWORK SHOOTER RECOVERS AND FIRES TWO WARNED BOLTS: PASS")
    var alt:SENTRY=SENTRY.new()
    alt.numeral_enemy=true
    arena.add_child(alt)
    alt.set_process(false)
    alt.target=hero
    alt.global_position=Vector2(210,0)
    alt.warning=.4
    alt.take_damage(31)
    assert(alt.warning==0 and alt.stagger_count==1)
    assert(alt.misfire_sparks>0)
    print("NUMERAL ENEMY SHARES READABLE HIT REACTION: PASS")
    quit(0)
