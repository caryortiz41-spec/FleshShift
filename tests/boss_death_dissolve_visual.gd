extends SceneTree
## Actual GPU frames for the shared boss death dissolve and fragment movement.
const FX=preload("res://combat_death_fx.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero.global_position=Vector2(590,500)
    var camera:Camera2D=null
    for child in hero.get_children():
        if child is Camera2D:
            camera=child
            break
    assert(camera!=null)
    camera.position_smoothing_enabled=false
    camera.zoom=Vector2(2.3,2.3)
    var effect:Node2D=FX.spawn(hero,Color("c7a6ff"),1.3)
    assert(effect!=null)
    effect.global_position=hero.global_position+Vector2(0,-30)
    effect.set_process(false)
    effect.elapsed=.10
    var early:Image=await _frame(effect)
    effect.elapsed=.40
    var middle:Image=await _frame(effect)
    effect.elapsed=.70
    var late:Image=await _frame(effect)
    assert(_difference(early,middle)>70)
    assert(_difference(middle,late)>70)
    print("BOSS DEATH DISSOLUTION GPU EARLY/MID/LATE MOTION: PASS")
    effect._process(.13)
    assert(effect.is_queued_for_deletion())
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
func _frame(effect:Node2D)->Image:
    effect.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _difference(a:Image,b:Image)->int:
    var changed:int=0
    var cx:int=a.get_width()/2
    var cy:int=a.get_height()/2
    for y in range(maxi(0,cy-240),mini(a.get_height(),cy+240),4):
        for x in range(maxi(0,cx-245),mini(a.get_width(),cx+245),4):
            var one:Color=a.get_pixel(x,y)
            var two:Color=b.get_pixel(x,y)
            if absf(one.r-two.r)+absf(one.g-two.g)+absf(one.b-two.b)>.09:changed+=1
    return changed
