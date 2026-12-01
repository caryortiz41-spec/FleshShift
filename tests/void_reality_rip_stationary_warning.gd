extends SceneTree
## Reality Rip aims at a fixed world marker from a still enemy until release.
const FOE=preload("res://void_enemy.gd")
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=PLAYER.new()
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(715,430)
    var foe:Node2D=FOE.new()
    arena.add_child(foe)
    foe.set_process(false)
    foe.global_position=Vector2(430,430)
    foe.origin=foe.position
    foe.target=hero
    foe.cooldown=0.0
    foe._process(.02)
    assert(is_equal_approx(foe.warning,.95))
    var anchor:Vector2=foe.global_position
    var marker:Vector2=foe.marked
    var hover:float=foe.hover_clock
    var fracture:float=foe.fracture_clock
    var shiver:float=foe.shiver_clock
    hero.global_position=Vector2(830,325)
    foe._process(.4)
    assert(foe.global_position==anchor and foe.marked==marker)
    assert(is_equal_approx(foe.hover_clock,hover))
    assert(foe.fracture_clock>fracture and foe.shiver_clock>shiver)
    foe._process(.43)
    assert(foe.global_position==anchor and foe.warning>0)
    hero._hurt_time=0.0
    hero.health=hero.max_health
    foe._process(.13)
    assert(foe.warning==0.0 and foe.global_position==anchor)
    assert(hero.health==hero.max_health and foe.rip_afterglow>0)
    foe._process(.12)
    assert(foe.global_position!=anchor)
    print("VOID REALITY RIP: STABLE 0.95S WARNING, LIVE SHARDS, DODGE AND RECOVERY: PASS")
    foe.warning=.45
    var second_anchor:Vector2=foe.global_position
    foe._process(.10)
    assert(foe.global_position==second_anchor)
    foe.health=100
    foe.take_damage(12)
    assert(foe.warning>0 and foe.global_position==second_anchor)
    foe._process(.36)
    assert(foe.warning==0 and foe.global_position==second_anchor)
    print("VOID REALITY RIP: BODY HIT DOES NOT MOVE COMMITTED TARGETING: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
