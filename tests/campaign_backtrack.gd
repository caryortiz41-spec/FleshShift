extends SceneTree
## Exercise all actual ESC end-card handlers from the final world backwards.
## The current user save must be backed up/restored by the calling shell.
const SCENES := [
    "main","toybox","ocean","spore","gravity","library",
    "clockwork","mirror","sugar","graveyard","forge","void"
]
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var escape:=InputEventKey.new()
    escape.pressed=true
    escape.keycode=KEY_ESCAPE
    escape.physical_keycode=KEY_ESCAPE
    var stage:Node2D
    for i in range(SCENES.size()-1,1,-1):
        stage=(load("res://"+SCENES[i]+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage._show_end()
        assert(paused)
        stage._unhandled_key_input(escape)
        await process_frame
        await process_frame
        assert(not paused)
        var expected:String="res://"+SCENES[i-1]+".tscn"
        assert(current_scene!=null and current_scene.scene_file_path==expected)
        print("BACK %02d → %02d / ESC END SCREEN: PASS" % [i+1,i])
    stage=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage._show_toybox_complete()
    assert(paused and stage._preview_overlay!=null)
    stage._unhandled_key_input(escape)
    assert(not paused and stage._preview_overlay==null)
    assert(current_scene.scene_file_path=="res://toybox.tscn")
    assert(not stage.player.transport_locked)
    print("BACK WORLD II / ESC CANCELS GATE AND RESTORES CONTROL: PASS")
    quit(0)
