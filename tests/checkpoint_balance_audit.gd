extends SceneTree
## Healing and safe checkpoint-before-boss sequencing in expanded worlds.
## The caller must back up and restore user:// progress.
const PROGRESS=preload("res://progress.gd")
const STAGES=["main","toybox","ocean","spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in STAGES:
        var saved:Dictionary=PROGRESS.load_progress()
        var save_key:String="checkpoint" if name=="main" else name+"_checkpoint"
        saved[save_key]=0
        assert(PROGRESS.save_progress(saved)==OK)
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        if name=="library":
            stage._intro_active=false
            stage._spit_flight=0
            stage.player.transport_locked=false
        var checkpoints:Array=stage.CHECKPOINT_POSITIONS if name=="main" else (stage.TOYBOX_CHECKPOINTS if name=="toybox" else stage.CHECKPOINTS)
        var early:int=1 if name=="toybox" else 3
        var late:int=2 if name=="toybox" else 4
        var player:CharacterBody2D=stage.player
        var start_health:float=player.max_health*.35
        player.health=start_health
        player.global_position=checkpoints[early]
        stage._process(.016)
        assert(is_equal_approx(player.health,start_health+player.max_health*.2))
        assert(player._spawn==checkpoints[early])
        player.global_position=checkpoints[late]
        stage._process(.016)
        assert(is_equal_approx(player.health,start_health+player.max_health*.4))
        assert(player._spawn==checkpoints[late])
        var health_after:float=player.health
        stage._process(.016)
        assert(is_equal_approx(player.health,health_after))
        var latest:Dictionary=PROGRESS.load_progress()
        assert(int(latest[save_key])==late)
        if name=="toybox":
            assert(not stage._boss_intro)
        elif name=="main" or name=="ocean":
            assert(not stage._boss_intro_started)
        else:
            assert(not stage._boss_started)
        print("%s: TWO 20%% HEALS, NO REPEAT, LAST CHECKPOINT BEFORE BOSS: PASS" % name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
