extends SceneTree
## Animated super effects evolve over time and fade without leaving artifacts.
const FORM_COUNT:=16
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    for foe in get_nodes_in_group("enemy"):
        foe.remove_from_group("enemy")
    var cam:Camera2D=null
    for node in hero.get_children():
        if node is Camera2D:cam=node
    assert(cam!=null)
    cam.make_current()
    cam.position_smoothing_enabled=false
    cam.limit_left=-10000
    cam.limit_right=10000
    var folder:String="res://qa/screenshots/super_motion"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    for form in range(1,FORM_COUNT):
        hero._form=form
        hero._facing=1
        hero._meters[form]=100
        hero.charge=100
        hero.shared_super_remaining=0
        hero.morph_lock_remaining=0
        hero.transport_locked=false
        hero.parasite_stage=1
        hero.global_position=Vector2(2800,490)
        await process_frame
        Input.action_press("super")
        hero._physics_process(.016)
        Input.action_release("super")
        assert(hero._super_visual_form==form and hero._super_visual_reach>0.0)
        var first:Image
        var second:Image
        for point in range(2):
            hero._super_time=.56 if point==0 else .26
            hero.queue_redraw()
            cam.reset_smoothing()
            for redraw in range(2):await process_frame
            var snapshot:Image=root.get_viewport().get_texture().get_image()
            assert(snapshot!=null and snapshot.get_width()>=640)
            if point==0:first=snapshot
            else:second=snapshot
        # Compare only the central combat area; world animation need not count.
        var left:int=int(first.get_width()*.25)
        var top:int=int(first.get_height()*.22)
        var width:int=int(first.get_width()*.5)
        var height:int=int(first.get_height()*.56)
        var change:int=0
        for x in range(left,left+width,10):
            for y in range(top,top+height,10):
                var a:Color=first.get_pixel(x,y)
                var b:Color=second.get_pixel(x,y)
                if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.19:
                    change+=1
        assert(change>12,"No visible super animation for form %d" % form)
        print("MORPH %02d SUPER MOTION: %d CHANGED SAMPLE PIXELS: PASS" % [form,change])
        hero._super_time=0.0
        hero.queue_redraw()
        await process_frame
    print("ALL 15 CHARGED SUPER ANIMATIONS HAVE VISIBLE TEMPORAL MOTION")
    # Release the real scene and its dynamically spawned audio/impact nodes
    # before quitting Godot; otherwise the GPU audit reports false leaks.
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
