extends SceneTree
## Leviathan authored sprite atlas and swimming state checks.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    assert(hero.LEVIATHAN_PIXEL_ATLAS.get_size()==Vector2(1600,120))
    assert(hero.LEVIATHAN_FRAME_COUNT==10)
    var atlas:Image=hero.LEVIATHAN_PIXEL_ATLAS.get_image()
    for i in range(10):
        var count:int=0
        for y in range(0,120,3):
            for x in range(i*160,i*160+160,3):
                if atlas.get_pixel(x,y).a>.8:count+=1
        assert(count>50)
    print("LEVIATHAN TEN NONEMPTY ORIGINAL SPRITE POSES: PASS")
    var speed:Array=hero.SPEEDS.duplicate()
    var jumps:Array=hero.JUMPS.duplicate()
    var damage:Array=hero.DAMAGE.duplicate()
    var reach:Array=hero.REACH.duplicate()
    hero._form=6
    hero.velocity=Vector2.ZERO
    hero._attack_time=0
    hero._hurt_time=0
    hero._visual_clock=0
    hero.water_swimming=false
    assert(hero._leviathan_sprite_frame()==0)
    hero._visual_clock=.6
    assert(hero._leviathan_sprite_frame()==1)
    hero.water_swimming=true
    hero.velocity=Vector2(0,180)
    assert(hero._leviathan_sprite_frame()>=2 and hero._leviathan_sprite_frame()<=6)
    hero.velocity=Vector2.ZERO
    hero._attack_time=.2
    assert(hero._leviathan_sprite_frame()==7)
    hero._attack_time=.05
    assert(hero._leviathan_sprite_frame()==8)
    hero._attack_time=0
    hero._hurt_time=.4
    assert(hero._leviathan_sprite_frame()==9)
    assert(hero.SPEEDS==speed and hero.JUMPS==jumps and hero.DAMAGE==damage and hero.REACH==reach)
    print("LEVIATHAN SWIM/COMBAT POSES AND UNCHANGED MECHANICS: PASS")
    quit(0)
