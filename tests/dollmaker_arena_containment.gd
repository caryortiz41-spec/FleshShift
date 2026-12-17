extends SceneTree
## The World II boss must remain on the actual final ground, never the pit.
const BOSS=preload("res://dollmaker.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var doll:CharacterBody2D=stage.dollmaker
    if not is_instance_valid(doll):
        stage._spawn_dollmaker()
        doll=stage.dollmaker
    assert(doll!=null and doll.get_script()==BOSS)
    assert(BOSS.ARENA_LEFT>=3875.0+32.0)
    assert(BOSS.ARENA_RIGHT<=4200.0-32.0)
    doll.set_physics_process(false)
    doll.begin_entrance()
    doll._advance_entrance(BOSS.ENTRANCE_DURATION)
    doll.encounter_active=true
    stage.player.global_position=Vector2(3690,470)
    doll.global_position=Vector2(3913,464)
    doll._attack_timer=0.0
    # A leftward committed chase used to walk off the 3875px platform edge.
    for step in range(48):
        doll._physics_process(.016)
        await physics_frame
        assert(doll.global_position.x>=BOSS.ARENA_LEFT-0.01)
        assert(doll.global_position.x<=BOSS.ARENA_RIGHT+0.01)
        assert(doll.global_position.y<530.0)
    print("DOLLMAKER: LEFT PURSUIT REMAINS ON SOLID FINAL ARENA FLOOR: PASS")
    stage.player.global_position=Vector2(4185,475)
    doll.global_position=Vector2(4163,464)
    doll._attack_timer=0.0
    for step in range(48):
        doll._physics_process(.016)
        await physics_frame
        assert(doll.global_position.x<=BOSS.ARENA_RIGHT+0.01)
        assert(doll.global_position.y<530.0)
    print("DOLLMAKER: RIGHT PURSUIT STAYS INSIDE ARENA: PASS")
    doll.health=35.0
    doll.take_damage(40.0)
    assert(not is_instance_valid(doll) or doll.is_queued_for_deletion())
    print("DOLLMAKER: BOSS REMAINS DEFEATABLE: PASS")
    quit(0)
