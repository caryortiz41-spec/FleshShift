extends SceneTree
## Long chapter/boss hints must wrap without spilling into the playfield.
const CHAPTERS=["library","clockwork"]
const LONG_HINTS=[
    "THE PAGES ARE WRITING THEIR OWN AUTHOR... THE UNWRITTEN AUTHOR DESCENDS!",
    "THE LAST CLOCKKEEPER / DODGE GOLDEN CLOCK SNARE / J ATTACK / L SUPER"
]
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    for index in range(CHAPTERS.size()):
        var name:String=CHAPTERS[index]
        var stage:Node2D=(load("res://%s.tscn"%name) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var hint:Label=stage.status_label
        var ability:Label=stage.ability_label
        assert(hint!=null and ability!=null)
        assert(hint.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART)
        assert(ability.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART)
        assert(hint.size.x>=390 and hint.size.x<=440)
        assert(hint.position==Vector2(18,145))
        assert(hint.get_theme_font_size("font_size")==12)
        assert(ability.get_theme_font_size("font_size")==11)
        var panel:PanelContainer=_find_hud_panel(stage)
        assert(panel!=null)
        var style:StyleBox=panel.get_theme_stylebox("panel")
        assert(style is StyleBoxFlat and style.bg_color.a>=.85)
        print("%s COMPACT PANEL AND WRAPPED STATUS: PASS"%name.to_upper())
        hint.text=LONG_HINTS[index]+" / ATTACK, DODGE, AND WATCH THE GROUND"
        ability.text="CHRONO PHANTOM / L TIME FRACTURE / FRACTURED CLOCK ZONES"
        await process_frame
        print("%s HINT WRAPPED LINES: %d"%[name.to_upper(),hint.get_line_count()])
        assert(hint.get_line_count()>=2)
        assert(hint.get_line_count()<=4)
        assert(hint.size.y>=hint.get_minimum_size().y)
        assert(hint.position.y>=panel.position.y+panel.size.y)
        print("%s LONG BOSS WARNING WRAPS BELOW HUD: PASS"%name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
func _find_hud_panel(node:Node)->PanelContainer:
    for child in node.get_children():
        if child is CanvasLayer:
            for grandchild in child.get_children():
                if grandchild is PanelContainer:
                    return grandchild
    return null
