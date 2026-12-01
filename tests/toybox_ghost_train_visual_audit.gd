extends SceneTree
## Ghost train remains decorative and flyby cadence remains deterministic.
const TOY=preload("res://toybox_scenery.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var art:Node2D=TOY.new()
    root.add_child(art)
    art.set_process(false)
    assert(not art is CollisionObject2D)
    var original:int=art.get_child_count()
    assert(original==1 and not art.get_child(0) is CollisionObject2D)
    art.ghost_train_active=true
    art.ghost_train_x=900.0
    art.ghost_train_target_x=-950.0
    art.ghost_train_height=TOY.GHOST_TRAIN_HEIGHTS[1]
    var start:float=art.ghost_train_x
    art._process(.25)
    assert(is_equal_approx(art.ghost_train_x,start-TOY.GHOST_TRAIN_SPEED*.25))
    assert(art.ghost_train_active and art.get_child_count()==original)
    art.queue_redraw()
    for height in TOY.GHOST_TRAIN_HEIGHTS:
        art.ghost_train_height=height
        art.queue_redraw()
    art.ghost_train_x=-960
    art._process(.1)
    assert(not art.ghost_train_active and art.ghost_train_passes==1)
    assert(art.ghost_train_wait>=12.0)
    print("TOYBOX GHOST TRAIN: THREE HEIGHTS, SAME FLYBY, NO COLLISION: PASS")
    quit(0)
