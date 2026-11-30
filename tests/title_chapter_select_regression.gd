extends SceneTree
## Only genuinely unlocked chapters may be selected; selection never edits saves.
## Test changes progress; outer QA runner backs up and restores it.
const PROGRESS=preload("res://progress.gd")
const TITLE=preload("res://title_screen.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var save:Dictionary=PROGRESS.load_progress()
    for key in TITLE.CHECKPOINTS:save[key]=0
    for key in TITLE.VICTORIES:save[key]=false
    for key in TITLE.REWARDS:save[key]=false
    save["world_complete"]=false
    assert(PROGRESS.save_progress(save)==OK)
    var stage:Control=(load("res://title.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    assert(stage.chapter_buttons.size()==12)
    assert(stage.resume_chapter==0)
    for i in 12:assert(stage.chapter_buttons[i].disabled==(i>0))
    stage._toggle_chapter_select()
    assert(stage.chapter_panel.visible and not stage.help_panel.visible)
    await process_frame
    assert(stage.chapter_buttons[0].has_focus())
    stage._toggle_help()
    assert(stage.help_panel.visible and not stage.chapter_panel.visible)
    stage._toggle_chapter_select()
    assert(stage.chapter_panel.visible and not stage.help_panel.visible)
    stage._toggle_chapter_select()
    assert(not stage.chapter_panel.visible)
    current_scene=null
    stage.queue_free()
    await process_frame
    print("NEW SAVE: ONLY WORLD I ACCESSIBLE, CHAPTER/HELP PANELS EXCLUSIVE: PASS")
    save["sugar_checkpoint"]=2
    assert(PROGRESS.save_progress(save)==OK)
    stage=(load("res://title.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    assert(stage.resume_chapter==8)
    for i in 12:assert(stage.chapter_buttons[i].disabled==(i>8))
    stage._toggle_chapter_select()
    assert(stage.chapter_panel.visible)
    await process_frame
    assert(stage.chapter_buttons[8].has_focus())
    assert(stage._close_overlay())
    await process_frame
    assert(not stage.chapter_panel.visible)
    assert(stage.chapter_select_button.has_focus())
    stage._toggle_chapter_select()
    await process_frame
    assert(stage.chapter_buttons[8].has_focus())
    assert(not stage.chapter_buttons[3].disabled)
    assert(stage.chapter_buttons[9].disabled)
    stage._open_chapter(9)
    assert(not stage._resuming)
    assert(current_scene==stage)
    stage._open_chapter(3)
    await process_frame
    await process_frame
    await process_frame
    assert(current_scene.scene_file_path=="res://spore.tscn")
    assert(int(PROGRESS.load_progress()["sugar_checkpoint"])==2)
    print("ADVANCED SAVE: REPLAY WORLD IV WITHOUT ERASING WORLD IX PROGRESS: PASS")
    quit(0)
