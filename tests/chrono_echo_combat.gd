extends SceneTree
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://clockwork.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var hero:CharacterBody2D=stage.player
    hero._form=10
    hero._facing=1
    hero.global_position=Vector2(3250,490)
    var original_enemies:Array=get_nodes_in_group("enemy")
    for foe in original_enemies:foe.remove_from_group("enemy")
    var one:=DUMMY.new()
    var two:=DUMMY.new()
    var behind:=DUMMY.new()
    stage.add_child(one)
    stage.add_child(two)
    stage.add_child(behind)
    one.global_position=Vector2(3330,477)
    two.global_position=Vector2(3420,477)
    behind.global_position=Vector2(3190,477)
    hero._cast_chrono_echo()
    var echo:Node2D=get_nodes_in_group("chrono_echo")[0]
    echo.set_physics_process(false)
    await process_frame
    assert(one.hits==1 and two.hits==1 and behind.hits==0)
    assert(one.received==24)
    print("TIME ECHO FIRST IMPACT HITS FORWARD ENEMIES: PASS")
    two.global_position=Vector2(3600,477)
    echo._physics_process(.60)
    assert(one.hits==1)
    echo._physics_process(.03)
    assert(one.hits==2 and two.hits==1)
    assert(one.received==58)
    echo._physics_process(.20)
    assert(one.hits==2)
    print("DELAYED SECOND IMPACT LOCKS POSITION AND CAN BE DODGED: PASS")
    var sentry=load("res://clockwork_enemy.gd").new()
    stage.add_child(sentry)
    sentry.set_process(false)
    sentry.global_position=Vector2(3350,477)
    sentry.center=sentry.position
    sentry.add_to_group("enemy")
    var second_echo=load("res://chrono_echo.gd").new()
    stage.add_child(second_echo)
    second_echo.set_physics_process(false)
    second_echo.global_position=hero.global_position+Vector2(0,-13)
    await process_frame
    assert(sentry.chrono_stasis_time>0)
    assert(sentry.time_slow_factor<1.0)
    sentry._process(1.6)
    assert(sentry.time_slow_factor==1.0)
    print("CLOCKWORK FOE SLOWS TEMPORARILY AND RECOVERS: PASS")
    quit(0)
