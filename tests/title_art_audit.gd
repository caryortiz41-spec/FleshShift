extends SceneTree
## Confirm the first production-art asset is actually imported and displayed.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Control=(load("res://title.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    assert(stage.TITLE_PAINTING!=null)
    assert(stage.TITLE_PAINTING.get_width()==1152)
    assert(stage.TITLE_PAINTING.get_height()==648)
    print("TITLE BACKGROUND IMPORTED AT NATIVE GAME RESOLUTION: PASS")
    assert(stage.TITLE_LOGO!=null)
    assert(stage.TITLE_LOGO.get_width()==575)
    assert(stage.TITLE_LOGO.get_height()==85)
    var logos:int=0
    for child in stage.get_children():
        if child is TextureRect and child.texture==stage.TITLE_LOGO:
            logos+=1
    assert(logos==1)
    print("ORIGINAL METAL WORDMARK DISPLAYED IN MENU: PASS")
    var img:Image=stage.TITLE_PAINTING.get_image()
    var a:Color=img.get_pixel(180,310)
    var b:Color=img.get_pixel(900,330)
    assert(absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.075)
    assert(stage.resume_button!=null and not stage._resuming)
    print("ILLUSTRATED BACKGROUND VARIES ACROSS COMPOSITION; MENU ACTIVE: PASS")
    quit(0)
