extends SceneTree
## Parasite mutations change target selection, reach and siphon healing.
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
    hero._form=4
    hero._facing=1
    hero.global_position=Vector2(300,490)
    # Isolate target selection from the level's unrelated existing foes.
    for existing in get_nodes_in_group("enemy"):
        existing.remove_from_group("enemy")
    var targets:Array=[]
    for x in [390.0,435.0,490.0]:
        var dummy:=DUMMY.new()
        stage.add_child(dummy)
        dummy.global_position=Vector2(x,490)
        targets.append(dummy)
    var behind:=DUMMY.new()
    stage.add_child(behind)
    behind.global_position=Vector2(230,490)
    hero.parasite_stage=1
    hero._parasite_tendril_attack()
    assert(targets[0].hits==1 and targets[1].hits==0 and targets[2].hits==0)
    assert(is_equal_approx(targets[0].received,27.0))
    assert(hero._parasite_lash_stage==1)
    print("AWAKENING FOCUSES ONE SHORT-RANGE TARGET: PASS")
    hero.parasite_stage=2
    hero._parasite_tendril_attack()
    assert(targets[0].hits==2 and targets[1].hits==1 and targets[2].hits==0)
    assert(is_equal_approx(targets[1].received,33.0))
    print("MUTATION BRANCHES INTO TWO TARGETS: PASS")
    hero.parasite_stage=3
    hero.health=40.0
    hero._parasite_tendril_attack()
    assert(targets[0].hits==3 and targets[1].hits==2 and targets[2].hits==1)
    assert(is_equal_approx(targets[2].received,39.0))
    assert(is_equal_approx(hero.health,52.0))
    assert(behind.hits==0)
    print("ASCENSION HITS THREE AND SIPHONS 12 HP, NEVER HITS BEHIND: PASS")
    hero.health=hero.max_health-2
    hero._parasite_tendril_attack()
    assert(is_equal_approx(hero.health,hero.max_health))
    print("SIPHON RECOVERY CANNOT EXCEED MAX HEALTH: PASS")
    quit(0)
