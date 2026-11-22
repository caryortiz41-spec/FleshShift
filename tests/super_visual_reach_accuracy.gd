extends SceneTree
## The release visual boundary must equal the initial charged attack reach.
const EXPECTED_REACH=[
    0.0,230.0,185.0,265.0,245.0,235.0,375.0,340.0,
    355.0,375.0,400.0,425.0,440.0,475.0,490.0,550.0]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    for foe in get_nodes_in_group("enemy"):
        foe.remove_from_group("enemy")
    for form in range(1,16):
        for facing in [-1.0,1.0]:
            hero._form=form
            hero._facing=facing
            hero.global_position=Vector2(2800,490)
            hero._meters[form]=100
            hero.charge=100
            hero.shared_super_remaining=0
            hero.morph_lock_remaining=0
            hero.transport_locked=false
            hero.temporal_slow_remaining=0
            hero.parasite_stage=1
            hero._aftershock_time=0
            hero._tsunami_time=0
            hero._aftershock_fired=false
            hero._tsunami_second_wave=false
            assert(hero.can_cast_super())
            await process_frame
            Input.action_press("super")
            hero._physics_process(.016)
            Input.action_release("super")
            assert(is_equal_approx(hero._super_visual_reach,EXPECTED_REACH[form]))
            assert(hero._super_visual_omni==(form!=1))
            assert(hero._super_visual_facing==facing)
            assert(hero._super_visual_form==form)
            assert(hero._super_time>0 and hero._meters[form]==0)
            print("FORM %02d FACING %+d REACH %.0f SHAPE CORRECT: PASS" % [form,int(facing),hero._super_visual_reach])
    quit(0)
