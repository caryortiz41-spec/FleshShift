extends SceneTree
## Intangible bosses do not bounce gears, consume heads, or claim hit confirms.
const SHOT=preload("res://hero_signature_projectile.gd")
const BOSS=preload("res://tests/phase_protected_boss_dummy.gd")
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var boss:Node2D=BOSS.new()
    arena.add_child(boss)
    boss.global_position=Vector2(100,10)
    var minion:Node2D=DUMMY.new()
    arena.add_child(minion)
    minion.global_position=Vector2(185,10)
    var hero:CharacterBody2D=CharacterBody2D.new()
    arena.add_child(hero)
    var gear:Node2D=SHOT.new()
    arena.add_child(gear)
    gear.kind=gear.GEAR
    gear.shooter=hero
    gear.direction=1
    gear._damage_along_segment(Vector2.ZERO,Vector2(125,0))
    assert(boss.hits==0 and gear.struck.is_empty())
    assert(gear.direction==1)
    gear._damage_along_segment(Vector2(140,0),Vector2(205,0))
    assert(minion.hits==1 and gear.direction==-1)
    print("GEAR PASSES THROUGH IMMUNE BOSS AND BOUNCES ON EXPOSED FOE: PASS")
    var head:Node2D=SHOT.new()
    arena.add_child(head)
    head.kind=head.GOLEM_HEAD
    head.shooter=hero
    head.direction=1
    head._damage_along_segment(Vector2.ZERO,Vector2(220,0))
    assert(boss.hits==0 and minion.hits==2)
    assert(boss not in head.struck and minion in head.struck)
    boss.vulnerable=true
    head._damage_along_segment(Vector2.ZERO,Vector2(125,0))
    assert(boss.hits==1 and boss in head.struck)
    head._damage_along_segment(Vector2.ZERO,Vector2(125,0))
    assert(boss.hits==1)
    print("GOLEM HEAD HITS RETURNED BOSS ONCE WITHOUT LOSING EARLIER PIERCE: PASS")
    quit(0)
