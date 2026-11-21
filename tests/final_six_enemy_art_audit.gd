extends SceneTree
## Enemy art must not alter their attack signals, health or warning state.
func _initialize()->void:
    call_deferred("_run")

func _run()->void:
    var worlds:Array=[
        ["clockwork","clockwork_enemy",100.0,"_draw_gear_details"],
        ["mirror","mirror_enemy",92.0,"_draw_mirror_details"],
        ["sugar","sugar_enemy",78.0,"_draw_sugar_details"],
        ["graveyard","bone_enemy",115.0,"_draw_bone_details"],
        ["forge","forge_enemy",120.0,"_draw_forge_details"],
        ["void","void_enemy",135.0,"_draw_void_details"]
    ]
    for entry in worlds:
        var name:String=entry[0]
        var group:String=entry[1]
        var health:float=entry[2]
        var draw_method:String=entry[3]
        var stage:Node2D=(load("res://%s.tscn"%name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var foes:Array=get_nodes_in_group(group)
        assert(not foes.is_empty())
        var foe:Node2D=foes[0]
        foe.set_process(false)
        assert(foe.max_health==health and foe.health==health)
        assert(foe.has_method(draw_method))
        assert(foe.has_signal("defeated"))
        foe.queue_redraw()
        await process_frame
        print("%s ORIGINAL ENEMY STATS AND NEW ART VERIFIED: PASS"%name.to_upper())
        if name=="clockwork":
            var numeral:Node2D=null
            for enemy in foes:
                if enemy.numeral_enemy:
                    numeral=enemy
                    break
            assert(numeral!=null and numeral.has_method("_draw_numeral_details"))
            numeral.set_process(false)
            numeral.warning=.3
            numeral.queue_redraw()
            await process_frame
            print("CLOCKWORK NUMERAL SHAPE AND WARNING STATE: PASS")
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
