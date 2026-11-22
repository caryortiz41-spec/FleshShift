extends SceneTree
## GPU validation of Human chain progression and dodge presentation.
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
    hero._form=0
    hero._facing=1
    hero.velocity=Vector2.ZERO
    hero._hurt_time=0
    hero._attack_time=0
    hero._dodge_remaining=0
    var camera:Camera2D=null
    for child in hero.get_children():
        if child is Camera2D:
            camera=child
            break
    assert(camera!=null)
    camera.position_smoothing_enabled=false
    camera.zoom=Vector2(3.0,3.0)
    camera.position=Vector2(0,-18)
    var idle:Image=await _frame(hero)
    var phases:Array[Image]=[]
    hero._human_last_swing=2
    hero._human_swing_duration=.30
    for progress in [.06,.48,.88]:
        hero._attack_time=.30*(1.0-progress)
        phases.append(await _frame(hero))
    assert(_difference(phases[0],phases[1])>85)
    assert(_difference(phases[1],phases[2])>85)
    print("GPU HUMAN MORNING-STAR EARLY/MID/LATE POSES: PASS")
    hero._attack_time=0
    hero._dodge_remaining=.24
    hero._dodge_direction=1
    var dodging:Image=await _frame(hero)
    assert(_difference(idle,dodging)>85)
    hero._dodge_remaining=.045
    var dodge_end:Image=await _frame(hero)
    assert(_difference(dodging,dodge_end)>85)
    print("GPU HUMAN DODGE TRAIL AND IMMUNITY END: PASS")
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
func _frame(hero:CharacterBody2D)->Image:
    hero.queue_redraw()
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _difference(a:Image,b:Image)->int:
    var changed:int=0
    var cx:int=a.get_width()/2
    var cy:int=a.get_height()/2
    for y in range(maxi(0,cy-190),mini(a.get_height(),cy+190),4):
        for x in range(maxi(0,cx-240),mini(a.get_width(),cx+240),4):
            var one:Color=a.get_pixel(x,y)
            var two:Color=b.get_pixel(x,y)
            if absf(one.r-two.r)+absf(one.g-two.g)+absf(one.b-two.b)>.09:changed+=1
    return changed
