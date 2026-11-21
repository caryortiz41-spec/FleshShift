extends SceneTree
## Authored Wolf images respond to real combat states without changing rules.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    assert(hero.WOLF_PIXEL_ATLAS.get_size()==Vector2(1120,108))
    assert(hero.WOLF_FRAME_COUNT==10)
    var atlas:Image=hero.WOLF_PIXEL_ATLAS.get_image()
    for frame in range(10):
        var coverage:int=0
        for y in range(0,108,3):
            for x in range(frame*112,frame*112+112,3):
                if atlas.get_pixel(x,y).a>.8:coverage+=1
        assert(coverage>50)
    print("WOLF TEN NONEMPTY ORIGINAL PIXEL FRAMES: PASS")
    var collision:CollisionShape2D=null
    for child in hero.get_children():
        if child is CollisionShape2D:collision=child
    assert(collision!=null and collision.shape is RectangleShape2D)
    assert(collision.shape.size==Vector2(28,48))
    var original_speed:Array=hero.SPEEDS.duplicate()
    var original_damage:Array=hero.DAMAGE.duplicate()
    var original_jump:Array=hero.JUMPS.duplicate()
    var original_reach:Array=hero.REACH.duplicate()
    hero._form=1
    hero._attack_time=0
    hero._hurt_time=0
    hero.velocity=Vector2.ZERO
    hero._visual_clock=0
    assert(hero._wolf_sprite_frame()==0)
    hero._visual_clock=.45
    assert(hero._wolf_sprite_frame()==1)
    hero.velocity=Vector2(hero.SPEEDS[1],0)
    assert(hero._wolf_sprite_frame()>=2 and hero._wolf_sprite_frame()<=5)
    print("WOLF IDLE AND FOUR-FRAME RUN STATE: PASS")
    hero.velocity=Vector2.ZERO
    hero._attack_time=.21
    assert(hero._wolf_sprite_frame()==7)
    hero._attack_time=.06
    assert(hero._wolf_sprite_frame()==8)
    hero._attack_time=0
    hero._hurt_time=.35
    assert(hero._wolf_sprite_frame()==9)
    print("WOLF BITE AND HURT FRAME STATE: PASS")
    assert(hero.SPEEDS==original_speed and hero.DAMAGE==original_damage)
    assert(hero.JUMPS==original_jump and hero.REACH==original_reach)
    print("WOLF ANIMATION CHANGES NO PHYSICS OR DAMAGE: PASS")
    hero.global_position=Vector2(590,500)
    var camera:Camera2D=null
    for child in hero.get_children():
        if child is Camera2D:camera=child
    assert(camera!=null)
    camera.position_smoothing_enabled=false
    camera.zoom=Vector2(3,3)
    camera.position=Vector2(0,-23)
    hero._hurt_time=0
    hero.velocity=Vector2.ZERO
    hero._visual_clock=0
    hero.queue_redraw()
    var image_a:Image=await _frame()
    hero._attack_time=.2
    hero.queue_redraw()
    var image_b:Image=await _frame()
    assert(_pixel_differences(image_a,image_b)>50)
    print("WOLF BITE CHANGES RENDERED GAMEPLAY PIXELS: PASS")
    quit(0)
func _frame()->Image:
    for n in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _pixel_differences(a:Image,b:Image)->int:
    var changes:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var c:Color=a.get_pixel(x,y)
            var d:Color=b.get_pixel(x,y)
            if absf(c.r-d.r)+absf(c.g-d.g)+absf(c.b-d.b)>.12:changes+=1
    return changes
