extends SceneTree
## A failed late-world boss attempt returns to the saved final checkpoint
## with full fresh boss health and no stale phase/cast timers.
## Save-changing test; caller must back up/restore player progress.
const PROGRESS=preload("res://progress.gd")
const STAGES=["spore","gravity","library","clockwork","mirror",
    "sugar","graveyard","forge","void"]
const BOSSES=["queen","monarch","author","clockkeeper","other_self",
    "confectioner","bone_cathedral","first_smith","unmaking"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for i in STAGES.size():
        var world:String=STAGES[i]
        var save:Dictionary=PROGRESS.load_progress()
        save[world+"_checkpoint"]=4
        assert(PROGRESS.save_progress(save)==OK)
        var stage:Node2D=(load("res://"+world+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        assert(stage._checkpoint==4)
        assert(stage.player.respawned.get_connections().size()==1)
        # First check ordinary corridor deaths do not replace the scene.
        stage.player._respawn_after_defeat()
        await process_frame
        assert(current_scene==stage)
        var boss:Node2D=stage.get(BOSSES[i]) as Node2D
        assert(is_instance_valid(boss),world)
        boss.health=boss.MAX_HEALTH*.31
        boss.warning=.7
        stage._boss_started=true
        # A defeated boss must not be resurrected if the player later falls.
        stage._boss_dead=true
        stage.player._respawn_after_defeat()
        await process_frame
        assert(current_scene==stage)
        stage._boss_dead=false
        stage.player._respawn_after_defeat()
        await process_frame
        await process_frame
        await process_frame
        var retry:Node2D=current_scene
        assert(retry!=null and retry!=stage,world)
        retry.set_process(false)
        retry.player.set_physics_process(false)
        assert(retry.scene_file_path=="res://"+world+".tscn")
        assert(retry._checkpoint==4)
        assert(retry.player.global_position.distance_to(retry.CHECKPOINTS[4])<12)
        var fresh:Node2D=retry.get(BOSSES[i]) as Node2D
        assert(is_equal_approx(fresh.health,fresh.MAX_HEALTH),world)
        assert(fresh.warning<=0.0 and not fresh.active)
        assert(not retry._boss_started)
        assert(int(PROGRESS.load_progress()[world+"_checkpoint"])==4)
        print("%s BOSS FAIL: FULL HEALTH, FRESH TELEGRAPHS, SAME SAVED CHECKPOINT: PASS" % world.to_upper())
        current_scene=null
        retry.queue_free()
        await process_frame
    print("ALL NINE LATE-WORLD BOSS RETRIES RESET CLEANLY: PASS")
    quit(0)
