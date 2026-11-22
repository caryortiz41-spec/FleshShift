extends SceneTree
## GPU renders compare three distinct shared impact strengths in a real stage.
const FX=preload("res://combat_impact_fx.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var scene:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(scene)
    current_scene=scene
    await process_frame
    scene.set_process(false)
    scene.player.set_physics_process(false)
    scene.player.global_position=Vector2(2800,490)
    var cam:Camera2D=null
    for child in scene.player.get_children():
        if child is Camera2D:cam=child
    assert(cam!=null)
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    cam.reset_smoothing()
    var folder:String="res://qa/screenshots/impact_tiers"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    var source:=Node2D.new()
    scene.add_child(source)
    source.global_position=scene.player.global_position+Vector2(120,-30)
    for case in [
        {"name":"light","damage":14.0,"tier":0},
        {"name":"heavy","damage":46.0,"tier":1},
        {"name":"crushing","damage":95.0,"tier":2}
    ]:
        var effect:Node2D=FX.spawn(source,case["damage"],1.2,Color("fbc991"))
        assert(effect.hit_tier==case["tier"])
        effect.set_process(false)
        effect.elapsed=.12
        effect.queue_redraw()
        for i in range(3):await process_frame
        var screenshot:Image=root.get_viewport().get_texture().get_image()
        assert(screenshot!=null and screenshot.get_width()>=640)
        assert(screenshot.save_png(ProjectSettings.globalize_path(
            folder+"/"+String(case["name"])+".png"))==OK)
        print("IMPACT %s REAL GPU RENDER: PASS" % String(case["name"]).to_upper())
        effect.queue_free()
        await process_frame
    current_scene=null
    scene.queue_free()
    await process_frame
    quit(0)
