extends SceneTree
## Heavy hits can interrupt gravity-disc preparation; weak hits cannot.
const SENTRY=preload("res://gravity_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.global_position=Vector2(0,0)
    var foe:Node2D=SENTRY.new()
    arena.add_child(foe)
    foe.set_process(false)
    foe.global_position=Vector2(220,0)
    foe.center=foe.position
    foe.target=hero
    foe.cooldown=0
    foe._process(.02)
    assert(foe.warning>0)
    var warned:float=foe.warning
    foe.take_damage(12.0)
    assert(foe.warning==warned and foe.disrupt_time==0)
    print("WEAK HIT LEAVES GRAVITY DISC TELEGRAPH INTACT: PASS")
    foe.take_damage(35.0)
    assert(foe.warning==0 and foe.disrupt_time>0)
    assert(foe.orbital_shards>0 and foe.disruption_count==1)
    var discs:int=0
    for node in arena.get_children():
        if node.name=="GravityDisc":discs+=1
    foe._process(.48)
    assert(foe.disrupt_time==0 and foe.warning==0)
    var after:int=0
    for node in arena.get_children():
        if node.name=="GravityDisc":after+=1
    assert(after==discs)
    print("HEAVY HIT SHATTERS CHARGE WITHOUT UNWARNED DISC: PASS")
    foe._process(3.4)
    assert(foe.warning>0)
    foe._process(1.0)
    var fired:int=0
    for node in arena.get_children():
        if node.name=="GravityDisc":fired+=1
    assert(fired==discs+1)
    print("SENTRY RECHARGES AND FIRES AFTER NORMAL WARNING: PASS")
    foe.warning=.60
    foe.apply_ink_bind(.9)
    assert(foe.warning==0 and foe.ink_bound>0)
    foe._process(1.0)
    assert(foe.ink_bound==0)
    print("INK DEMON BIND REMAINS DISTINCT AND FINITE: PASS")
    quit(0)
