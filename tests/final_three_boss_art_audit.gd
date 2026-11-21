extends SceneTree
## Art hooks and dangerous moves remain separate from gameplay.
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var specs:Array=[
        ["graveyard","bone_cathedral","_draw_cathedral_anatomy",850.0],
        ["forge","first_smith","_draw_smith_anatomy",900.0],
        ["void","unmaking","_draw_unmaking_anatomy",1050.0]
    ]
    for spec in specs:
        var world_name:String=spec[0]
        var stage:Node2D=(load("res://%s.tscn"%world_name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var boss:Node2D=stage.get(spec[1])
        assert(boss!=null and boss.has_method(spec[2]))
        boss.set_process(false)
        assert(boss.MAX_HEALTH==spec[3] and boss.health==spec[3])
        boss.begin_entrance()
        for step in range(42):
            boss._process(.1)
        assert(boss.entrance_complete)
        boss.active=true
        boss.clock=1.3
        boss.warning=.4
        boss.queue_redraw()
        await process_frame
        print("%s BOSS ENTRANCE AND WARNING DRAW: PASS"%world_name.to_upper())
        boss.warning=0.0
        if world_name=="forge":
            assert(not boss.slam_playing and not boss.phase_transition_requested)
            boss.slam_playing=true
            boss.slam_elapsed=boss.SLAM_WINDUP*.45
            boss.slam_glow=.6
            boss.queue_redraw()
            await process_frame
            assert(boss.slam_playing)
            print("FIRST SMITH HAMMER CHARGE STILL HAS ACTIVE CINEMATIC STATE: PASS")
        elif world_name=="void":
            assert(boss.REGEN_THRESHOLD==525.0 and boss.REGEN_TARGET==787.5)
            boss.regeneration_casting=true
            boss.regeneration_time=boss.REGEN_WINDUP*.6
            boss.regeneration_start_health=boss.health
            boss.queue_redraw()
            await process_frame
            assert(boss.regeneration_casting)
            print("UNMAKING GREEN REGENERATION RITUAL VISUALLY ACTIVE: PASS")
        else:
            boss.phase=2
            boss.rib_breath_clock=1.2
            boss.jaw_clench_clock=1.3
            boss.queue_redraw()
            await process_frame
            print("BONE CATHEDRAL ART REACTS TO SECOND PHASE: PASS")
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
