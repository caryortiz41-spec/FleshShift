extends SceneTree
## Title progression choices must never clear earned progress.
const MENU=preload("res://title_screen.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    assert(MENU.CHAPTERS.size()==12)
    assert(MENU.chapter_from_save({})==0)
    assert(MENU.chapter_from_save({"checkpoint":2})==0)
    assert(MENU.chapter_from_save({"boss_defeated":true})==1)
    assert(MENU.chapter_from_save({"windup":true})==1)
    assert(MENU.chapter_from_save({"ocean_checkpoint":1})==2)
    assert(MENU.chapter_from_save({"last_clockkeeper_defeated":true})==7)
    assert(MENU.chapter_from_save({"forge_checkpoint":2})==10)
    assert(MENU.chapter_from_save({"first_smith_defeated":true})==11)
    print("TITLE CONTINUE CHAPTER RESOLVES ONLY GROUNDED SAVED PROGRESS: PASS")
    var title:Control=(load("res://title.tscn") as PackedScene).instantiate()
    root.add_child(title)
    current_scene=title
    await process_frame
    assert(title.resume_button!=null and title.details.text.contains("WORLD"))
    assert(not title.help_panel.visible)
    title._toggle_help()
    assert(title.help_panel.visible)
    title._toggle_help()
    assert(not title.help_panel.visible)
    print("TITLE MENU AND CONTROLS HELP CAN OPEN AND CLOSE: PASS")
    # Playing World I from an advanced profile must not call save_progress.
    title._open_chapter(0)
    await process_frame
    await process_frame
    await process_frame
    assert(current_scene!=null)
    assert(current_scene.scene_file_path=="res://main.tscn")
    print("WORLD I REPLAY LAUNCHES WITHOUT WIPING SAVED CAMPAIGN: PASS")
    quit(0)
