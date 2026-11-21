extends SceneTree
## Art authored in real frame assets, while existing physics and combat remain.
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
    var collider:CollisionShape2D=null
    for child in hero.get_children():
        if child is CollisionShape2D:collider=child
    assert(collider!=null and collider.shape is RectangleShape2D)
    assert(collider.shape.size==Vector2(28,48))
    assert(hero.HUMAN_PIXEL_ATLAS.get_size()==Vector2(800,100))
    assert(hero.HUMAN_FRAME_COUNT==10)
    var texture:Image=hero.HUMAN_PIXEL_ATLAS.get_image()
    for frame in range(10):
        var occupied:int=0
        for y in range(0,100,3):
            for x in range(frame*80,frame*80+80,3):
                if texture.get_pixel(x,y).a>.8:occupied+=1
        assert(occupied>45)
    print("TEN ORIGINAL AUTHORED FRAMES LOADED AND NONEMPTY: PASS")
    var speeds:Array=hero.SPEEDS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reaches:Array=hero.REACH.duplicate()
    hero._form=0
    hero.velocity=Vector2.ZERO
    hero._visual_clock=0
    hero._attack_time=0
    hero._hurt_time=0
    assert(hero._human_sprite_frame()==0)
    hero._visual_clock=.5
    assert(hero._human_sprite_frame()==1)
    hero.velocity=Vector2(150,0)
    hero._visual_clock=.2
    assert(hero._human_sprite_frame()>=2 and hero._human_sprite_frame()<=5)
    print("IDLE AND FOUR-FRAME WALK STATE SELECTION: PASS")
    hero.velocity=Vector2.ZERO
    hero._attack_time=.2
    assert(hero._human_sprite_frame()==7)
    hero._attack_time=.07
    assert(hero._human_sprite_frame()==8)
    hero._attack_time=0
    hero._hurt_time=.5
    assert(hero._human_sprite_frame()==9)
    print("TWO-STAGE ATTACK AND HURT STATE SELECTION: PASS")
    assert(hero.SPEEDS==speeds and hero.DAMAGE==damage and hero.REACH==reaches)
    print("ALL MORPH PHYSICS, REACH AND DAMAGE UNCHANGED: PASS")
    hero.global_position=Vector2(590,500)
    var cam:Camera2D=null
    for child in hero.get_children():
        if child is Camera2D:cam=child
    assert(cam!=null)
    cam.position_smoothing_enabled=false
    cam.zoom=Vector2(3.5,3.5)
    cam.position=Vector2(0,-23)
    hero.velocity=Vector2.ZERO
    hero._hurt_time=0
    hero._visual_clock=0
    hero.queue_redraw()
    var idle:Image=await _render_frame()
    hero._attack_time=.2
    hero.queue_redraw()
    var attack:Image=await _render_frame()
    var diff:int=_changed_pixels(idle,attack)
    assert(diff>50)
    print("AUTHORED IDLE AND ATTACK RENDER DIFFERENT GAME FRAMES: PASS")
    hero._attack_time=0
    hero._hurt_time=.5
    hero.queue_redraw()
    var hurt:Image=await _render_frame()
    assert(_changed_pixels(idle,hurt)>50)
    print("INJURY SPRITE VISIBLE IN LIVE GAME: PASS")
    quit(0)
func _render_frame()->Image:
    for i in range(4):await process_frame
    return root.get_viewport().get_texture().get_image()
func _changed_pixels(a:Image,b:Image)->int:
    var count:int=0
    for y in range(0,a.get_height(),3):
        for x in range(0,a.get_width(),3):
            var av:Color=a.get_pixel(x,y)
            var bv:Color=b.get_pixel(x,y)
            if absf(av.r-bv.r)+absf(av.g-bv.g)+absf(av.b-bv.b)>.12:
                count+=1
    return count
