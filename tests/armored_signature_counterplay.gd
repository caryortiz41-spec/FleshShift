extends SceneTree
## Armor facing, reflected gear, head armor breaker and readable windup.
const PROJECTILE=preload("res://hero_signature_projectile.gd")
const ARMOR=preload("res://armored_reliquary.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    var guard:=ARMOR.new()
    guard.facing=-1.0
    arena.add_child(guard)
    guard.global_position=Vector2(100,10)
    guard.set_physics_process(false)
    var gear:=PROJECTILE.new()
    gear.kind=PROJECTILE.GEAR
    gear.shooter=hero
    gear.direction=1
    arena.add_child(gear)
    var first_health:float=guard.health
    gear._damage_along_segment(Vector2.ZERO,Vector2(135,0))
    assert(guard.shield_health==guard.SHIELD_HEALTH)
    assert(guard.health==first_health)
    assert(gear.direction==-1)
    assert(gear.struck.is_empty())
    print("FRONTAL GEAR BOUNCES OFF SHIELD WITHOUT EXPENDING TARGET: PASS")
    gear.direction=-1
    gear._damage_along_segment(Vector2(140,0),Vector2(70,0))
    assert(guard.health<first_health)
    assert(gear.struck.size()==1)
    print("REAR GEAR HITS SAME GUARDED ENEMY AFTER REFLECTION: PASS")
    var guard2:=ARMOR.new()
    guard2.facing=-1
    arena.add_child(guard2)
    guard2.global_position=Vector2(200,10)
    guard2.set_physics_process(false)
    var head:=PROJECTILE.new()
    head.kind=PROJECTILE.GOLEM_HEAD
    head.shooter=hero
    arena.add_child(head)
    head._damage_along_segment(Vector2(150,0),Vector2(235,0))
    assert(guard2.shield_health==0)
    assert(guard2.health<guard2.MAX_HEALTH)
    print("GOLEM BOWLING HEAD SHATTERS FRONTAL SHIELD: PASS")
    guard2.health=guard2.MAX_HEALTH
    guard2.shield_health=guard2.SHIELD_HEALTH
    guard2.take_damage(20)
    assert(is_equal_approx(guard2.health,guard2.MAX_HEALTH-6))
    print("GENERIC BASIC ATTACKS HAVE ARMOR DAMAGE REDUCTION: PASS")
    # Reset the prior shatter stagger when checking a fresh ready-to-attack
    # guard. A real shatter intentionally interrupts its current windup.
    guard2.stagger_time=0.0
    guard2.shield_break_time=0.0
    guard2.warning=0
    guard2.cooldown=0
    hero.global_position=guard2.global_position+Vector2(-75,0)
    guard2.target=hero
    guard2._physics_process(.016)
    assert(guard2.warning>0)
    print("SHIELDED ENEMY HAS A TELEGRAPHED FRONT-FACING COUNTERATTACK: PASS")
    quit(0)
