extends SceneTree
## Protect against later morph unlocks accidentally controlling prior pickups.
## Requires backup and restoration of the local user:// save file by caller.
const PROGRESS=preload("res://progress.gd")
const WORLDS:=[
    ["library","ink","InkTome","ink_unlocked"],
    ["clockwork","chrono","ChronoRelic","chrono_unlocked"],
    ["mirror","mirror","MirrorHeart","mirror_unlocked"],
    ["sugar","glutton","GluttonCrown","glutton_unlocked"],
    ["graveyard","bone","BoneHeart","bone_unlocked"],
    ["forge","molten","MoltenCore","molten_unlocked"]
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for spec in WORLDS:
        var name:String=spec[0]
        var key:String=spec[1]
        var pickup:String=spec[2]
        var unlocked:String=spec[3]
        for completed in [false,true]:
            var data:Dictionary=PROGRESS.load_progress()
            data[key]=completed
            data["chimera"]=not completed
            data[name+"_checkpoint"]=1 if name!="library" else 2
            assert(PROGRESS.save_progress(data)==OK)
            var scene:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
            root.add_child(scene)
            current_scene=scene
            await process_frame
            scene.set_process(false)
            scene.player.set_physics_process(false)
            var item:Node=scene.get_node_or_null(pickup)
            if completed:
                assert(item==null)
                assert(scene._unlock_saved)
                assert(scene.player.get(unlocked))
                assert(not scene.player.chimera_unlocked)
                print(name.to_upper()+" / OWN MORPH ALREADY SAVED, NO DUPLICATE PICKUP: PASS")
            else:
                assert(item!=null and not scene._unlock_saved)
                assert(not scene.player.get(unlocked))
                assert(scene.player.chimera_unlocked)
                scene.player.global_position=item.global_position
                item._process(.03)
                assert(scene.player.get(unlocked))
                # Library may be in its scripted intro; finish before checking
                # the standard unlock-save update.
                if name=="library":
                    scene._intro_active=false
                    scene._spit_flight=0
                scene._process(.03)
                assert(bool(PROGRESS.load_progress()[key]))
                print(name.to_upper()+" / CHIMERA SAVED DOES NOT HIDE ITS PICKUP: PASS")
            current_scene=null
            scene.queue_free()
            await process_frame
    quit(0)
