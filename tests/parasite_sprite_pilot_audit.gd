extends SceneTree
## All three evolution stages have distinct authored pose sets; mechanics stay intact.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    assert(hero.PARASITE_PIXEL_ATLAS.get_size()==Vector2(1120,336))
    assert(hero.PARASITE_FRAME_COUNT==10 and hero.PARASITE_STAGES==3)
    var atlas:Image=hero.PARASITE_PIXEL_ATLAS.get_image()
    for evolution in range(3):
        for frame in range(10):
            var opaque:int=0
            for y in range(evolution*112,evolution*112+112,3):
                for x in range(frame*112,frame*112+112,3):
                    if atlas.get_pixel(x,y).a>.8:opaque+=1
            assert(opaque>45)
    print("PARASITE THIRTY NONEMPTY EVOLUTION POSES: PASS")
    var speeds:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    hero._form=4
    hero._hurt_time=0
    hero._attack_time=0
    hero.velocity=Vector2.ZERO
    hero._visual_clock=0
    for evolution in range(1,4):
        hero.parasite_stage=evolution
        assert(hero._parasite_sprite_frame()==0)
        hero._visual_clock=.5
        assert(hero._parasite_sprite_frame()==1)
        hero.velocity=Vector2(150,0)
        assert(hero._parasite_sprite_frame()>=2 and hero._parasite_sprite_frame()<=5)
        hero.velocity=Vector2.ZERO
        hero._attack_time=.2
        assert(hero._parasite_sprite_frame()==7)
        hero._attack_time=.05
        assert(hero._parasite_sprite_frame()==8)
        hero._attack_time=0
        hero._hurt_time=.4
        assert(hero._parasite_sprite_frame()==9)
        hero._hurt_time=0
        hero._visual_clock=0
    print("PARASITE ALL THREE STAGES SELECT THE EXPECTED ACTION FRAMES: PASS")
    assert(hero.SPEEDS==speeds and hero.JUMPS==jumps and hero.DAMAGE==damage and hero.REACH==reach)
    print("PARASITE PHYSICS AND COMBAT PARAMETERS UNCHANGED: PASS")
    quit(0)
