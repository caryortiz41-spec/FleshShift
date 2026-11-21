extends SceneTree
## GPU capture verifies this effect renders visible pixels, not just a node.
const EFFECT=preload("res://combat_impact_fx.gd")
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    var cam:Camera2D=null
    for child in hero.get_children():
        if child is Camera2D:
            cam=child
            break
    assert(cam!=null)
    hero.global_position=Vector2(590,500)
    cam.position_smoothing_enabled=false
    cam.zoom=Vector2(3,3)
    cam.position=Vector2(0,-20)
    var anchor:Node2D=Node2D.new()
    stage.add_child(anchor)
    anchor.global_position=hero.global_position+Vector2(145,-40)
    var before:Image=await _frame()
    var fx:Node2D=EFFECT.spawn(anchor,70.0,2.5,Color("fff0c4"))
    assert(fx!=null)
    fx.queue_redraw()
    var during:Image=await _frame()
    var pixels:int=0
    for y in range(0,before.get_height(),4):
        for x in range(0,before.get_width(),4):
            var a:Color=before.get_pixel(x,y)
            var b:Color=during.get_pixel(x,y)
            if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.12:
                pixels+=1
    assert(pixels>60)
    print("COMBAT SHOCKWAVE RENDERS REAL GPU PIXEL CHANGES: PASS")
    fx._process(.35)
    await process_frame
    assert(not is_instance_valid(fx))
    print("RENDERED FX RETURNS TO CLEAN SCENE AFTER LIFETIME: PASS")
    quit(0)
func _frame()->Image:
    for i in range(4):
        await process_frame
    return root.get_viewport().get_texture().get_image()
