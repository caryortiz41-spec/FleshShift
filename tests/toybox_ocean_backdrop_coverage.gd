extends SceneTree
## Keep original paintings, cover full routes, preserve collider and water layout.
const TOY=preload("res://toybox_scenery.gd")
const OCEAN=preload("res://ocean_world.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var toy:Node2D=TOY.new()
    root.add_child(toy)
    toy.set_process(false)
    assert(TOY.ILLUSTRATED_BACKDROP.get_width()==2700)
    assert(TOY.FLOOR_RECTS.any(func(r:Rect2):return r.end.x>2700))
    var max_right:float=0
    for r in TOY.FLOOR_RECTS:max_right=maxf(max_right,r.end.x)
    assert(max_right==4200)
    assert(toy.get_child_count()==1 and not toy.get_child(0) is CollisionObject2D)
    assert(toy._ghost_rng!=null)
    toy.clock=1.0
    toy.queue_redraw()
    print("TOYBOX PAINTING CONTINUATION COVERS 2700-4200 WITHOUT COLLIDERS: PASS")
    var ocean:Node2D=OCEAN.new()
    root.add_child(ocean)
    ocean.set_process(false)
    var bottom_edge:float=OCEAN.TOP+OCEAN.ILLUSTRATED_BACKDROP.get_height()
    assert(bottom_edge<OCEAN.BOTTOM)
    assert(OCEAN.POCKETS.size()==6)
    assert(ocean.get_child_count()==1 and not ocean.get_child(0) is CollisionObject2D)
    assert(OCEAN.BOTTOM-bottom_edge==900)
    ocean.elapsed=1.0
    ocean.queue_redraw()
    print("OCEAN PAINTING CONTINUATION COVERS LAST 900 VERTICAL UNITS: PASS")
    toy.queue_free()
    ocean.queue_free()
    await process_frame
    quit(0)
