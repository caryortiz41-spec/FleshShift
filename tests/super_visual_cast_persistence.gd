extends SceneTree
## Super effect remains cast-colored and disappears on defeat or morph break.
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
    hero._form=1
    hero._facing=-1
    hero._meters[1]=100
    hero.charge=100
    hero.shared_super_remaining=0
    hero.global_position=Vector2(2800,490)
    await process_frame
    Input.action_press("super")
    hero._physics_process(.016)
    Input.action_release("super")
    var cast_tint:Color=hero._super_visual_tint
    assert(cast_tint==hero.TINTS[1])
    assert(hero._super_visual_form==1)
    assert(hero._super_visual_reach==230.0)
    assert(not hero._super_visual_omni and hero._super_visual_facing==-1)
    assert(hero.select_hero(0))
    assert(hero._super_time>0)
    assert(hero._super_visual_tint==cast_tint and hero._super_visual_reach==230.0)
    assert(hero._super_visual_form==1)
    print("WOLF SUPER RETAINS ITS CAST COLOR, DIRECTION AND REACH AFTER MORPH: PASS")
    hero._respawn_after_defeat()
    assert(hero._super_time==0 and hero._super_visual_reach==0)
    print("RESPAWN CANCELS STALE SUPER AFTERIMAGE: PASS")
    hero._form=3
    hero._meters[3]=100
    hero.charge=100
    hero.shared_super_remaining=0
    await process_frame
    Input.action_press("super")
    hero._physics_process(.016)
    Input.action_release("super")
    assert(hero._super_visual_tint==hero.TINTS[3])
    assert(hero._super_visual_form==3)
    assert(hero._super_visual_reach==265.0)
    hero._begin_morph_break()
    assert(hero._super_time==0 and hero._super_visual_reach==0)
    print("EMERGENCY MORPH BREAK CANCELS OLD SUPER AFTERIMAGE: PASS")
    quit(0)
