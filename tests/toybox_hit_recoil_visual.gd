extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var camera:Camera2D=null
    for child in stage.player.get_children():
        if child is Camera2D:camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    stage.player.global_position=Vector2(2600,490)
    var folder:String="res://qa/screenshots/toybox_hit_recoil"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for creature_kind in range(2):
        var toy:CharacterBody2D=load("res://toybox_enemy.gd").new()
        toy.kind=creature_kind
        stage.add_child(toy)
        toy.set_physics_process(false)
        toy.global_position=Vector2(2740,490)
        toy.max_health=200
        toy.health=200
        for pose in ["idle","heavy","crushing"]:
            toy._hit_reaction_time=0
            toy._hit_flash=0
            if pose!="idle":toy.take_damage(40 if pose=="heavy" else 72)
            toy.queue_redraw()
            camera.reset_smoothing()
            for frame in range(3):await process_frame
            var shot:Image=root.get_viewport().get_texture().get_image()
            assert(shot!=null and shot.get_width()>=640)
            assert(shot.save_png(ProjectSettings.globalize_path(
                "%s/toy_%d_%s.png" % [folder,creature_kind,pose]))==OK)
            print("TOYBOX TYPE %d %s RECOIL GPU FRAME: PASS" % [creature_kind,pose.to_upper()])
        toy.queue_free()
        await process_frame
    quit(0)
