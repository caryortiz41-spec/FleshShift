extends SceneTree
## Phoenix sprite audit: pose coverage, selector, and unchanged mechanics.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    assert(hero.PHOENIX_PIXEL_ATLAS.get_size()==Vector2(1120,112))
    assert(hero.PHOENIX_FRAME_COUNT==10)
    var atlas:Image=hero.PHOENIX_PIXEL_ATLAS.get_image()
    for i in range(10):
        var pixels:int=0
        for y in range(0,112,3):
            for x in range(i*112,i*112+112,3):
                if atlas.get_pixel(x,y).a>.8:pixels+=1
        assert(pixels>45)
    print("PHOENIX TEN NONEMPTY ORIGINAL POSES: PASS")
    var speed:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    hero._form=3
    hero._hurt_time=0
    hero._attack_time=0
    hero.velocity=Vector2.ZERO
    hero._visual_clock=0
    assert(hero._phoenix_sprite_frame()==0)
    hero._visual_clock=.5
    assert(hero._phoenix_sprite_frame()==1)
    hero.velocity=Vector2(120,0)
    assert(hero._phoenix_sprite_frame()>=2 and hero._phoenix_sprite_frame()<=5)
    hero._attack_time=.2
    assert(hero._phoenix_sprite_frame()==7)
    hero._attack_time=.05
    assert(hero._phoenix_sprite_frame()==8)
    hero._attack_time=0
    hero._hurt_time=.4
    assert(hero._phoenix_sprite_frame()==9)
    assert(hero.SPEEDS==speed and hero.JUMPS==jumps and hero.DAMAGE==damage and hero.REACH==reach)
    print("PHOENIX POSES AND UNCHANGED GAMEPLAY CONTRACT: PASS")
    quit(0)
