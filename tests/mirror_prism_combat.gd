extends SceneTree
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://mirror.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero.global_position=Vector2(3300,490)
    hero._form=11
    hero._facing=1
    for existing in get_nodes_in_group("enemy"):
        existing.remove_from_group("enemy")
    var front:=DUMMY.new()
    var rear:=DUMMY.new()
    var distant:=DUMMY.new()
    stage.add_child(front)
    stage.add_child(rear)
    stage.add_child(distant)
    front.global_position=Vector2(3390,476)
    rear.global_position=Vector2(3200,476)
    distant.global_position=Vector2(3600,476)
    hero._cast_mirror_prism()
    var prism:Node2D=get_nodes_in_group("mirror_prism")[0]
    prism.set_physics_process(false)
    await process_frame
    assert(front.hits==1 and rear.hits==0 and distant.hits==0)
    assert(is_equal_approx(front.received,35))
    print("MIRROR WRAITH IMMEDIATE CUT FACES FORWARD: PASS")
    prism._physics_process(.36)
    assert(rear.hits==0)
    prism._physics_process(.03)
    assert(rear.hits==1 and front.hits==1)
    assert(is_equal_approx(rear.received,24))
    prism._physics_process(.05)
    assert(rear.hits==1)
    print("REFLECTION CUT ATTACKS BEHIND ONCE AFTER WARNING: PASS")
    hero._facing=-1
    hero._cast_mirror_prism()
    var second:Node2D=get_nodes_in_group("mirror_prism")[1]
    second.set_physics_process(false)
    await process_frame
    assert(rear.hits==2 and front.hits==1)
    second._physics_process(.4)
    assert(front.hits==2)
    print("MIRRORED STRIKE RESPECTS BOTH FACING DIRECTIONS: PASS")
    quit(0)
