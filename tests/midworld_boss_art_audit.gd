extends SceneTree
## New artwork must not alter warnings, health and phase transitions.
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var specs:Array=[
        ["spore","queen","_draw_queen_anatomy",560.0],
        ["gravity","monarch","_draw_monarch_anatomy",610.0],
        ["library","author","_draw_author_anatomy",650.0]
    ]
    for spec in specs:
        var scene_name:String=spec[0]
        var property_name:String=spec[1]
        var art_method:String=spec[2]
        var hp:float=spec[3]
        var stage:Node2D=(load("res://%s.tscn"%scene_name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var boss:Node2D=stage.get(property_name)
        assert(boss!=null)
        boss.set_process(false)
        assert(boss.has_method(art_method))
        assert(boss.MAX_HEALTH==hp and boss.health==hp)
        boss.begin_entrance()
        for step in range(40):
            boss._process(.1)
        assert(boss.entrance_complete)
        boss.active=true
        boss.clock=1.9
        boss.warning=.4
        boss.phase=1
        boss.queue_redraw()
        await process_frame
        print("%s BOSS NEW ART AND ORIGINAL ENTRANCE: PASS"%scene_name.to_upper())
        boss.warning=0.0
        boss.take_damage(hp*.52)
        boss._process(.02)
        assert(boss.phase==2)
        assert(is_equal_approx(boss.health,hp*.48))
        boss.queue_redraw()
        await process_frame
        print("%s BOSS SECOND PHASE AND HEALTH PRESERVED: PASS"%scene_name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
