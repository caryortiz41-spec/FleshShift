extends SceneTree
## Spore Titan authored sprite coverage, animation states, and mechanics contract.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    assert(hero.SPORE_PIXEL_ATLAS.get_size()==Vector2(1280,128))
    assert(hero.SPORE_FRAME_COUNT==10)
    var atlas:Image=hero.SPORE_PIXEL_ATLAS.get_image()
    for frame in range(10):
        var count:int=0
        for y in range(0,128,3):
            for x in range(frame*128,frame*128+128,3):
                if atlas.get_pixel(x,y).a>.8:count+=1
        assert(count>70)
    print("SPORE TITAN TEN NONEMPTY ORIGINAL SPRITE POSES: PASS")
    var speed:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    hero._form=7
    hero._hurt_time=0
    hero._attack_time=0
    hero.velocity=Vector2.ZERO
    hero._visual_clock=0
    assert(hero._spore_sprite_frame()==0)
    hero._visual_clock=.6
    assert(hero._spore_sprite_frame()==1)
    hero.velocity=Vector2(120,0)
    assert(hero._spore_sprite_frame()>=2 and hero._spore_sprite_frame()<=5)
    hero._attack_time=.2
    assert(hero._spore_sprite_frame()==7)
    hero._attack_time=.05
    assert(hero._spore_sprite_frame()==8)
    hero._attack_time=0
    hero._hurt_time=.4
    assert(hero._spore_sprite_frame()==9)
    assert(hero.SPEEDS==speed and hero.JUMPS==jumps and hero.DAMAGE==damage and hero.REACH==reach)
    print("SPORE TITAN POSE SELECTION AND GAMEPLAY CONTRACT: PASS")
    quit(0)
