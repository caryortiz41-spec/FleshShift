extends SceneTree
## Volt Jelly releases exactly two bolts, then visibly settles.
const BOLT=preload("res://ocean_electric_bolt.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var jelly:Node2D=null
    for foe in get_nodes_in_group("ocean_enemy"):
        if foe.kind==foe.Type.VOLT_JELLY:
            jelly=foe
            break
    assert(jelly!=null)
    jelly.set_process(false)
    jelly.global_position=Vector2(640,-3500)
    jelly.center=jelly.position
    stage.player.global_position=Vector2(860,-3500)
    jelly.target=stage.player
    jelly._bolt_direction=Vector2.RIGHT
    jelly._spark_warning=.08
    var before:int=jelly._bolt_count
    jelly._process(.09)
    assert(jelly._bolt_count==before+2)
    assert(jelly.electric_release_count==1)
    assert(is_equal_approx(jelly.electric_release,jelly.ELECTRIC_RELEASE_DURATION))
    assert(jelly._spark_warning==0)
    print("JELLY TWO BOLTS TRIGGER ONE ELECTRICAL RELEASE: PASS")
    var shot_count:int=0
    for child in stage.get_children():
        if child.get_script()==BOLT:
            child.set_process(false)
            shot_count+=1
    assert(shot_count==2)
    jelly._process(.18)
    assert(jelly.electric_release>0 and jelly.electric_release<jelly.ELECTRIC_RELEASE_DURATION)
    jelly._process(.23)
    assert(jelly.electric_release==0)
    assert(jelly._bolt_count==before+2)
    print("ELECTRIC RECOIL SETTLES WITHOUT DUPLICATE BOLTS: PASS")
    # Warnings and release are mutually exclusive, and a new cast still works.
    jelly._spark_warning=.03
    jelly._process(.04)
    assert(jelly._bolt_count==before+4 and jelly.electric_release_count==2)
    print("SUBSEQUENT COMMITTED VOLLEY STILL FIRES TWO BOLTS: PASS")
    quit(0)
