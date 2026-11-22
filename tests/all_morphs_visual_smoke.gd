extends SceneTree
## Render each morph's basic attack in a real chapter scene.
const STAGES=["main","main","main","main","main","toybox","ocean","spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
const FNAME=["human","wolf","golem","phoenix","parasite","windup","leviathan","spore","gravity","ink","chrono","mirror","glutton","bone","molten","chimera"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var path:String="res://qa/screenshots/morph_combat"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
    for form in range(16):
        var scene:Node2D=(load("res://"+STAGES[form]+".tscn") as PackedScene).instantiate()
        root.add_child(scene)
        current_scene=scene
        await process_frame
        scene.set_process(false)
        scene.player.set_physics_process(false)
        var hero:CharacterBody2D=scene.player
        hero._form=form
        hero._facing=1
        # Ocean is a tall ascent with x bounded to 1280, not a horizontal run.
        hero.global_position=Vector2(620,-900) if form==6 else Vector2(3400,490)
        var camera:Camera2D=null
        for node in hero.get_children():
            if node is Camera2D:
                camera=node
        assert(camera!=null)
        camera.limit_left=-10000
        camera.limit_right=10000
        camera.position_smoothing_enabled=false
        camera.make_current()
        match form:
            0:hero._human_morning_star_attack()
            1:hero._start_wolf_pounce()
            2,5:hero._launch_signature_basic()
            3:hero._launch_phoenix_feathers()
            4:hero._parasite_tendril_attack()
            6:hero._launch_leviathan_pressure()
            7:hero._throw_spore_pod()
            8:hero._cast_gravity_well()
            9:hero._cast_ink_fissure()
            10:hero._cast_chrono_echo()
            11:hero._cast_mirror_prism()
            12:hero._start_glutton_chomp()
            13:hero._raise_bone_spikes()
            14:hero._slam_molten_hammer()
            15:hero._chimera_triad_attack()
        # Tick enough frames for first-hit animations and delayed effects.
        for frame in range(9):
            await process_frame
        var shot:Image=root.get_viewport().get_texture().get_image()
        assert(shot!=null and shot.get_width()>200 and shot.get_height()>200)
        var colors:Dictionary={}
        for y in range(100,shot.get_height()-75,40):
            for x in range(110,shot.get_width()-100,47):
                colors[shot.get_pixel(x,y).to_rgba32()]=true
        assert(colors.size()>17)
        assert(shot.save_png(ProjectSettings.globalize_path("%s/%02d_%s.png" % [path,form,FNAME[form]]))==OK)
        print("%02d %s VISUAL PASS: %d sampled colors" % [form,FNAME[form].to_upper(),colors.size()])
        current_scene=null
        scene.queue_free()
        await process_frame
    quit(0)
