extends SceneTree
## Scene-level boss movement and cinematic preservation tests.
## Back up user://metamorph_progress.cfg when running.
func _initialize()->void:call_deferred("_run")
func _stage(scene_name:String)->Node2D:
    var stage:Node2D=(load("res://"+scene_name+".tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    return stage
func _run()->void:
    var stage:=_stage("mirror")
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var mirror:Node2D=stage.other_self
    mirror.set_process(false)
    stage.player.global_position=Vector2(3350,490)
    mirror.begin_entrance()
    for i in range(36):mirror._process(.1)
    assert(mirror.entrance_complete)
    mirror.active=true
    mirror.warning=0
    mirror.step_clock=4.5
    mirror._process(.02)
    assert(mirror.step_warning>0)
    assert(mirror.step_destination.x>=3070 and mirror.step_destination.x<=3660)
    var old_x:float=mirror.position.x
    mirror.take_damage(900)
    assert(mirror.health==mirror.MAX_HEALTH)
    mirror._process(.7)
    assert(mirror.step_warning==0 and mirror.position.x!=old_x)
    assert(mirror.step_recovery>0)
    print("MIRROR STEP IS MARKED, BOUNDED AND CANNOT BE INTERRUPTED: PASS")
    current_scene=null;stage.queue_free()
    await process_frame

    stage=_stage("library")
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var author:Node2D=stage.author
    author.set_process(false)
    stage.player.global_position=Vector2(3040,490)
    author.begin_entrance()
    for i in range(34):author._process(.1)
    author.active=true
    author.warning=0
    author.ink_shift_clock=5.2
    author._process(.02)
    assert(author.ink_shift_warning>0)
    assert(author.ink_shift_destination.x>=2910 and author.ink_shift_destination.x<=3250)
    var origin_x:float=author.position.x
    author.take_damage(900)
    assert(author.health==author.MAX_HEALTH)
    author._process(.94)
    assert(author.ink_shift_warning==0 and author.position.x!=origin_x)
    print("AUTHOR WRITES TELEGRAPHED INK PORTAL AND REAPPEARS: PASS")
    current_scene=null;stage.queue_free()
    await process_frame

    stage=_stage("void")
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var unmaking:Node2D=stage.unmaking
    unmaking.set_process(false)
    stage.player.global_position=Vector2(3370,490)
    unmaking.begin_entrance()
    for i in range(41):unmaking._process(.1)
    unmaking.active=true
    unmaking.warp_clock=5.3
    unmaking._process(.02)
    assert(unmaking.warp_warning>0)
    assert(unmaking.warp_destination.x>=3155 and unmaking.warp_destination.x<=3695)
    var warp_origin:float=unmaking.position.x
    unmaking.take_damage(5000)
    assert(unmaking.health==unmaking.MAX_HEALTH)
    unmaking._process(.9)
    assert(unmaking.position.x!=warp_origin)
    unmaking.warp_recovery=0
    unmaking.warp_warning=0
    unmaking.take_damage(2000)
    assert(unmaking.regeneration_casting)
    for i in range(27):unmaking._process(.1)
    assert(unmaking.phase==2 and not unmaking.regeneration_casting)
    print("UNMAKING WARP PRESERVES ONE-TIME REGENERATION: PASS")
    current_scene=null;stage.queue_free()
    await process_frame

    stage=_stage("spore")
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var queen:Node2D=stage.queen
    queen.set_process(false)
    stage.player.global_position=Vector2(3050,490)
    queen.begin_entrance()
    for i in range(36):queen._process(.1)
    queen.active=true
    queen.take_damage(285)
    queen._process(.02)
    assert(queen.phase==2 and queen.ceiling_mode)
    assert(queen.rotation>3 and queen.position.y==queen.CEILING_Y)
    assert(queen.health>0)
    queen._process(2.2)
    assert(queen.drop_warning>0 and queen.drop_mark_x>=queen.CRAWL_MIN_X and queen.drop_mark_x<=queen.CRAWL_MAX_X)
    var hp:float=stage.player.health
    queen._process(.7)
    assert(queen.drop_warning>0 and stage.player.health==hp)
    queen._process(.4)
    assert(queen.drop_time>0)
    stage.player.global_position=Vector2(queen.drop_mark_x+190,490)
    queen._process(.43)
    assert(queen.floor_recovery>0 and stage.player.health==hp)
    assert(queen.position.y==queen.FLOOR_Y)
    queen.take_damage(40)
    assert(queen.health<275)
    queen._process(1.12)
    assert(queen.ceiling_mode and is_equal_approx(queen.position.y,queen.CEILING_Y))
    print("SPORE QUEEN CEILING CRAWL, WARNED DIVE, DODGE AND RETURN: PASS")
    current_scene=null;stage.queue_free()
    await process_frame

    stage=_stage("forge")
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var smith:Node2D=stage.first_smith
    smith.set_process(false)
    stage.player.global_position=Vector2(3320,490)
    smith.begin_entrance()
    for i in range(39):smith._process(.1)
    smith.active=true
    smith.take_damage(650)
    assert(smith.slam_playing and stage._slam_preparing)
    smith._process(.95)
    assert(stage._floor_fracturing)
    stage._process(.45)
    assert(stage._phase2_started)
    stage._advance_floor_collapse(2.65)
    assert(smith.phase==2 and not smith.phase_transition_locked and stage._phase2_landed)
    var smith_before:float=smith.position.x
    stage.player.global_position=Vector2(smith_before-280,1271)
    smith.warning=0
    smith._process(.23)
    assert(smith.position.x<smith_before and smith.position.x>=smith.UNDERFORGE_MIN_X)
    assert(smith.position.y>1200)
    print("SMITH STALKS IN LOWER FORGE WITHOUT INTERRUPTING COLLAPSE: PASS")
    quit(0)
