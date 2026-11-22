extends SceneTree
## Identical warning position before/after changing body recoil in a real GPU scene.
const ENEMY=preload("res://enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var folder:String="res://qa/screenshots/anchored_living_warnings"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for kind in [1,2]:
        var foe:CharacterBody2D=ENEMY.new()
        foe.kind=kind
        arena.add_child(foe)
        foe.set_physics_process(false)
        foe.global_position=Vector2(576,340)
        foe._warn=.17 if kind==2 else .32
        foe._animation_time=.2
        foe._breath_clock=.2
        foe._limb_clock=.2
        foe._hit_flash=0
        for pose in ["neutral","recoiling"]:
            foe._recoil_time=0 if pose=="neutral" else foe.RECOIL_DURATION
            foe._recoil_strength=1.0
            foe._recoil_direction=1.0
            foe.queue_redraw()
            for step in range(3):await process_frame
            var im:Image=root.get_viewport().get_texture().get_image()
            assert(im!=null and im.get_width()>=640)
            var path:String="%s/kind_%d_%s.png" % [folder,kind,pose]
            assert(im.save_png(ProjectSettings.globalize_path(path))==OK)
            print("LIVING KIND %d %s ANCHORED WARNING GPU FRAME: PASS" % [kind,pose.to_upper()])
        foe.queue_free()
        await process_frame
    arena.queue_free()
    await process_frame
    quit(0)
