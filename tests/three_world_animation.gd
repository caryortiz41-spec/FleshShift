extends SceneTree
## Animation-only checks: three earlier worlds and their preserved attack rules.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    await _test_toybox()
    await _test_ocean()
    await _test_gravity()
    quit(0)

func _test_toybox()->void:
    var level:Node2D=(load("res://toybox.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var found:Array=[]
    for e in get_nodes_in_group("enemy"):
        if e is CharacterBody2D and "_windup_clock" in e:
            e.set_physics_process(false)
            found.append(e)
    assert(found.size()>2)
    for e in found:
        e._physics_process(.05)
        assert(e._windup_clock>0 and e._puppet_clock>0)
    print("TOYBOX TIN SOLDIER AND DOLL CLOCKS: PASS")
    var shooters:Array=get_nodes_in_group("toybox_shooter")
    assert(shooters.size()>0)
    var turret:Node2D=shooters[0]
    turret.set_process(false)
    turret.aim=turret.global_position+Vector2(190,-40)
    turret.warning=.22
    turret._process(.25)
    assert(turret.shots_fired==1 and turret.lid_shudder>0)
    print("TOYBOX JACK-IN-THE-BOX FIRES ONE WARNED MARBLE: PASS")
    var boss:CharacterBody2D=level.dollmaker
    if not is_instance_valid(boss):
        level._spawn_dollmaker()
        boss=level.dollmaker
    boss.set_physics_process(false)
    boss.begin_entrance()
    for n in range(36):boss._advance_entrance(.1)
    assert(boss.entrance_complete)
    boss.encounter_active=true
    boss._physics_process(.09)
    assert(boss._puppet_twitch>0 and boss._thread_clock>0)
    boss.take_damage(260)
    boss._physics_process(.08)
    assert(boss.phase==2)
    print("DOLLMAKER STRINGS, ENTRANCE AND HALF-HEALTH PHASE: PASS")
    current_scene=null
    level.queue_free()
    await process_frame

func _test_ocean()->void:
    var level:Node2D=(load("res://ocean.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var kinds:Dictionary={}
    for foe in get_nodes_in_group("ocean_enemy"):
        foe.set_process(false)
        kinds[foe.kind]=foe
    assert(kinds.size()==4)
    for kind in kinds:
        var foe:Node2D=kinds[kind]
        foe._process(.03)
        assert(foe.fin_clock>0 and foe.gill_clock>0)
    print("OCEAN ALL FOUR SPECIES ANIMATE FINS, GILLS AND CURRENTS: PASS")
    var jelly:Node2D=kinds[1]
    # This check must not depend on the user's saved Ocean checkpoint:
    # electric enemies only finish a warning while their target is active.
    level.player.global_position=jelly.global_position+Vector2(-165,0)
    jelly.target=level.player
    jelly._spark_warning=.15
    var bolts:int=jelly._bolt_count
    jelly._process(.18)
    assert(jelly._bolt_count==bolts+2)
    print("JELLY STILL FIRES TWO WARNED ELECTRIC BOLTS: PASS")
    var whale:Node2D=level.skywhale
    whale.set_process(false)
    whale.start_breach()
    whale._process(3.2)
    assert(whale.state=="fight")
    whale.combat_enabled=true
    whale._process(.1)
    assert(whale._fin_clock>0 and whale._gill_clock>0)
    whale.take_damage(310)
    whale._process(.08)
    assert(whale.phase==2)
    print("SKYWHALE BREACH, FINS AND SECOND PHASE: PASS")
    current_scene=null
    level.queue_free()
    await process_frame

func _test_gravity()->void:
    var level:Node2D=(load("res://gravity.tscn") as PackedScene).instantiate()
    root.add_child(level)
    current_scene=level
    await process_frame
    level.set_process(false)
    level.player.set_physics_process(false)
    var foes:Array=get_nodes_in_group("gravity_enemy")
    assert(foes.size()>0)
    var foe:Node2D=foes[0]
    foe.set_process(false)
    foe._process(.12)
    assert(foe.orbit_clock>0 and foe.inversion_clock>0)
    print("GRAVITY SENTRY ORBIT AND INVERSION CYCLES: PASS")
    foe.aim=foe.global_position+Vector2(150,0)
    foe.warning=.17
    var before:int=0
    for child in level.get_children():
        if child.name=="GravityDisc":before+=1
    foe._process(.2)
    var after:int=0
    for child in level.get_children():
        if child.name=="GravityDisc":after+=1
    assert(after==before+1)
    print("GRAVITY SENTRY STILL LAUNCHES ONE TELEGRAPHED DISC: PASS")
    var monarch:Node2D=level.monarch
    monarch.set_process(false)
    monarch.begin_entrance()
    for n in range(34):monarch._process(.1)
    assert(monarch.entrance_complete)
    monarch.active=true
    monarch._process(.09)
    assert(monarch.inversion_clock>0 and monarch.mantle_clock>0)
    monarch.take_damage(320)
    monarch._process(.08)
    assert(monarch.phase==2)
    print("INVERTED MONARCH ENTRANCE, ARMS AND SECOND PHASE: PASS")
    current_scene=null
    level.queue_free()
    await process_frame
