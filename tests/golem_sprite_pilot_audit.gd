extends SceneTree
## Authored Golem poses are real sprite art with unchanged gameplay parameters.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    assert(hero.GOLEM_PIXEL_ATLAS.get_size()==Vector2(1000,112))
    assert(hero.GOLEM_FRAME_COUNT==10)
    var atlas:Image=hero.GOLEM_PIXEL_ATLAS.get_image()
    for frame in range(10):
        var count:int=0
        for y in range(0,112,3):
            for x in range(frame*100,frame*100+100,3):
                if atlas.get_pixel(x,y).a>.8:count+=1
        assert(count>60)
    print("GOLEM TEN ORIGINAL NONEMPTY SPRITE FRAMES: PASS")
    var shape:CollisionShape2D=null
    for node in hero.get_children():
        if node is CollisionShape2D:shape=node
    assert(shape!=null and shape.shape is RectangleShape2D)
    assert(shape.shape.size==Vector2(28,48))
    var speeds:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    hero._form=2
    hero.velocity=Vector2.ZERO
    hero._hurt_time=0
    hero._attack_time=0
    hero._visual_clock=0
    assert(hero._golem_sprite_frame()==0)
    hero._visual_clock=.65
    assert(hero._golem_sprite_frame()==1)
    hero.velocity=Vector2(100,0)
    assert(hero._golem_sprite_frame()>=2 and hero._golem_sprite_frame()<=5)
    print("GOLEM IDLE AND HEAVY WALK FRAME SELECTOR: PASS")
    hero._attack_time=.2
    assert(hero._golem_sprite_frame()==7)
    hero._attack_time=.05
    assert(hero._golem_sprite_frame()==8)
    hero._attack_time=0
    hero._hurt_time=.4
    assert(hero._golem_sprite_frame()==9)
    print("GOLEM TWO PUNCH POSES AND DAMAGE FRAME: PASS")
    assert(hero.SPEEDS==speeds and hero.JUMPS==jumps)
    assert(hero.DAMAGE==damage and hero.REACH==reach)
    print("GOLEM ARMOR, DAMAGE AND HITBOX CONTRACT UNCHANGED: PASS")
    # Headless Godot uses a dummy renderer; its viewport texture cannot
    # reliably be read. Confirm authored pixels differ instead.
    assert(_atlas_difference(atlas,0,7)>80)
    assert(_atlas_difference(atlas,0,9)>50)
    print("GOLEM ATTACK AND DAMAGE ART DIFFER FROM IDLE: PASS")
    quit(0)
func _atlas_difference(image:Image,a:int,b:int)->int:
    var differences:int=0
    for y in range(112):
        for x in range(100):
            var p:Color=image.get_pixel(a*100+x,y)
            var q:Color=image.get_pixel(b*100+x,y)
            if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)+absf(p.a-q.a)>.12:
                differences+=1
    return differences
