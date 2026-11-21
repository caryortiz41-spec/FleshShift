extends SceneTree
## Boss visuals must retain their entrance, health and warning states.
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var specs:Array=[
        ["clockwork","clockkeeper","_draw_clockkeeper_anatomy",700.0],
        ["mirror","other_self","_draw_other_self_anatomy",740.0],
        ["sugar","confectioner","_draw_confectioner_anatomy",790.0]
    ]
    for entry in specs:
        var name:String=entry[0]
        var stage:Node2D=(load("res://%s.tscn"%name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var boss:Node2D=stage.get(entry[1])
        assert(boss!=null)
        boss.set_process(false)
        assert(boss.has_method(entry[2]))
        assert(boss.MAX_HEALTH==entry[3] and boss.health==entry[3])
        boss.begin_entrance()
        for i in range(39):
            boss._process(.1)
        assert(boss.entrance_complete)
        boss.active=true
        boss.clock=2.2
        boss.warning=.4
        boss.queue_redraw()
        await process_frame
        print("%s BOSS ENTRANCE, ART AND TELEGRAPH: PASS"%name.to_upper())
        boss.warning=0
        boss.take_damage(float(entry[3])*.53)
        boss._process(.02)
        assert(boss.phase==2)
        assert(is_equal_approx(boss.health,float(entry[3])*.47))
        boss.queue_redraw()
        await process_frame
        print("%s BOSS PHASE TWO HEALTH UNCHANGED: PASS"%name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
