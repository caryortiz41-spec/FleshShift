extends SceneTree
## Real desktop renderer + audio-device path; mute for automated testing.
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
    assert(DisplayServer.get_name()!="headless")
    assert(is_instance_valid(hero._super_sound_player))
    hero._super_sound_player.volume_db=-80.0
    for form in range(1,16):
        hero._form=form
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
        assert(hero._super_sound_player.stream is AudioStreamWAV)
        assert(hero._super_sound_player.stream.get_length()>.20)
        print("DISPLAY AUDIO SUPER %02d STREAM LOADED AND PLAYING: PASS" % form)
    hero._super_sound_player.stop()
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
