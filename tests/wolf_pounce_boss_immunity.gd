extends SceneTree
## Wolf pounce must not consume a hit on an intangible boss.
const PROTECTED=preload("res://tests/phase_protected_boss_dummy.gd")
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero.global_position=Vector2(1800,490)
    hero._form=1
    hero._facing=1
    hero._wolf_pounce_facing=1
    for enemy in get_nodes_in_group("enemy"):
        enemy.remove_from_group("enemy")
    var boss:Node2D=PROTECTED.new()
    stage.add_child(boss)
    boss.global_position=Vector2(1900,490)
    var minion:Node2D=DUMMY.new()
    stage.add_child(minion)
    minion.global_position=Vector2(1980,490)
    hero._wolf_pounce_hits.clear()
    hero._wolf_pounce_sweep(Vector2(1800,500),Vector2(2010,500))
    assert(boss.hits==0)
    assert(boss not in hero._wolf_pounce_hits)
    assert(minion.hits==1 and minion in hero._wolf_pounce_hits)
    print("WOLF POUNCE SKIPS INTANGIBLE BOSS, STILL HITS MINION: PASS")
    boss.vulnerable=true
    hero._wolf_pounce_sweep(Vector2(1840,500),Vector2(1940,500))
    assert(boss.hits==1 and boss in hero._wolf_pounce_hits)
    hero._wolf_pounce_sweep(Vector2(1840,500),Vector2(1940,500))
    assert(boss.hits==1)
    print("SAME POUNCE HITS RETURNED BOSS EXACTLY ONCE: PASS")
    boss.vulnerable=false
    hero._wolf_pounce_hits.clear()
    hero._wolf_pounce_sweep(Vector2(1840,500),Vector2(1940,500))
    assert(boss.hits==1 and boss not in hero._wolf_pounce_hits)
    print("NEW POUNCE DURING PROTECTION CANNOT REGISTER FALSE HIT: PASS")
    quit(0)
