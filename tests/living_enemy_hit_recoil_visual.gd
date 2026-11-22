extends SceneTree
## Render three Living World creature hit poses on the actual GPU.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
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
    stage.player.global_position=Vector2(2800,485)
    var folder:String="res://qa/screenshots/living_hit_recoil"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for creature_kind in range(3):
        var creature:CharacterBody2D=(load("res://enemy.gd") as GDScript).new()
        creature.kind=creature_kind
        stage.add_child(creature)
        creature.set_physics_process(false)
        creature.global_position=Vector2(2940,485)
        creature.max_health=200
        creature.health=200
        for pose in ["idle","heavy","crushing"]:
            creature._recoil_time=0
            creature._hit_flash=0
            if pose!="idle":
                creature.take_damage(35 if pose=="heavy" else 72)
            creature.queue_redraw()
            camera.reset_smoothing()
            for i in range(3):await process_frame
            var capture:Image=root.get_viewport().get_texture().get_image()
            assert(capture!=null and capture.get_width()>=640)
            var path:String="%s/kind_%d_%s.png" % [folder,creature_kind,pose]
            assert(capture.save_png(ProjectSettings.globalize_path(path))==OK)
            print("LIVING CREATURE %d %s RECOIL GPU FRAME: PASS" % [creature_kind,pose.to_upper()])
        creature.queue_free()
        await process_frame
    quit(0)
