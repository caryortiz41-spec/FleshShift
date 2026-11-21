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
    # Headless Godot uses a dummy renderer; its viewport texture cannot
    # reliably be read. Confirm authored pixels differ instead.
    assert(_atlas_difference(atlas,0,7)>80)
    assert(_atlas_difference(atlas,0,9)>50)
    print("WOLF ATTACK AND DAMAGE ART DIFFER FROM IDLE: PASS")
    quit(0)
func _atlas_difference(image:Image,a:int,b:int)->int:
    var differences:int=0
    for y in range(108):
        for x in range(112):
            var p:Color=image.get_pixel(a*112+x,y)
            var q:Color=image.get_pixel(b*112+x,y)
            if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)+absf(p.a-q.a)>.12:
                differences+=1
    return differences
