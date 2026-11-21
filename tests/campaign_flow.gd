extends SceneTree
## Headless integration check for each end-screen keyboard transition.
## Run from project root: godot4 --headless --path . --script res://tests/campaign_flow.gd
## This test writes progress. Caller must back up/restore the player's save.
const WORLD_SCENES := [
    "main","toybox","ocean","spore","gravity","library",
    "clockwork","mirror","sugar","graveyard","forge","void"
]
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var event:=InputEventKey.new()
    event.pressed=true
    event.keycode=KEY_ENTER
    event.physical_keycode=KEY_ENTER
    var level:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    # World I uses its own completion controller, not _show_end().
    level._had_boss=false
    level.progress["boss_defeated"]=true
    level._open_world_complete()
    assert(level._world_screen_open and paused)
    level._close_world_complete()
    await process_frame
    await process_frame
    assert(current_scene!=null and current_scene.scene_file_path=="res://toybox.tscn")
    print("FLOW I → II / LIVING WORLD COMPLETION: PASS")
    for i in range(1,WORLD_SCENES.size()-1):
        level=current_scene
        var next_scene:String="res://"+WORLD_SCENES[i+1]+".tscn"
        var origin:String=level.scene_file_path
        assert(origin=="res://"+WORLD_SCENES[i]+".tscn")
        if i==1:
            level._show_toybox_complete()
        else:
            level._show_end()
        assert(paused)
        level._unhandled_key_input(event)
        await process_frame
        await process_frame
        assert(not paused)
        assert(current_scene!=null and current_scene.scene_file_path==next_scene)
        print("FLOW %02d → %02d / ENTER END SCREEN: PASS" % [i+1,i+2])
    quit(0)
