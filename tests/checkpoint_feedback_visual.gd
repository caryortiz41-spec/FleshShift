extends SceneTree
## Rendering proof of animated checkpoint and respawn cues on actual GPU.
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var camera:=Camera2D.new()
    root.add_child(camera)
    camera.make_current()
    camera.zoom=Vector2(2.3,2.3)
    var hero:CharacterBody2D=PLAYER.new()
    root.add_child(hero)
    hero.set_physics_process(false)
    hero._hurt_time=0.0
    var plain:Image=await _frame(hero)
    hero.activate_extended_checkpoint(Vector2.ZERO)
    var saved:Image=await _frame(hero)
    assert(_different(plain,saved)>60)
    hero._checkpoint_flash_remaining=.45
    var saved_late:Image=await _frame(hero)
    assert(_different(saved,saved_late)>30)
    hero._respawn_after_defeat()
    var respawn:Image=await _frame(hero)
    assert(_different(saved_late,respawn)>50)
    hero._respawn_flash_remaining=.48
    var respawn_late:Image=await _frame(hero)
    assert(_different(respawn,respawn_late)>30)
    print("GPU CHECKPOINT SAVE AND RECOVERY VISUAL MOTION: PASS")
    hero.queue_free()
    camera.queue_free()
    await process_frame
    quit(0)
func _frame(hero:CharacterBody2D)->Image:
    hero.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _different(a:Image,b:Image)->int:
    var count:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var p:Color=a.get_pixel(x,y)
            var q:Color=b.get_pixel(x,y)
            if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)>.05:count+=1
    return count
