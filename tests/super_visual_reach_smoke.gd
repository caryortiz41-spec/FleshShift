extends SceneTree
## GPU proof: Wolf's forward burst versus wider Phoenix and Chimera supers.
const CASES=[
    {"form":1,"label":"wolf_forward","reach":230.0},
    {"form":3,"label":"phoenix_radial","reach":265.0},
    {"form":8,"label":"gravity_orbits","reach":355.0},
    {"form":10,"label":"chrono_clock","reach":400.0},
    {"form":15,"label":"chimera_arena","reach":550.0}]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    var camera:Camera2D=null
    for node in hero.get_children():
        if node is Camera2D:
            camera=node
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    var folder:String="res://qa/screenshots/super_reach"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for item in CASES:
        hero._form=int(item["form"])
        hero._facing=1
        hero.global_position=Vector2(2800,490)
        hero._meters[hero._form]=100
        hero.charge=100
        hero.shared_super_remaining=0
        hero.morph_lock_remaining=0
        hero.transport_locked=false
        hero.parasite_stage=1
        await process_frame
        Input.action_press("super")
        hero._physics_process(.016)
        Input.action_release("super")
        assert(is_equal_approx(hero._super_visual_reach,float(item["reach"])))
        assert(hero._super_visual_form==int(item["form"]))
        hero._super_time=.51
        hero.queue_redraw()
        camera.reset_smoothing()
        for tick in range(3):await process_frame
        var image:Image=root.get_viewport().get_texture().get_image()
        assert(image!=null and image.get_width()>=640)
        var path:String=folder+"/"+String(item["label"])+".png"
        assert(image.save_png(ProjectSettings.globalize_path(path))==OK)
        print("SUPER %s %.0fPX ACTUAL RENDER: PASS" % [String(item["label"]).to_upper(),hero._super_visual_reach])
    quit(0)
