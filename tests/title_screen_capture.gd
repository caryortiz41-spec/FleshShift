extends SceneTree
## One captured native 1152x648 title frame for design review.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var title:Control=(load("res://title.tscn") as PackedScene).instantiate()
    root.add_child(title)
    current_scene=title
    assert(title.get_script()!=null and title.has_method("_continue_game"))
    assert(title.TITLE_PAINTING!=null and title.TITLE_LOGO!=null)
    for i in range(6):await process_frame
    var shot:Image=root.get_viewport().get_texture().get_image()
    assert(shot.get_width()==1152 and shot.get_height()==648)
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa/screenshots"))
    assert(shot.save_png(ProjectSettings.globalize_path("res://qa/screenshots/title.png"))==OK)
    print("TITLE SCREEN 1152x648 RENDER: PASS")
    quit(0)
