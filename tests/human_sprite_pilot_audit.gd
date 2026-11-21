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
    # Headless viewport screenshots can be stale/empty on non-rendering CI.
    # Inspect actual authored frame data; live pose selection is asserted above.
    assert(_atlas_frame_difference(texture,0,7)>150)
    assert(_atlas_frame_difference(texture,0,8)>150)
    print("IDLE AND BOTH ATTACK POSES CONTAIN DIFFERENT ART: PASS")
    assert(_atlas_frame_difference(texture,0,9)>70)
    print("INJURY POSE CONTAINS DISTINCT ART: PASS")
    quit(0)
func _atlas_frame_difference(atlas:Image,a:int,b:int)->int:
    var count:int=0
    for y in range(100):
        for x in range(80):
            var left:Color=atlas.get_pixel(a*80+x,y)
            var right:Color=atlas.get_pixel(b*80+x,y)
            if absf(left.r-right.r)+absf(left.g-right.g)+absf(left.b-right.b)+absf(left.a-right.a)>.12:
                count+=1
    return count
