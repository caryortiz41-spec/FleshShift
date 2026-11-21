extends SceneTree
## Animation changes cannot disrupt the existing attacks and cinematic deaths.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var sugar:Node2D=(load("res://sugar.tscn") as PackedScene).instantiate()
    root.add_child(sugar)
    current_scene=sugar
    await process_frame
    sugar.set_process(false)
    sugar.player.set_physics_process(false)
    var cupcakes:Array=get_nodes_in_group("sugar_cupcake")
    assert(cupcakes.size()>=1)
    var cupcake:Node2D=cupcakes[0]
    cupcake.set_process(false)
    cupcake.recovery=1.0
    sugar.player.global_position=cupcake.global_position+Vector2(210,0)
    cupcake._process(.04)
    assert(cupcake.greeting_remaining>0 and cupcake.greeting_count==1)
    assert(cupcake.greet_voice!=null and cupcake.greet_voice.stream!=null)
    assert(cupcake.warning==0 and cupcake.lunge_time==0)
    print("CUPCAKE GREETS PLAYER AT SAFE DISTANCE WITH ORIGINAL AUDIO: PASS")
    cupcake._process(.06)
    assert(cupcake.greeting_count==1)
    sugar.player.global_position=cupcake.global_position+Vector2(100,0)
    cupcake.recovery=0
    cupcake._process(.08)
    assert(cupcake.warning>0)
    print("CUPCAKE STILL GIVES FULL CHOMP WARNING: PASS")
    sugar.player._hurt_time=0
    cupcake._process(1.0)
    assert(cupcake.lunge_time>0)
    sugar.player.global_position=cupcake.global_position+Vector2(10,0)
    cupcake._process(.05)
    assert(cupcake.devouring and sugar.player.transport_locked)
    assert(sugar.player.health==0)
    print("INSTANT-DEFEAT CUPCAKE CHOMP IS STILL INTACT: PASS")
    cupcake._process(1.5)
    assert(cupcake.sugar_spat)
    cupcake._process(1.1)
    assert(not cupcake.devouring and not sugar.player.transport_locked)
    print("SUGAR PILE AND CHECKPOINT RESPAWN ANIMATION STILL WORK: PASS")
    current_scene=null;sugar.queue_free()
    await process_frame
    var spore:Node2D=(load("res://spore.tscn") as PackedScene).instantiate()
    root.add_child(spore)
    current_scene=spore
    await process_frame
    spore.set_process(false)
    spore.player.set_physics_process(false)
    var fungal:Array=get_nodes_in_group("spore_enemy")
    assert(fungal.size()>0)
    var foe=fungal[0]
    foe.set_physics_process(false)
    var before:float=foe.breathing_phase
    foe._physics_process(.06)
    assert(foe.breathing_phase>before)
    print("FUNGAL CRAWLER BREATH AND LIMB CYCLE RUNS: PASS")
    var queen:Node2D=spore.queen
    queen.set_process(false)
    queen.begin_entrance()
    for frame in range(36):queen._process(.1)
    queen.active=true
    queen.take_damage(290)
    queen._process(.02)
    assert(queen.ceiling_mode)
    queen._process(2.2)
    assert(queen.drop_warning>0)
    print("SPORE QUEEN STILL CRAWLS CEILING AND TELEGRAPHS DIVE: PASS")
    quit(0)
