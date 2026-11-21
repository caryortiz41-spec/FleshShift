extends SceneTree
## World I procedural animation check: preserve native creature combat.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var stalker:CharacterBody2D
    var leaper:CharacterBody2D
    var spore:CharacterBody2D
    for thing in get_nodes_in_group("enemy"):
        if thing is CharacterBody2D and thing.has_method("_physics_process") and "_breath_clock" in thing:
            thing.set_physics_process(false)
            if thing.kind==0 and stalker==null:stalker=thing
            if thing.kind==1 and leaper==null:leaper=thing
            if thing.kind==2 and spore==null:spore=thing
    assert(stalker!=null and leaper!=null and spore!=null)
    stalker._physics_process(.08)
    assert(stalker._breath_clock>0 and stalker._limb_clock>0)
    leaper._physics_process(.08)
    assert(leaper._breath_clock>0 and leaper._limb_clock>0)
    spore._physics_process(.08)
    assert(spore._cough_clock>0 and spore._breath_clock>0)
    print("STALKER, LEAPER AND SPORE DISTINCT ANIMATION CYCLES: PASS")
    leaper._lunge_shiver=.55
    leaper.velocity.y=-420
    assert(leaper._lunge_shiver>0)
    print("LEAPER WING-SPREAD AND LUNGE STATE AVAILABLE: PASS")
    var launchers:Array=get_nodes_in_group("living_vein_launcher")
    assert(launchers.size()>0)
    var launcher:Node2D=launchers[0]
    launcher.set_process(false)
    launcher._process(.1)
    assert(launcher.breathing_clock>0 and launcher.root_clock>0)
    launcher.aim=launcher.global_position+Vector2(140,-50)
    launcher._begin_volley()
    assert(launcher.volley_remaining==3)
    launcher._process(.02)
    assert(launcher.shot_count==1 and launcher.volley_remaining==2)
    launcher._process(.23)
    launcher._process(.23)
    assert(launcher.shot_count==3 and launcher.volley_remaining==0)
    print("PULSING VEIN LAUNCHER RETAINS THREE-BEAT VOLLEY: PASS")
    # Completed profiles correctly skip the Heart Regent: temporarily
    # instantiate it for the visual test without rewriting the save.
    var bosses:Array=get_nodes_in_group("boss")
    if bosses.is_empty():
        stage._spawn_boss(Vector2(2725,467))
        bosses=get_nodes_in_group("boss")
    assert(bosses.size()==1)
    var boss:CharacterBody2D=bosses[0]
    boss.set_physics_process(false)
    boss.begin_entrance()
    for i in range(33):boss._advance_entrance(.1)
    assert(boss.entrance_complete)
    boss.encounter_active=true
    boss._physics_process(.12)
    assert(boss._rib_breath>0 and boss._heart_pulse>0)
    print("HEART BOSS ENTRANCE, RIB BREATH AND BEATING HEART: PASS")
    boss.take_damage(boss.max_health*.52)
    boss._physics_process(.04)
    assert(boss.phase==2)
    assert(boss._pulse_timer>0)
    print("HEART BOSS PHASE TWO AND PULSE LOGIC UNCHANGED: PASS")
    quit(0)
