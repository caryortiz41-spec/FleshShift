extends SceneTree
## Authored Wind-Up Warrior animations and unchanged movement/combat contract.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    assert(hero.WINDUP_FRAME_COUNT==10)
    assert(hero.WINDUP_PIXEL_ATLAS.get_size()==Vector2(1120,112))
    var atlas:Image=hero.WINDUP_PIXEL_ATLAS.get_image()
    for i in range(10):
        var opaque:int=0
        for y in range(0,112,3):
            for x in range(i*112,i*112+112,3):
                if atlas.get_pixel(x,y).a>.8:opaque+=1
        assert(opaque>45)
    print("WINDUP TEN NONEMPTY ORIGINAL SPRITE POSES: PASS")
    var speed:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    hero._form=5
    hero._hurt_time=0
    hero._attack_time=0
    hero.velocity=Vector2.ZERO
    hero._visual_clock=0
    assert(hero._windup_sprite_frame()==0)
    hero._visual_clock=.6
    assert(hero._windup_sprite_frame()==1)
    hero.velocity=Vector2(120,0)
    assert(hero._windup_sprite_frame()>=2 and hero._windup_sprite_frame()<=5)
    hero._attack_time=.2
    assert(hero._windup_sprite_frame()==7)
    hero._attack_time=.05
    assert(hero._windup_sprite_frame()==8)
    hero._attack_time=0
    hero._hurt_time=.4
    assert(hero._windup_sprite_frame()==9)
    assert(hero.SPEEDS==speed and hero.JUMPS==jumps and hero.DAMAGE==damage and hero.REACH==reach)
    print("WINDUP ACTION STATES AND UNCHANGED MECHANICS: PASS")
    quit(0)
