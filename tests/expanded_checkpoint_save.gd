extends SceneTree
## Regression for extra checkpoints. Caller must back up and restore user:// save.
const PROGRESS=preload("res://progress.gd")
const EXTRA_STAGES=["spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var saved:Dictionary=PROGRESS.load_progress()
    saved["checkpoint"]=4
    saved["toybox_checkpoint"]=2
    saved["ocean_checkpoint"]=4
    for name in EXTRA_STAGES:
        saved[name+"_checkpoint"]=4
    assert(PROGRESS.save_progress(saved)==OK)
    var readback:Dictionary=PROGRESS.load_progress()
    assert(int(readback["checkpoint"])==4)
    assert(int(readback["toybox_checkpoint"])==2)
    assert(int(readback["ocean_checkpoint"])==4)
    for name in EXTRA_STAGES:
        assert(int(readback[name+"_checkpoint"])==4)
    print("ALL TWELVE EXTENDED WORLDS PERSIST NEW CHECKPOINT INDEXES: PASS")
    var living:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(living)
    current_scene=living
    await process_frame
    living.set_process(false)
    living.player.set_physics_process(false)
    assert(living.player._spawn==living.CHECKPOINT_POSITIONS[4])
    print("LIVING WORLD RELOADS FINAL NEW CHECKPOINT: PASS")
    current_scene=null
    living.queue_free()
    await process_frame
    var toy:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(toy)
    current_scene=toy
    await process_frame
    toy.set_process(false)
    toy.player.set_physics_process(false)
    assert(toy._checkpoint_index==2)
    assert(toy.player._spawn==toy.TOYBOX_CHECKPOINTS[2])
    print("TOYBOX RELOADS FINAL NEW CHECKPOINT: PASS")
    quit(0)
