extends SceneTree
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://graveyard.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero._form=13
    hero._facing=1
    hero.global_position=Vector2(3550,490)
    for foe in get_nodes_in_group("enemy"):
        foe.remove_from_group("enemy")
    var targets:Array=[]
    for x in [3642.0,3734.0,3826.0]:
        var dummy:=DUMMY.new()
        stage.add_child(dummy)
        dummy.global_position=Vector2(x,478)
        targets.append(dummy)
    var flying:=DUMMY.new()
    stage.add_child(flying)
    flying.global_position=Vector2(3642,290)
    hero._raise_bone_spikes()
    var wave:Node2D=get_nodes_in_group("bone_spike_wave")[0]
    wave.set_physics_process(false)
    wave._physics_process(.14)
    assert(targets[0].hits==0 and targets[1].hits==0)
    wave._physics_process(.03)
    assert(targets[0].hits==1 and targets[1].hits==0 and flying.hits==0)
    wave._physics_process(.21)
    assert(targets[1].hits==1 and targets[2].hits==0)
    wave._physics_process(.21)
    assert(targets[2].hits==1)
    assert(wave.total_hits==3)
    assert(targets[0].received==31)
    wave._physics_process(.1)
    assert(targets[0].hits==1)
    print("THREE STAGGERED SPIKES HIT GROUND ENEMIES ONCE; FLIERS SAFE: PASS")
    hero._facing=-1
    var rear:=DUMMY.new()
    stage.add_child(rear)
    rear.global_position=Vector2(3458,478)
    hero._raise_bone_spikes()
    var reverse:Node2D=get_nodes_in_group("bone_spike_wave")[1]
    reverse.set_physics_process(false)
    reverse._physics_process(.17)
    assert(rear.hits==1 and targets[0].hits==1)
    print("BONE SPIKES RESPECT ATTACK DIRECTION: PASS")
    quit(0)
