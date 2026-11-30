extends SceneTree
## Retry integration for Living, Toybox, Ocean; includes saved-victory rematches.
## Changes progress during test; parent QA runner backs up/restores save.
const PROGRESS=preload("res://progress.gd")
const WORLDS=["main","toybox","ocean"]
const VICTORIES=["boss_defeated","dollmaker_defeated","skywhale_defeated"]
const CHECKPOINT_KEYS=["checkpoint","toybox_checkpoint","ocean_checkpoint"]
const INDEX=[4,2,4]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for i in WORLDS.size():
        for replay in [false,true]:
            var world:String=WORLDS[i]
            var save:Dictionary=PROGRESS.load_progress()
            save[VICTORIES[i]]=replay
            save[CHECKPOINT_KEYS[i]]=INDEX[i]
            save["world_complete"]=false
            assert(PROGRESS.save_progress(save)==OK)
            var stage:Node2D=(load("res://"+world+".tscn") as PackedScene).instantiate()
            root.add_child(stage)
            current_scene=stage
            await process_frame
            stage.set_process(false)
            stage.player.set_physics_process(false)
            assert(stage.player.respawned.get_connections().size()==1,world)
            # A corridor death is an instant respawn with no scene reset.
            stage.player._respawn_after_defeat()
            await process_frame
            assert(current_scene==stage,world)
            # Stage an encounter. First two worlds have explicit rematch flow.
            if replay and world=="main":stage._replay_boss()
            if replay and world=="toybox":stage._replay_dollmaker()
            var boss:Node2D=_boss(stage,world)
            assert(is_instance_valid(boss),world)
            var maximum:float=_max_hp(boss,world)
            boss.health=maximum*.34
            if world=="main":
                stage._boss_intro_started=true
                stage._had_boss=true
            elif world=="toybox":
                stage._boss_intro=true
                stage._boss_in_fight=true
            else:
                stage._boss_intro_started=true
                stage._boss_dead=false
            # A boss victory should never be undone by falling afterward.
            if world=="main":stage._had_boss=false
            elif world=="toybox":stage._boss_in_fight=false
            else:stage._boss_dead=true
            stage.player._respawn_after_defeat()
            await process_frame
            assert(current_scene==stage,world)
            if world=="main":stage._had_boss=true
            elif world=="toybox":stage._boss_in_fight=true
            else:stage._boss_dead=false
            stage.player._respawn_after_defeat()
            await process_frame
            await process_frame
            await process_frame
            var retry:Node2D=current_scene
            assert(is_instance_valid(retry),world)
            retry.set_process(false)
            retry.player.set_physics_process(false)
            if replay and world!="ocean":
                # Saved victory remains, but the temporary rematch respawns
                # in-place with an untouched boss and uncommitted progress.
                assert(retry==stage,world)
                assert(_boss(retry,world)!=boss,world)
            else:
                assert(retry!=stage,world)
            var saved_point:Vector2=_checkpoint(retry,world)
            assert(retry.player._spawn==saved_point,world)
            # Physics may have advanced the freshly loaded scene a few frames
            # by the time the async scene replacement completes.
            var offset:float=retry.player.global_position.distance_to(saved_point)
            assert(offset<55.0,"%s offset %s" % [world,str(offset)])
            var fresh:Node2D=_boss(retry,world)
            assert(is_instance_valid(fresh),world)
            assert(is_equal_approx(fresh.health,_max_hp(fresh,world)),world)
            assert(int(PROGRESS.load_progress()[CHECKPOINT_KEYS[i]])==INDEX[i],world)
            assert(bool(PROGRESS.load_progress()[VICTORIES[i]])==replay,world)
            if world=="main":assert(not retry._boss_intro_started)
            elif world=="toybox":assert(not retry._boss_intro)
            else:assert(not retry._boss_intro_started)
            print("%s %s RETRY: FRESH BOSS, SAVED CHECKPOINT, VICTORY PRESERVED: PASS" % [world.to_upper(),"REPLAY" if replay else "FIRST WIN"])
            current_scene=null
            retry.queue_free()
            await process_frame
    print("ALL THREE EARLY WORLD BOSS RETRIES AND REMATCHES: PASS")
    quit(0)
func _boss(stage:Node2D,world:String)->Node2D:
    if world=="main":return get_first_node_in_group("boss") as Node2D
    if world=="toybox":return stage.dollmaker
    return stage.skywhale
func _max_hp(boss:Node2D,world:String)->float:
    if world=="ocean":return boss.MAX_HEALTH
    return boss.max_health
func _checkpoint(stage:Node2D,world:String)->Vector2:
    if world=="main":return stage.CHECKPOINT_POSITIONS[4]
    if world=="toybox":return stage.TOYBOX_CHECKPOINTS[2]
    return stage.CHECKPOINTS[4]
