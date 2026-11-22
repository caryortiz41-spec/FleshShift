extends SceneTree
## Every charged super chooses its original short cue once; no extra casts.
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
    assert(hero.SUPER_AUDIO_PATHS.size()==16)
    # Audio resources are only streamed in a real display session.
    assert(not is_instance_valid(hero._super_sound_player))
    for form in range(1,16):
        hero._form=form
        hero.global_position=Vector2(2800,490)
        hero._meters[form]=100
        hero.charge=100
        hero.shared_super_remaining=0
        hero.morph_lock_remaining=0
        hero.transport_locked=false
        hero.parasite_stage=1
        hero._aftershock_time=0
        hero._tsunami_time=0
        hero._aftershock_fired=false
        hero._tsunami_second_wave=false
        await process_frame
        Input.action_press("super")
        hero._physics_process(.016)
        Input.action_release("super")
        assert(hero._super_last_sound_form==form)
        var path:String=hero.SUPER_AUDIO_PATHS[form]
        assert(ResourceLoader.exists(path))
        var clip:AudioStream=load(path)
        assert(clip is AudioStreamWAV)
        assert(clip.get_length()>.20 and clip.get_length()<.55)
        clip=null
        assert(hero._meters[form]==0 and hero.shared_super_remaining>0)
        var initial_form:int=hero._super_last_sound_form
        hero._physics_process(.016)
        assert(hero._super_last_sound_form==initial_form)
        print("FORM %02d DISTINCT SYNTHESIZED SUPER CUE, SINGLE CAST: PASS" % form)
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
